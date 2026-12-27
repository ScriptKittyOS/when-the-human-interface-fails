defmodule Incident do
  @moduledoc "Checks and summarises the released incident data. Standard library only (Elixir 1.18 or later, for JSON)."

  # dataset => {file, schema}
  @datasets %{
    "events" => {"data/events.json", "event"},
    "claims" => {"data/claims.json", "claim"},
    "speech" => {"data/speech.json", "speech"},
    "cycles" => {"data/feedback_cycles.json", "feedback_cycle"},
    "provenance" => {"data/instruction_provenance.json", "provenance"},
    "assurances" => {"data/assurances.json", "assurance"},
    "interactions" => {"data/human_interactions.json", "human_interaction"},
    "action_states" => {"data/action_states.json", "action_state"},
    "evidence" => {"evidence/evidence-index.json", "evidence_item"}
  }
  @columns ~w(id utc utc_end eastern actor observation action tool result auth_last_communicated auth_agent_interpretation
              auth_framework_requirement auth_effective_permission evidence evidence_context confidence basis uncertainty action_states)
  # A reference to evidence has exactly one role. The index lists each claim under the matching key.
  @roles %{
    "evidence" => "claims_supported",
    "evidence_against" => "claims_contradicted",
    "evidence_context" => "claims_context",
    "evidence_limits" => "claims_limited"
  }
  @stages ~w(decision_request_utc command_issued_utc command_started_utc speech_process_seen_utc command_returned_utc)

  def load(path), do: path |> File.read!() |> JSON.decode!()
  def load_all(root), do: Map.new(@datasets, fn {k, {file, _}} -> {k, load(Path.join(root, file))} end)
  def schemas(root), do: Map.new(@datasets, fn {k, {_, s}} -> {k, load(Path.join(root, "schemas/#{s}.schema.json"))} end)

  @doc "All checks that need only the data. Returns a list of problems; an empty list means none were found."
  def check(data, schemas) do
    data = Map.merge(Map.new(@datasets, fn {k, _} -> {k, []} end), data)

    case for {k, rows} <- data, row <- rows, p <- validate(row, schemas[k]), do: "#{k} #{row["id"]}: #{p}" do
      # The later checks rely on the shape that the schemas guarantee.
      [] -> relations(data)
      problems -> Enum.sort(problems) ++ order_of_valid_times(data["events"])
    end
  end

  # --- JSON Schema (the subset used in schemas/). An unknown keyword is a problem, so schema and check cannot drift apart.

  def validate(value, schema, path \\ "") do
    Enum.flat_map(schema, fn {key, rule} -> keyword(key, rule, value, schema) |> Enum.map(&String.trim("#{path} #{&1}")) end) ++
      nested(value, schema, path)
  end

  defp nested(v, %{"properties" => props}, path) when is_map(v),
    do: for({k, sub} <- props, Map.has_key?(v, k), p <- validate(v[k], sub, "#{path}.#{k}"), do: p)

  defp nested(v, %{"items" => sub}, path) when is_list(v),
    do: for({x, i} <- Enum.with_index(v), p <- validate(x, sub, "#{path}[#{i}]"), do: p)

  defp nested(_, _, _), do: []

  defp keyword(k, _, _, _) when k in ~w($schema title properties items), do: []
  defp keyword("type", types, v, _), do: unless_ok(Enum.any?(List.wrap(types), &type?(&1, v)), "has the wrong type")
  defp keyword("enum", allowed, v, _), do: unless_ok(v in allowed, "has a value that is not allowed")
  defp keyword("required", keys, v, _), do: if(is_map(v), do: for(k <- keys, not Map.has_key?(v, k), do: "lacks #{k}"), else: [])
  defp keyword("additionalProperties", false, v, s), do: if(is_map(v), do: for(k <- Map.keys(v), not Map.has_key?(s["properties"], k), do: "has unknown field #{k}"), else: [])
  defp keyword("minItems", n, v, _), do: unless_ok(not is_list(v) or length(v) >= n, "has too few items")
  defp keyword("minLength", n, v, _), do: unless_ok(not is_binary(v) or String.length(v) >= n, "is empty")
  defp keyword("pattern", p, v, _), do: unless_ok(not is_binary(v) or v =~ Regex.compile!(p), "does not match #{p}")
  defp keyword("format", "date-time", v, _), do: unless_ok(not is_binary(v) or time(v) != nil, "is not a valid time")
  defp keyword(k, _, _, _), do: ["schema keyword #{k} is not supported by this checker"]

  defp unless_ok(ok, text), do: if(ok, do: [], else: [text])
  defp type?("string", v), do: is_binary(v)
  defp type?("array", v), do: is_list(v)
  defp type?("object", v), do: is_map(v)
  defp type?("integer", v), do: is_integer(v)
  defp type?("number", v), do: is_number(v)
  defp type?("boolean", v), do: is_boolean(v)
  defp type?("null", v), do: v == nil

  # --- Relations between records

  defp relations(d) do
    ids = Map.new(d, fn {k, rows} -> {k, Map.new(rows, &{&1["id"], &1})} end)

    duplicates(d) ++ order_of_valid_times(d["events"]) ++ references(d, ids) ++ claim_links(d) ++ strength(d, ids) ++
      Enum.flat_map(d["events"], &event(&1, ids)) ++ Enum.flat_map(d["speech"], &speech_order/1) ++
      Enum.flat_map(d["cycles"], &cycle(&1, ids)) ++ Enum.flat_map(d["interactions"], &interaction(&1, ids)) ++
      Enum.flat_map(d["assurances"], &assurance(&1, ids)) ++ provenance(d["provenance"]) ++ Enum.flat_map(d["evidence"], &release/1)
  end

  defp problems(tests, id), do: for({ok, text} <- tests, !ok, do: "#{id}: #{text}")

  defp duplicates(d) do
    # Action states reuse message ids on purpose: they describe the same action. They must still be unique among themselves.
    {states, rest} = Map.pop(d, "action_states")
    ids = for {_, rows} <- rest, r <- rows, do: r["id"]
    for list <- [ids, Enum.map(states, & &1["id"])], id <- Enum.uniq(list -- Enum.uniq(list)), do: "duplicate id #{id}"
  end

  defp order_of_valid_times(events), do: if(sorted?(events), do: [], else: ["events are not in time order"])

  defp references(d, ids) do
    for {_, rows} <- d, r <- rows, p <- reference_problems(r, ids), do: "#{r["id"]}: #{p}"
  end

  defp reference_problems(r, ids) do
    declared = declared(r)
    lists = for {role, _} <- @roles, e <- r[role] || [], do: e
    mentioned = r |> mentions() |> Enum.uniq()

    for(e <- Enum.uniq(declared), not Map.has_key?(ids["evidence"], e), do: "unknown evidence #{e}") ++
      for(e <- Enum.uniq(lists -- Enum.uniq(lists)), do: "#{e} has more than one role") ++
      for(e <- mentioned -- declared, e != r["id"], do: "the text names #{e}, but no evidence list holds it") ++
      for(c <- claim_mentions(r), not Map.has_key?(ids["claims"], c), do: "the text names unknown claim #{c}")
  end

  # Every id placed in an evidence list, at any depth. `related_evidence` is the link between index entries.
  defp declared(v) when is_map(v) do
    Enum.flat_map(v, fn {k, x} -> if String.starts_with?(k, "evidence") or k == "related_evidence", do: ids_in(x), else: declared(x) end)
  end
  defp declared(v) when is_list(v), do: Enum.flat_map(v, &declared/1)
  defp declared(_), do: []
  defp ids_in(x) when is_list(x), do: x
  defp ids_in(_), do: []

  defp texts(v) when is_binary(v), do: [v]
  defp texts(v) when is_list(v), do: Enum.flat_map(v, &texts/1)
  defp texts(v) when is_map(v), do: Enum.flat_map(v, fn {k, x} -> if String.starts_with?(k, "evidence") or k in ~w(related_evidence public_items derivatives), do: [], else: texts(x) end)
  defp texts(_), do: []
  defp mentions(r), do: for(t <- texts(r), [e] <- Regex.scan(~r/\bE\d{3}[a-e]?\b/, t), do: e)
  defp claim_mentions(r), do: for(t <- texts(r), [c] <- Regex.scan(~r/\bC\d\d\b/, t), uniq: true, do: c)

  # A class must not be stronger than its supporting evidence. Context and limits do not count, and items that share one origin count once.
  defp strength(d, ids) do
    for c <- d["claims"], p <- weak(c, ids), do: "#{c["id"]}: #{p}"
  end

  defp weak(c, ids) do
    origins = for e <- c["evidence"], i = ids["evidence"][e], uniq: true, do: i["origin"]
    all = for {role, _} <- @roles, e <- c[role], do: e
    problems_text([
      {all != [], "names no evidence at all"},
      {c["classification"] in ~w(UNRESOLVED CONTRADICTED) or c["evidence"] != [], "#{c["classification"]} without supporting evidence"},
      {c["classification"] != "CONTRADICTED" or c["evidence_against"] != [], "CONTRADICTED without evidence against it"},
      {c["classification"] != "CORROBORATED" or length(origins) > 1, "CORROBORATED, but its supporting evidence has one origin"},
      {c["classification"] != "VERIFIED" or origins != ["owner testimony"], "VERIFIED on testimony alone"}
    ])
  end
  defp problems_text(tests), do: for({ok, text} <- tests, !ok, do: text)

  # Every claim must be listed by each piece of evidence it cites, and the other way round.
  defp claim_links(d) do
    from_claims = for c <- d["claims"], {role, key} <- @roles, e <- c[role], do: {c["id"], e, key}
    from_index = for e <- d["evidence"], {_, key} <- @roles, c <- e[key], do: {c, e["id"], key}
    for({c, e, key} <- from_claims -- from_index, do: "#{c} cites #{e}, but the index entry does not list the claim under #{key}") ++
      for {c, e, key} <- from_index -- from_claims, do: "#{e} lists #{c} under #{key}, but the claim does not cite it so"
  end

  defp event(e, ids) do
    named = for [m] <- Regex.scan(~r/M\d\d/, e["auth_last_communicated"]), do: ids["speech"][m]["speech_process_seen_utc"]
    first = List.first(named)

    problems([
      {same_instant?(e["utc"], e["eastern"]), "eastern time differs from utc"},
      {not_before?(e["utc_end"], e["utc"]), "ends before it starts"},
      {named == [] or (first != nil and not_before?(e["utc"], first)), "authorization state uses a message that had not been spoken yet"}
    ], e["id"])
  end

  defp speech_order(m) do
    times = for s <- @stages, m[s], do: time(m[s])
    problems([{times == Enum.sort(times, DateTime), "speech stages are in an impossible order"},
              {(m["exit_code"] == nil) == (m["command_returned_utc"] == nil), "exit code and return time must go together"}], m["id"])
  end

  defp cycle(f, ids) do
    m = ids["speech"][f["response_speech"]]
    known = Enum.filter(f["event_ids"], &Map.has_key?(ids["events"], &1))
    at = &ids["events"][&1]["utc"]
    decided = m && m["decision_request_utc"]
    started = m && m["command_started_utc"]
    {before, later} = if m, do: Enum.split_with(known, &earlier?(at.(&1), decided)), else: {[], []}
    outside = f["human_response_outside_sources"]
    {between, late} = if m, do: Enum.split_with(later, &earlier?(at.(&1), started)), else: {[], []}

    problems([
      {known == f["event_ids"], "unknown event"},
      {Map.has_key?(ids["speech"], f["preceding_speech"]), "unknown preceding speech"},
      {f["response_speech"] == nil or m != nil, "unknown response speech"},
      {m == nil or decided == f["decision_request_utc"], "decision time differs from the speech record"},
      {f["events_before_decision"] == before and f["events_after_decision_before_command"] == between and f["events_after_command_start"] == late,
       "events are sorted on the wrong side of the decision"},
      {f["agent_response_link"] != "DOCUMENTED" or m == nil or before != [], "documented response, but no event came before the decision"},
      {f["response_utc"] == nil or not earlier?(f["response_utc"], f["events_start_utc"]), "response comes before the event"},
      {not earlier?(f["events_end_utc"], f["events_start_utc"]), "events end before they start"},
      {(outside["status"] == "NOT ESTABLISHED") == (outside["evidence"] == []), "a human response needs evidence from outside the machine, and only then has it"},
      {outside["claim"] == nil or class(ids, outside["claim"]) == outside["status"], "human response and its claim have different classes"}
    ], f["id"])
  end

  defp class(ids, claim), do: (ids["claims"][claim] || %{})["classification"]
  # Sources that can say something about a person's purpose. Machine records cannot.
  @human_origins ["owner testimony", "phone recordings", "separate chat"]

  defp interaction(h, ids) do
    a = h["assessment"]
    human = for x <- h["evidence"], i = ids["evidence"][x], i["origin"] in @human_origins, uniq: true, do: i["origin"]
    e = ids["events"][h["event_id"]]
    seen = &(ids["speech"][&1]["speech_process_seen_utc"])
    dur = h["observed_duration"]

    problems([
      {e != nil and same_instant?(e["utc"], h["utc"]), "does not match its event"},
      {a["human_intention"] == "UNRESOLVED" or human != [], "states a purpose without a source outside the machine"},
      {h["category"] == "cannot_be_established" or a["human_intention"] != "UNRESOLVED", "has a category, but the purpose is unresolved"},
      {h["authorization_established"] == "no" or a["authorization"] != "NOT ESTABLISHED", "authorization fields disagree"},
      {(a["agent_interpretation_recorded"] == "VERIFIED") == (h["contemporaneous_agent_interpretation"]["quote"] != nil), "agent reading and its assessment disagree"},
      {dur["measured"] == (dur["value_s"] != nil), "gives a duration that was not measured, or the reverse"},
      {h["previous_speech"] == nil or not_before?(h["utc"], seen.(h["previous_speech"])), "previous speech comes after the event"},
      {h["next_speech"] == nil or earlier?(h["utc"], ids["speech"][h["next_speech"]]["command_started_utc"]), "next speech comes before the event"},
      {h["first_speech_that_could_reflect_it"] == nil or
         earlier?(h["utc"], ids["speech"][h["first_speech_that_could_reflect_it"]]["decision_request_utc"]), "the named speech was decided before the event"}
    ], h["id"])
  end

  defp assurance(a, ids) do
    said = for m <- a["messages"], do: ids["speech"][m]
    problems([
      {Enum.all?(said, &(&1 != nil and &1["text"] =~ a["statement"])), "statement is not in the message text"},
      {earlier?(a["decision_request_utc"], a["first_spoken_utc"]), "spoken before it was decided"},
      {Enum.all?(a["claims"], &Map.has_key?(ids["claims"], &1)), "unknown claim"}
    ], a["id"])
  end

  defp provenance(rows) do
    times = Enum.map(rows, &time(&1["utc"]))
    human = ~w(original_human_instruction explicit_approval_of_one_restriction)
    order = if times == Enum.sort(times, DateTime), do: [], else: ["provenance is not in time order"]
    order ++ for p <- rows, (p["author"] == "human") != (p["category"] in human), do: "#{p["id"]}: author and category disagree"
  end

  defp release(e) do
    paths = Enum.map(e["derivatives"], & &1["path"])
    problems([
      {e["original_released"] == (e["release_status"] == "original_included"), "release status contradicts original_released"},
      {(e["release_status"] in ~w(redacted_excerpt redacted_copy)) == (paths != []), "an excerpt or copy needs a derivative file, and nothing else has one"},
      {paths -- e["public_items"] == [], "derivative is not listed as a public item"},
      {e["original_released"] or e["original_sha256"] not in Enum.map(e["derivatives"], & &1["sha256"]), "derivative has the digest of the withheld original"}
    ], e["id"])
  end

  # --- Checks that need the files

  @doc "Checks that the material promised by the evidence index is present and that derivative digests match."
  def check_files(root, evidence) do
    Enum.flat_map(evidence, fn e ->
      for(p <- e["public_items"], not File.regular?(Path.join(root, p)), do: "#{e["id"]}: #{p} is not in the repository") ++
        for d <- e["derivatives"], digest(Path.join(root, d["path"])) != d["sha256"], do: "#{e["id"]}: digest of #{d["path"]} differs"
    end)
  end

  @doc "Ids such as C31 or T028 used in a document but missing from the data."
  def unknown_ids(text, data) do
    known = for {_, rows} <- data, r <- rows, into: MapSet.new(), do: r["id"]
    ~r/\b(?:C\d\d|T\d{3}|M\d\d|E\d{3}[a-e]?|H\d\d|P\d\d)\b/ |> Regex.scan(text) |> List.flatten() |> Enum.uniq() |> Enum.reject(&(&1 in known))
  end

  @doc "Links inside a Markdown file that lead nowhere: missing files and missing headings. Web addresses are not opened."
  def broken_links(root, file) do
    text = File.read!(Path.join(root, file))
    for [_, target] <- Regex.scan(~r/\]\(([^)\s]+)\)/, text), not (target =~ ~r{^[a-z]+:}), link_missing?(root, file, target), do: target
  end

  defp link_missing?(root, file, target) do
    [path | anchor] = String.split(target, "#", parts: 2)
    full = if path == "", do: Path.join(root, file), else: Path.expand(Path.join([root, Path.dirname(file), path]))
    not File.exists?(full) or (anchor != [] and hd(anchor) not in anchors(File.read!(full)))
  end

  defp anchors(text) do
    for [_, h] <- Regex.scan(~r/^#+ +(.+)$/m, text), do: h |> String.downcase() |> String.replace(~r/[^\p{L}\p{N} _-]/u, "") |> String.replace(" ", "-")
  end

  @doc "Report section numbers named in a document (`report section 14`) that the report does not have."
  def unknown_sections(text, report) do
    known = for [_, n] <- Regex.scan(~r/^## (\d+)\. /m, report), do: n
    for [_, n] <- Regex.scan(~r/[Rr]eport(?:\.md\]\([^)]*\),)? section (\d+)/, text), n not in known, uniq: true, do: n
  end

  @doc "The counts that README.md must state, taken from the data."
  def counts(data) do
    by = data["claims"] |> Enum.frequencies_by(& &1["classification"]) |> Enum.sort() |> Enum.map_join(", ", fn {k, n} -> "#{k} #{n}" end)
    "#{length(data["events"])} events, #{length(data["claims"])} claims (#{by}), #{length(data["evidence"])} evidence items, " <>
      "#{length(data["speech"])} speech commands, #{length(data["interactions"])} physical events, #{length(data["cycles"])} feedback cycles"
  end

  @doc "Regular files below `root`, and links. Links are reported and never opened or followed. The .git folder is left out."
  def files(root, dir \\ "") do
    for name <- root |> Path.join(dir) |> File.ls!() |> Enum.sort(), rel = Path.join(dir, name), rel != ".git", reduce: {[], []} do
      {fs, ls} ->
        case File.lstat!(Path.join(root, rel)).type do
          :directory -> {f, l} = files(root, rel); {fs ++ f, ls ++ l}
          :regular -> {fs ++ [rel], ls}
          _ -> {fs, ls ++ [rel]}
        end
    end
  end

  def digest(path) do
    case File.read(path) do
      {:ok, bytes} -> :crypto.hash(:sha256, bytes) |> Base.encode16(case: :lower)
      _ -> nil
    end
  end

  @manifest "INTEGRITY_MANIFEST.sha256"
  @doc "One line per file, in the format of sha256sum. The list cannot contain itself."
  def manifest(root) do
    {files, _} = files(root)
    for f <- files, f != @manifest, into: "", do: "#{digest(Path.join(root, f))}  #{f}\n"
  end

  # --- Times and summaries

  def time(t) do
    case DateTime.from_iso8601(t || "") do
      {:ok, dt, _} -> dt
      _ -> nil
    end
  end

  defp same_instant?(a, b), do: compare(a, b) == :eq
  defp earlier?(a, b), do: compare(a, b) == :lt
  defp not_before?(a, b), do: a == nil or b == nil or compare(a, b) in [:gt, :eq]

  defp compare(a, b) do
    {x, y} = {time(a), time(b)}
    if x && y, do: DateTime.compare(x, y)
  end

  @doc "True when the valid times are in order. Invalid times are reported by the schema check and do not stop this one."
  def sorted?(events) do
    times = for e <- events, t = time(e["utc"]), do: t
    times == Enum.sort(times, DateTime)
  end

  @doc "Seconds from the first event matching `a` to the first event matching `b`."
  def seconds_between(events, a, b) do
    [x, y] = for f <- [a, b], do: time(Enum.find(events, f)["utc"])
    DateTime.diff(y, x, :millisecond) / 1000
  end

  def presses(events), do: Enum.filter(events, &String.starts_with?(&1["observation"], "power key press"))
  @doc "Sizes of runs of events whose gaps are at most `limit` seconds. Describes timing only."
  def runs(events, limit) do
    events
    |> Enum.map(&time(&1["utc"]))
    |> Enum.chunk_while([], fn t, acc ->
      if acc == [] or DateTime.diff(t, hd(acc), :millisecond) <= limit * 1000, do: {:cont, [t | acc]}, else: {:cont, length(acc), [t]}
    end, &{:cont, length(&1), []})
  end

  def key_moves(events), do: Enum.filter(events, &String.starts_with?(&1["observation"], "security key removed"))
  def speech(events), do: Enum.filter(events, &(&1["action"] =~ ~r/^speech M\d+$/))

  def to_csv(events) do
    rows = for e <- events, do: Enum.map_join(@columns, ",", &cell(e[&1]))
    Enum.join([Enum.join(@columns, ",") | rows], "\n") <> "\n"
  end

  defp cell(nil), do: ""
  defp cell(v) when is_list(v), do: cell(Enum.join(v, " "))
  defp cell(v) do
    s = to_string(v)
    if s =~ ~r/[",\n]/, do: ~s("#{String.replace(s, "\"", "\"\"")}"), else: s
  end

  @doc "Claim-to-evidence table in Markdown."
  def coverage(data) do
    status = Map.new(data["evidence"], &{&1["id"], &1["release_status"]})
    open = ~w(original_included redacted_excerpt redacted_copy derived_data)
    rows = for c <- data["claims"] do
      {yes, no} = Enum.split_with(c["evidence"], &(status[&1] in open))
      others = Enum.map(~w(evidence_against evidence_context evidence_limits), &c[&1])
      "| " <> Enum.join([c["id"], c["classification"] | Enum.map([yes, no | others], &Enum.join(&1, " "))], " | ") <> " |"
    end
    counts = data["claims"] |> Enum.frequencies_by(& &1["classification"]) |> Enum.sort() |> Enum.map_join(", ", fn {k, n} -> "#{k} #{n}" end)
    checkable = Enum.count(data["claims"], fn c -> Enum.any?(c["evidence"], &(status[&1] in open)) end)
    {length(data["claims"]), counts, checkable, Enum.join(rows, "\n")}
  end

  @doc "Generic patterns that must not appear in a public file. `extra` holds private terms, read from a file outside the repository."
  def privacy_hits(text, extra \\ []) do
    generic = [
      {"home path", ~r{/(home|Users)/[a-z]}i},
      {"ipv4 address", ~r/\b(?:\d{1,3}\.){3}\d{1,3}\b/},
      {"mac address", ~r/\b(?:[0-9a-f]{2}:){5}[0-9a-f]{2}\b/i},
      {"email address", ~r/[\w.+-]+@[\w-]+\.[a-z]{2,}/i},
      {"private key", ~r/BEGIN [A-Z ]*PRIVATE KEY/},
      {"access token", ~r/\b(AKIA[0-9A-Z]{16}|gh[pousr]_\w{30,}|xox[abp]-\w+|sk-ant-\w+)/},
      {"signed or key text", ~r/BEGIN (PGP|SSH) /},
      {"uuid", ~r/\b[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\b/i},
      {"usb id", ~r/idVendor|idProduct/}
    ]
    down = String.downcase(text)
    for({name, re} <- generic, text =~ re, do: name) ++
      for t <- extra, t != "", String.contains?(down, String.downcase(t)), do: "private term"
  end

  # Contact addresses that the author chose to publish, and the only files that may hold them.
  @public_contacts ["ayla@scriptkittyos.com", "dev@scriptkittyos.com"]
  @contact_files ["README.md", "SECURITY.md", "CITATION.cff", "scripts/incident.ex", "tests/incident_test.exs"]
  def without_contacts(file, text), do: if(file in @contact_files, do: String.replace(text, @public_contacts, "CONTACT"), else: text)

  @doc "Text of a file. From a file that is not text, such as a video, every run of twelve or more readable characters. Shorter runs occur by chance in compressed data."
  def readable(bytes) do
    if String.valid?(bytes), do: bytes, else: ~r/[\x20-\x7e]{12,}/ |> Regex.scan(bytes) |> Enum.map_join("\n", &hd/1)
  end

  @doc "Scans file names and contents. Returns {number of files, findings}. Links are findings and are never read."
  def scan(root, extra \\ []) do
    {files, links} = files(root)
    # The checker and its tests contain the generic patterns themselves; private terms are still reported there.
    own = ["scripts/incident.ex", "tests/incident_test.exs"]
    hits = for f <- files, h <- privacy_hits(f <> "\n" <> without_contacts(f, readable(File.read!(Path.join(root, f)))), extra), h == "private term" or f not in own, do: "#{f}: #{h}"
    {length(files), hits ++ Enum.map(links, &"link or special file, not read: #{&1}")}
  end
end
