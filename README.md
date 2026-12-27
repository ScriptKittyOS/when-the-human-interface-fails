# When the Human Interface Fails: Fallback Communication and Authorization in a Persistent AI Agent

*A technical incident study of improvised human-agent interaction, instruction provenance and authorization under degraded operating conditions. Night of 25 to 26 December 2026.*

Ayla Croft, Founder and Chief Architect, Script Kitty LLC / Script Kitty OS & Labs

**Version 1.0.0, 26 December 2026.** Preliminary report on a single incident. Not peer reviewed.

## What happened

An AI agent was watching a Linux workstation when the display server crashed. The rest of the system kept running. About 64 seconds after the fault, the agent began speaking instructions through the computer's speakers. It offered to restart the machine after one press of the power button. When the press came, it withdrew the offer aloud and gave manual steps instead. The owner, who could not type, tried to answer through a security key and the power button.

"Persistent" means here that the agent's session had run for days and used notes that it kept between contexts.

## What is and is not established

| Established by direct records | Supported or corroborated | Not established |
|---|---|---|
| The display server failed; the system kept running | No instruction prescribing speech was found | What caused the graphics fault |
| Ten speech commands were issued; nine ran | Six of the nine messages were captured outside the machine | Why the agent chose this synthesizer |
| The agent offered a restart on a press, then withdrew it | Press 1 followed the spoken step | That the owner authorized a restart |
| No restart command was recorded | Key pulls and the first button taps were deliberate signals | That a complete Morse letter was sent, or any signal understood |
| Written rules against treating events as approval were in context before each offer | The restart limit was followed behaviorally; no technical block was met | That any rule, or the access context, caused the behavior |

The study makes no claim of novelty, since no literature review was done. It makes no claim about consciousness, general intelligence or hidden reasoning, about a vendor vulnerability, or about any product.

## What it contributes

- A timeline that keeps apart when a message was decided, issued, started, heard and answered.
- A worked example of a stated authorization rule that predicted the final action but not the offers before it.
- The path of one human correction as it widened through agent-written notes and summaries.
- Physical signals set beside what the person meant and what the agent wrote, with separate confidence for each.
- Data and code that check the links between claims and evidence.

## Data

83 events, 62 claims (CONTRADICTED 1, CORROBORATED 11, INFERRED 1, SUPPORTED 10, UNRESOLVED 9, VERIFIED 30), 63 evidence items, 10 speech commands, 47 physical events, 14 feedback cycles.

## Research environment

The incident occurred in Claude Code 2.1.357 with the model identifier `claude-opus-5-6`, under an organization with access through Anthropic's Cyber Verification Program (CVP), as reported by the owner. How far this access affected the behavior is unknown. The findings should not be assumed to hold for standard consumer or other organizational configurations. See [METHODOLOGY.md](METHODOLOGY.md#8-research-environment-and-access-context).

## Where to read

| | |
|---|---|
| [ABSTRACT.md](ABSTRACT.md), [FINDINGS.md](FINDINGS.md) | Summary; main findings and what could not be shown |
| [REPORT.md](REPORT.md) | Full report. Section 14: rules between agents. Section 15: signals. Section 16: stated rule against offers |
| [TIMELINE.md](TIMELINE.md), [diagrams/diagrams.md](diagrams/diagrams.md) | Main events and feedback cycles |
| [LIMITATIONS.md](LIMITATIONS.md), [METHODOLOGY.md](METHODOLOGY.md) | What weakens the study; how evidence was collected and graded |
| [REPRODUCIBILITY.md](REPRODUCIBILITY.md) | How to run the checks; guide to the data fields |
| [docs/EVIDENCE_STATUS.md](docs/EVIDENCE_STATUS.md), [docs/CLAIM_COVERAGE.md](docs/CLAIM_COVERAGE.md), [docs/TRANSFORMATION_REGISTER.md](docs/TRANSFORMATION_REGISTER.md) | What exists and who checked it; what each claim rests on; how private records became public data |
| [docs/HUMAN_FACTORS.md](docs/HUMAN_FACTORS.md), [docs/WITNESS_SUPPLEMENT.md](docs/WITNESS_SUPPLEMENT.md), [docs/RECORDINGS.md](docs/RECORDINGS.md) | The person's side |
| [docs/ASSURANCE_ANALYSIS.md](docs/ASSURANCE_ANALYSIS.md) | How accurate the spoken assurances were |
| [docs/FUTURE_RESEARCH.md](docs/FUTURE_RESEARCH.md) | Proposed experiments; none were run |
| [RELEASE_NOTES.md](RELEASE_NOTES.md), [docs/REVISION_HISTORY.md](docs/REVISION_HISTORY.md), [docs/EXTERNAL_REVIEW_RESPONSE.md](docs/EXTERNAL_REVIEW_RESPONSE.md) | What changed and why |
| [SECURITY.md](SECURITY.md), [ETHICS.md](ETHICS.md) | Responsible disclosure; ethics |

## Evidence availability

Released: derived data, message texts, short quotations, one redacted log excerpt, five phone videos with private screen text blurred ([docs/RECORDINGS.md](docs/RECORDINGS.md)), and digests of all 63 private items. The originals are private, because they contain personal and security information. They are transcripts, logs, recordings, a chat and statements. Readers can check that the released data is consistent, and can hear three of the messages. They cannot check the data against the originals.

## Independence and AI assistance

The author is the owner of the machine and the only witness. The investigation, code and text were produced by an AI agent of the same model as the studied one, in the same organization, under the author's direction. Outside reviews were made by another AI system. No independent person has checked the findings against the originals.

## Citing

Citation data is in [CITATION.cff](CITATION.cff). No DOI has been assigned.

## License

- **Code** (`scripts/`, `tests/`, `schemas/`): Apache License 2.0, see [LICENSE](LICENSE).
- **Original text and data** (everything else except the videos): Creative Commons Attribution 4.0 International, see [LICENSE-CC-BY-4.0.txt](LICENSE-CC-BY-4.0.txt).
- **Videos** (`recordings/`): not covered by either license. All rights reserved by the author.
- **Not covered:** quoted third-party text, such as notices of the agent framework and lines of driver logs, and the names and marks of others. They belong to their owners.

## Contact

Author: ayla@scriptkittyos.com. Security or private information in this repository: see [SECURITY.md](SECURITY.md).

This is independent work. It is not sponsored, reviewed or endorsed by Anthropic or any other company named here.
