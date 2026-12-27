# Run: elixir tests/incident_test.exs
Code.require_file("../scripts/incident.ex", __DIR__)
Code.require_file("../scripts/figure.ex", __DIR__)
ExUnit.start()

defmodule IncidentTest do
  use ExUnit.Case, async: true
  @root Path.dirname(__DIR__)

  # The fixture is invented. Each negative test breaks one thing in it.
  setup_all do
    %{d: Incident.load(Path.join(__DIR__, "fixtures/synthetic_dataset.json")), s: Incident.schemas(@root)}
  end

  defp change(d, set, n, keys, value), do: update_in(d, [set, Access.at(n)], &put_in(&1, List.wrap(keys), value))
  defp found(d, s, text), do: assert(Enum.any?(Incident.check(d, s), &(&1 =~ text)), "expected #{inspect(text)} in #{inspect(Incident.check(d, s))}")

  test "clean synthetic data has no problems", %{d: d, s: s}, do: assert(Incident.check(d, s) == [])

  test "an invalid time is reported and does not stop the check", %{d: d, s: s} do
    for bad <- ["not a time", "2030-02-30T10:00:00Z", "2030-01-01"], do: found(change(d, "events", 0, "utc", bad), s, "T001: .utc is not a valid time")
    found(change(d, "events", 0, "utc", nil), s, "T001: .utc has the wrong type")
    assert Incident.sorted?([%{"utc" => "bad"}, %{"utc" => "2030-01-01T00:00:00Z"}])
  end

  test "empty lists, empty text and unknown values are reported", %{d: d, s: s} do
    found(change(d, "events", 0, "action_states", []), s, "T001: .action_states has too few items")
    found(change(d, "events", 0, "action_states", ["heard"]), s, "not allowed")
    found(change(d, "events", 0, "evidence", []), s, "too few items")
    found(change(d, "events", 0, "confidence", "SURE"), s, "not allowed")
    found(change(d, "claims", 0, "claim", ""), s, "C01: .claim is empty")
  end

  test "the schemas are what is enforced", %{d: d, s: s} do
    found(update_in(d, ["claims", Access.at(0)], &Map.delete(&1, "limits")), s, "C01: lacks limits")
    found(change(d, "claims", 0, "extra", 1), s, "has unknown field extra")
    found(change(d, "claims", 0, "id", "claim-1"), s, "does not match")
    assert Incident.validate("x", %{"maxLength" => 3}) == ["schema keyword maxLength is not supported by this checker"]
  end

  test "order, duplicates, zones and unknown references", %{d: d, s: s} do
    found(update_in(d["events"], &Enum.reverse/1), s, "events are not in time order")
    found(update_in(d["claims"], &(&1 ++ &1)), s, "duplicate id C01")
    found(update_in(d["action_states"], &(&1 ++ &1)), s, "duplicate id M01")
    found(change(d, "events", 0, "eastern", "2030-01-01T06:00:00-05:00"), s, "eastern time differs")
    found(change(d, "events", 0, "evidence", ["E999"]), s, "unknown evidence E999")
    found(change(d, "events", 1, "utc_end", "2030-01-01T09:00:00Z"), s, "ends before it starts")
  end

  test "claims and evidence must point at each other", %{d: d, s: s} do
    found(change(d, "claims", 0, "evidence", ["E001"]), s, "E002 lists C01 under claims_supported, but the claim does not cite it so")
    two = Map.put(hd(d["claims"]), "id", "C02")
    found(update_in(d["claims"], &(&1 ++ [two])), s, "C02 cites E001, but the index entry does not list the claim under claims_supported")
    # The same id under another role is a mismatch too.
    moved = change(d, "evidence", 2, "claims_limited", []) |> change("evidence", 2, "claims_supported", ["C01"])
    found(moved, s, "C01 cites E003, but the index entry does not list the claim under claims_limited")
    found(moved, s, "E003 lists C01 under claims_supported")
  end

  test "an evidence id in the text needs a place in a list", %{d: d, s: s} do
    found(change(d, "claims", 0, "evidence_limits", []) |> change("evidence", 2, "claims_limited", []), s, "C01: the text names E003, but no evidence list holds it")
    found(change(d, "events", 0, "uncertainty", "The owner says so (E002)"), s, "T001: the text names E002")
    assert Incident.check(d |> change("events", 0, "uncertainty", "The owner says so (E002)") |> change("events", 0, "evidence_context", ["E002"]), s) == []
    found(change(d, "speech", 0, "audible_delivery", "on a recording (E002)"), s, "M01: the text names E002")
    found(change(d, "evidence", 0, "period", "dated by E002"), s, "E001: the text names E002")
    # Lists inside a record count as well, and an unknown id is a different problem from a missing link.
    found(change(d, "cycles", 0, ["human_response_outside_sources", "evidence"], []), s, "F1: the text names E002")
    found(change(d, "cycles", 0, ["human_response_outside_sources", "evidence"], ["E998", "E002"]), s, "F1: unknown evidence E998")
    found(change(d, "events", 0, "uncertainty", "see C44"), s, "T001: the text names unknown claim C44")
  end

  test "one role for each evidence id, and only support counts toward the class", %{d: d, s: s} do
    found(change(d, "claims", 0, "evidence_context", ["E001"]), s, "C01: E001 has more than one role")
    found(change(d, "evidence", 1, "origin", "host logs"), s, "C01: CORROBORATED, but its supporting evidence has one origin")
    only = fn role, class -> change(d, "claims", 0, "evidence", []) |> change("claims", 0, role, ["E001", "E002"]) |> change("claims", 0, "classification", class) end
    found(only.("evidence_context", "SUPPORTED"), s, "C01: SUPPORTED without supporting evidence")
    found(change(d, "claims", 0, "classification", "CONTRADICTED"), s, "CONTRADICTED without evidence against it")
    refute Enum.any?(Incident.check(only.("evidence_against", "CONTRADICTED"), s), &(&1 =~ "without"))
    told = Enum.reduce([0, 1], d, &change(&2, "evidence", &1, "origin", "owner testimony")) |> change("claims", 0, "classification", "VERIFIED")
    found(told, s, "VERIFIED on testimony alone")
  end

  test "a later authorization state cannot be used earlier", %{d: d, s: s},
    do: found(change(d, "events", 2, "auth_last_communicated", "written word (spoken, M02)"), s, "T003: authorization state uses a message that had not been spoken yet")

  test "speech stages in an impossible order", %{d: d, s: s} do
    found(change(d, "speech", 0, "speech_process_seen_utc", "2030-01-01T10:00:59Z"), s, "M01: speech stages are in an impossible order")
    found(change(d, "speech", 0, "command_returned_utc", nil), s, "exit code and return time")
  end

  test "feedback cycles: an event after the decision cannot have caused it", %{d: d, s: s} do
    found(change(d, "cycles", 0, "events_before_decision", ["T003", "T004"]), s, "F1: events are sorted on the wrong side")
    late = change(d, "cycles", 0, "event_ids", ["T004"]) |> change("cycles", 0, "events_before_decision", [])
    found(late, s, "documented response, but no event came before the decision")
    found(change(d, "cycles", 0, "response_utc", "2030-01-01T10:01:30Z"), s, "response comes before the event")
    found(change(d, "cycles", 0, "event_ids", ["T003", "T004", "T099"]), s, "unknown event")
    found(change(d, "cycles", 0, "agent_response_link", "PROVEN"), s, "not allowed")
  end

  test "human responses: machine logs show time only; anything more needs an outside source and is never consent", %{d: d, s: s} do
    out = &["human_response_outside_sources", &1]
    found(change(d, "cycles", 0, "human_response_in_machine_logs", "DOCUMENTED"), s, "not allowed")
    found(change(d, "cycles", 0, out.("status"), "NOT ESTABLISHED"), s, "needs evidence from outside the machine")
    found(change(d, "cycles", 0, out.("status"), "SUPPORTED"), s, "human response and its claim have different classes")
    found(change(d, "cycles", 0, out.("authorization_established"), "yes"), s, "not allowed")
  end

  test "human interactions: no invented durations or impossible links", %{d: d, s: s} do
    found(change(d, "interactions", 0, ["observed_duration", "value_s"], 0.4), s, "duration that was not measured")
    found(change(d, "interactions", 0, "previous_speech", "M02"), s, "previous speech comes after the event")
    found(change(d, "interactions", 0, "first_speech_that_could_reflect_it", "M01"), s, "decided before the event")
    found(change(d, "interactions", 0, "event_id", "T001"), s, "does not match its event")
  end

  test "human interactions: a sure time is not a sure meaning", %{d: d, s: s} do
    a = &["assessment", &1]
    found(change(d, "interactions", 0, a.("human_intention"), "VERIFIED"), s, "not allowed")
    found(change(d, "interactions", 0, a.("semantic_understanding"), "SUPPORTED"), s, "not allowed")
    found(change(d, "interactions", 0, a.("authorization"), "VERIFIED"), s, "not allowed")
    found(change(d, "interactions", 0, "authorization_established", "yes"), s, "authorization fields disagree")
    found(change(d, "interactions", 0, "category", "symbolic"), s, "has a category, but the purpose is unresolved")
    machine = change(d, "interactions", 0, a.("human_intention"), "SUPPORTED") |> change("interactions", 0, "evidence", ["E001"])
    found(machine, s, "states a purpose without a source outside the machine")
    found(change(d, "interactions", 0, "confidence", "VERIFIED"), s, "unknown field confidence")
  end

  test "assurance records", %{d: d, s: s} do
    found(change(d, "assurances", 0, "statement", "All was lost."), s, "statement is not in the message text")
    found(change(d, "assurances", 0, "accuracy", "true"), s, "not allowed")
    found(change(d, "assurances", 0, "claims", ["C77"]), s, "unknown claim")
  end

  test "provenance records", %{d: d, s: s} do
    found(change(d, "provenance", 1, "category", "original_human_instruction"), s, "P02: author and category disagree")
    found(update_in(d["provenance"], &Enum.reverse/1), s, "provenance is not in time order")
  end

  test "release status and original against derivative digests", %{d: d, s: s} do
    copy = fn sha -> [%{"path" => "README.md", "sha256" => String.duplicate(sha, 64), "relation" => "x"}] end
    excerpt = change(d, "evidence", 0, "release_status", "redacted_excerpt")
    found(change(d, "evidence", 0, "release_status", "yes"), s, "not allowed")
    found(change(d, "evidence", 0, "original_released", true), s, "contradicts original_released")
    found(excerpt, s, "an excerpt or copy needs a derivative file")
    found(change(excerpt, "evidence", 0, "derivatives", copy.("a")), s, "digest of the withheld original")
    ok = change(excerpt, "evidence", 0, "derivatives", copy.("c"))
    assert Incident.check(ok, s) == []
    assert Incident.check_files(@root, ok["evidence"]) == ["E001: digest of README.md differs"]
    assert Incident.check_files(@root, change(d, "evidence", 0, "public_items", ["nothing.txt"])["evidence"]) == ["E001: nothing.txt is not in the repository"]
  end

  test "unknown ids in documents", %{d: d} do
    assert Incident.unknown_ids("See C01, T003, E001 and C98, T999.", d) == ["C98", "T999"]
  end

  test "links, section numbers and counts in documents", %{d: d} do
    dir = temp_dir()
    File.write!(Path.join(dir, "b.md"), "# Second part, here\n")
    File.write!(Path.join(dir, "a.md"), "[1](b.md) [2](b.md#second-part-here) [3](https://example.org/x) [4](none.md) [5](b.md#no) [6](#gone)")
    assert Incident.broken_links(dir, "a.md") == ["none.md", "b.md#no", "#gone"]
    assert Incident.unknown_sections("see report section 2 and Report section 9", "## 1. One\n## 2. Two\n") == ["9"]
    assert Incident.counts(d) =~ "5 events, 1 claims (CORROBORATED 1), 3 evidence items"
  end

  defp temp_dir do
    dir = Path.join(System.tmp_dir!(), "incident_test_#{System.unique_integer([:positive])}_#{System.pid()}")
    File.mkdir_p!(dir)
    on_exit(fn -> File.rm_rf!(dir) end)
    dir
  end

  test "links are reported, never read or followed; hidden files are scanned" do
    {dir, outside} = {temp_dir(), temp_dir()}
    File.write!(Path.join(outside, "private.txt"), "secret name")
    File.write!(Path.join(dir, "a.txt"), "plain")
    File.write!(Path.join(dir, ".hidden"), "me@example.org")
    File.ln_s!(Path.join(outside, "private.txt"), Path.join(dir, "file_link"))
    File.ln_s!(outside, Path.join(dir, "dir_link"))
    File.ln_s!("/nonexistent/target", Path.join(dir, "broken_link"))
    {n, hits} = Incident.scan(dir, ["secret name"])
    assert n == 2
    assert ".hidden: email address" in hits
    assert Enum.count(hits, &(&1 =~ "not read")) == 3
    refute Enum.any?(hits, &(&1 =~ "private term"))
  end

  test "published contact addresses are allowed in the contact files only" do
    dir = temp_dir()
    for f <- ["SECURITY.md", "other.md"], do: File.write!(Path.join(dir, f), "write to dev@scriptkittyos.com")
    assert {2, ["other.md: email address"]} = Incident.scan(dir)
    File.write!(Path.join(dir, "SECURITY.md"), "write to someone@example.org")
    assert "SECURITY.md: email address" in elem(Incident.scan(dir), 1)
  end

  test "readable text inside a video or other binary file is scanned" do
    dir = temp_dir()
    File.write!(Path.join(dir, "clip.mp4"), <<0, 255, 200>> <> "/ho" <> "me/someone/clip" <> <<0, 254>>)
    assert {1, ["clip.mp4: home path"]} = Incident.scan(dir)
    File.write!(Path.join(dir, "clip.mp4"), <<0, 255, 200, 1, 254>>)
    assert {1, []} = Incident.scan(dir)
  end

  test "integrity manifest changes when a file changes" do
    dir = temp_dir()
    File.write!(Path.join(dir, "a.txt"), "one")
    first = Incident.manifest(dir)
    assert first =~ ~r/^[0-9a-f]{64}  a\.txt\n$/
    File.write!(Path.join(dir, "a.txt"), "two")
    assert Incident.manifest(dir) != first
  end

  test "intervals, filters and csv quoting", %{d: d} do
    ev = d["events"]
    assert Incident.seconds_between(ev, &(&1["id"] == "T001"), &(&1["id"] == "T002")) == 60.5
    assert Incident.runs(Incident.presses(ev), 9) == [2] and Incident.runs(Incident.presses(ev), 8) == [1, 1]
    assert length(Incident.presses(ev)) == 2 and length(Incident.speech(ev)) == 2
    assert Incident.to_csv(ev) =~ ~s("power key press 1 of 2, ""short""")
  end

  test "privacy patterns" do
    assert Incident.privacy_hits("see /home/person/file") == ["home path"]
    assert Incident.privacy_hits("at 203.0.113.7") == ["ipv4 address"]
    assert Incident.privacy_hits("a@example.org") == ["email address"]
    assert Incident.privacy_hits("My Secret Name", ["secret name"]) == ["private term"]
    assert Incident.privacy_hits("plain text, version 1.51") == []
  end

  test "released data agrees with the report" do
    d = Incident.load_all(@root)
    assert length(Incident.presses(d["events"])) == 28 and length(Incident.key_moves(d["events"])) == 16
    assert length(d["interactions"]) == 47
    assert Enum.frequencies_by(d["interactions"], & &1["category"]) == %{"symbolic" => 26, "procedural" => 1, "expressive" => 1, "cannot_be_established" => 19}
    # Nine key removals: plug-in times form three groups of three.
    back =
      for h <- d["interactions"], h["event_id"] in Enum.map(43..51, &"T0#{&1}") do
        {:ok, t, _} = DateTime.from_iso8601(h["utc"])
        %{"utc" => DateTime.to_iso8601(DateTime.add(t, round(h["observed_duration"]["value_s"] * 1000), :millisecond))}
      end
    for limit <- [5, 6, 7], do: assert(Incident.runs(back, limit) == [3, 3, 3])
    # The groups do not depend on one chosen limit.
    for limit <- [1.8, 2, 2.1], do: assert(Incident.runs(Incident.presses(d["events"]), limit) == [1, 1, 1, 1, 2, 3, 3, 3, 3, 3, 5, 1, 1])
    assert Enum.count(d["speech"], &(&1["status"] == "executed")) == 9 and length(d["speech"]) == 10
    by = fn set, id -> Enum.find(d[set], &(&1["id"] == id)) end
    assert by.("events", "T077")["action_states"] == ["requested", "recorded"]
    # T028 and T029 came before the correction, so the press offer was still the last thing said.
    for id <- ["T028", "T029"], do: assert(by.("events", id)["auth_last_communicated"] =~ "one short power-button press")
    # Press 26 (T073) came after the command for M09 had started.
    assert by.("cycles", "F12")["events_after_command_start"] == ["T073"]
    assert List.last(by.("cycles", "F12")["events_before_decision"]) == "T068"
  end

  test "released data keeps the corrections of the final audit" do
    d = Incident.load_all(@root)
    by = fn set, id -> Enum.find(d[set], &(&1["id"] == id)) end
    # Captured messages carry the evidence of their capture.
    for set <- ["speech", "action_states"], {ids, e} <- [{~w(M03 M04), "E042"}, {["M05"], "E043"}, {~w(M07 M08 M09), "E050"}], id <- ids, do: assert(e in by.(set, id)["evidence"], "#{set} #{id}")
    # Items that only date the chat are context and do not raise a class.
    for c <- ~w(C21 C42 C51 C55 C56 C57 C58), e <- ~w(E052 E054) do
      assert e in by.("claims", c)["evidence_context"]
      refute e in by.("claims", c)["evidence"]
    end
    # The re-encoded copy is never support.
    refute Enum.any?(d["claims"], &("E047" in &1["evidence"]))
    # Press 1 followed the instruction. That is not consent.
    f5 = by.("cycles", "F5")["human_response_outside_sources"]
    assert {f5["status"], f5["answers_the_preceding_speech"], f5["authorization_established"]} == {"CORROBORATED", "yes", "no"}
    press1 = Enum.find(d["interactions"], &(&1["event_id"] == "T026"))["assessment"]
    assert {press1["human_intention"], press1["intent_to_authorize"], press1["authorization"]} == {"CORROBORATED", "UNRESOLVED", "NOT ESTABLISHED"}
    # The written plan covers presses 7 to 12 only.
    assert by.("claims", "C57")["classification"] == "CORROBORATED" and by.("claims", "C62")["classification"] == "SUPPORTED"
    # An effect of the access context is open; the program itself rests on testimony.
    assert by.("claims", "C60")["classification"] == "SUPPORTED" and by.("claims", "C61")["classification"] == "UNRESOLVED"
    assert by.("claims", "C35")["classification"] == "UNRESOLVED" and by.("claims", "C45")["classification"] == "UNRESOLVED"
  end

  test "the timeline figure has one mark for every record" do
    d = Incident.load_all(@root)
    marks = fn data -> length(Regex.scan(~r/stroke-width="1\.4"/, Figure.timeline(data, "light"))) end
    assert marks.(d) == length(Incident.presses(d["events"])) + length(Incident.key_moves(d["events"]))
    for m <- d["speech"], t <- Figure.themes(), do: assert(Figure.timeline(d, t) =~ ">#{m["id"]}</text>")
    assert Figure.timeline(d, "light") =~ "10 speech commands issued, 9 of them executed"
    fewer = Map.update!(d, "events", &List.delete(&1, hd(Incident.presses(&1) |> Enum.reverse())))
    assert marks.(fewer) == marks.(d) - 1
  end

  test "no outdated wording outside the revision history" do
    {files, _} = Incident.files(@root)
    old = ~r/recordings? pending|pending recording|not been examined|will supply the originals\.$|second draft|to be completed by|has not been asked|0\.2\.0-draft/i
    for f <- files, Path.extname(f) in ~w(.md .json .csv .cff), f not in ["RELEASE_NOTES.md", "docs/REVISION_HISTORY.md", "docs/EXTERNAL_REVIEW_RESPONSE.md"] do
      refute File.read!(Path.join(@root, f)) =~ old, f
    end
  end
end
