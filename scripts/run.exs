# Usage, from the repository root:
#   elixir scripts/run.exs check | csv | summary | coverage | figure | manifest | verify | privacy [file-with-private-terms]
Code.require_file("incident.ex", __DIR__)
Code.require_file("figure.ex", __DIR__)
root = Path.dirname(__DIR__)
path = &Path.join(root, &1)

report = fn problems, label ->
  Enum.each(problems, &IO.puts/1)
  IO.puts("#{label}, #{length(problems)} problems")
  if problems != [], do: System.halt(1)
end

case System.argv() do
  ["check"] ->
    data = Incident.load_all(root)
    csv = if File.read(path.("data/events.csv")) == {:ok, Incident.to_csv(data["events"])}, do: [], else: ["events.csv does not match events.json"]
    figures = for t <- Figure.themes(), File.read(path.("assets/timeline-#{t}.svg")) != {:ok, Figure.timeline(data, t)}, do: "assets/timeline-#{t}.svg does not match the data"
    {files, _} = Incident.files(root)
    docs = for f <- files, Path.extname(f) == ".md", id <- Incident.unknown_ids(File.read!(path.(f)), data), do: "#{f}: unknown id #{id}"
    report_text = File.read!(path.("REPORT.md"))
    md = Enum.filter(files, &(Path.extname(&1) == ".md"))
    docs = docs ++ for(f <- md, l <- Incident.broken_links(root, f), do: "#{f}: link leads nowhere: #{l}") ++
      for(f <- md, n <- Incident.unknown_sections(File.read!(path.(f)), report_text), do: "#{f}: report has no section #{n}") ++
      if(File.read!(path.("README.md")) =~ Incident.counts(data), do: [], else: ["README.md does not state the current counts: #{Incident.counts(data)}"])
    problems = Incident.check(data, Incident.schemas(root)) ++ Incident.check_files(root, data["evidence"]) ++ csv ++ figures ++ docs
    report.(problems, "#{length(data["events"])} events, #{length(data["claims"])} claims, #{length(data["evidence"])} evidence items")

  ["csv"] ->
    File.write!(path.("data/events.csv"), Incident.to_csv(Incident.load(path.("data/events.json"))))

  ["summary"] ->
    data = Incident.load_all(root)
    events = data["events"]
    at = fn id -> &(&1["id"] == id) end
    IO.puts("fault to recorded loss of communication: #{Incident.seconds_between(events, at.("T001"), at.("T013"))} s")
    IO.puts("recorded loss to first look for sound tools: #{Incident.seconds_between(events, at.("T013"), at.("T014"))} s")
    IO.puts("fault to first speech process: #{Incident.seconds_between(events, at.("T001"), at.("T017"))} s")
    IO.puts("first press to spoken correction: #{Incident.seconds_between(events, at.("T026"), at.("T032"))} s")
    IO.puts("power key events: #{length(Incident.presses(events))}")
    IO.puts("power key presses in runs with gaps up to 2 s: #{Enum.join(Incident.runs(Incident.presses(events), 2), " ")}")
    IO.puts("security key removals: #{length(Incident.key_moves(events))}")
    IO.puts("speech commands with a recorded process: #{length(Incident.speech(events))} of #{length(data["speech"])}")

  ["coverage"] ->
    {n, counts, checkable, table} = Incident.coverage(Incident.load_all(root))
    File.write!(path.("docs/CLAIM_COVERAGE.md"), """
    # Claim-to-evidence coverage

    Made by `elixir scripts/run.exs coverage`. Do not edit by hand.

    - Claims: #{n} (#{counts}).
    - #{checkable} claims have some supporting evidence that a reader can check here: released data, a redacted excerpt or a redacted video. This is not full proof, because the originals are private.
    - The other #{n - checkable} have no supporting evidence that can be checked here. Either it is only quoted, summarised or testimony, or nothing supports the claim.
    - Only the two "supporting" columns count toward a claim's class. "Against" speaks against the claim as worded. "Context" helps to read it. "Limits" shows what cannot be known.

    | Claim | Class | Supporting, with released data, excerpt or video | Supporting, quoted or summarised only | Against | Context | Limits |
    |---|---|---|---|---|---|---|
    #{table}
    """)

  ["figure"] ->
    data = Incident.load_all(root)
    for t <- Figure.themes(), do: File.write!(path.("assets/timeline-#{t}.svg"), Figure.timeline(data, t))

  ["manifest"] -> File.write!(path.("INTEGRITY_MANIFEST.sha256"), Incident.manifest(root))

  ["verify"] ->
    same = File.read(path.("INTEGRITY_MANIFEST.sha256")) == {:ok, Incident.manifest(root)}
    report.(if(same, do: [], else: ["files differ from INTEGRITY_MANIFEST.sha256"]), "integrity manifest compared")

  ["privacy" | rest] ->
    extra = Enum.flat_map(Enum.take(rest, 1), &(&1 |> File.read!() |> String.split("\n", trim: true)))
    {n, findings} = Incident.scan(root, extra)
    report.(findings, "#{n} files scanned")

  _ -> IO.puts("usage: check | csv | summary | coverage | figure | manifest | verify | privacy [file]")
end
