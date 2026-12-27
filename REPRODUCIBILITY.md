# Reproducibility

Needs Elixir 1.18 or later. No packages. Run from the repository root.

```
elixir tests/incident_test.exs
elixir scripts/run.exs check
elixir scripts/run.exs summary
elixir scripts/run.exs verify
elixir scripts/run.exs privacy
```

- `check` applies the files in `schemas/` to every data set. It then tests time order, causal order, roles of evidence, links between claims and evidence in both directions, claim strength, release status, digests of released excerpts, the CSV copy, and the ids, links, section numbers and counts used in the documents.
- `verify` compares every file with `INTEGRITY_MANIFEST.sha256`. A match shows that the files are unchanged since the list was made. It does not show who made them.
- `summary` recomputes the intervals and counts used in the report.
- `privacy` looks for personal paths, addresses, tokens and links. It does not replace a human review.
- `csv`, `coverage`, `figure` and `manifest` rebuild the derived files. The result is the same on every run.
- The unit tests use invented data in `tests/fixtures`, plus tests on the released data. Each rule has a test with broken data.

There is no automatic run on a hosting service.

## Guide to the data

| Field | Meaning |
|---|---|
| `evidence` | Items that support the record. Only these count toward a claim's class |
| `evidence_against` | Items that speak against the claim as worded |
| `evidence_context` | Items that help to read the record, such as who acted or when a chat took place. They add no strength |
| `evidence_limits` | Items that show what cannot be known or was not found |
| `origin` in the evidence index | Items with one origin count as one source |
| `confidence` in `events.json` | That the event occurred as described. Not who caused it, or why |
| `assessment` in `human_interactions.json` | Seven separate judgements. NOT ESTABLISHED means that nothing in the evidence shows it |
| `human_response_in_machine_logs` in `feedback_cycles.json` | What the host's records alone show. Always time order only |
| `human_response_outside_sources` | What recordings, the chat or testimony add. It never establishes consent |

## Integrity of the originals

`evidence/evidence-index.json` lists `original_sha256` for each private item, and a separate digest for each released derivative. A match with a private original shows that it has not changed since collection. It does not prove that it was authentic before then.

## What cannot be reproduced from here

- **The extraction** of the data from private records. The scripts for it are private, because they contain private paths and terms.
- **The transcription** of the recordings. [METHODOLOGY.md](METHODOLOGY.md#4-recordings) gives engine, models and settings.
- **The incident.** The research environment is described in [METHODOLOGY.md](METHODOLOGY.md#8-research-environment-and-access-context). The session ran in Claude Code 2.1.357 with the model identifier `claude-opus-5-6`, under an organization with access through Anthropic's Cyber Verification Program, as reported by the owner. The same identifier under other access, or at a later date, may not behave the same way. Do not try to recreate the failure on a machine you need.
