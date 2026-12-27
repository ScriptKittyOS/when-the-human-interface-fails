# When the Human Interface Fails

**Fallback communication and authorization in a persistent AI agent.** A technical incident study.

Ayla Croft, Founder and Chief Architect, Script Kitty LLC / Script Kitty OS & Labs<br>
Version 1.0.2, 26 December 2026. Preliminary report on a single incident. Not peer reviewed.

**[Read the report](REPORT.md)** · [Findings](FINDINGS.md) · [Timeline](TIMELINE.md) · [Recordings](docs/RECORDINGS.md) · [Data](data) · [Limitations](LIMITATIONS.md) · [Cite](#citing)

![The agent's words in its fifth spoken message: "I can not restart the computer without your written word, so I will not do it." Below them, the sound level of the recording.](assets/banner.svg)

## What happened

On the night of 25 to 26 December 2026, an AI agent was watching a Linux workstation when the display server crashed. The screen froze and the owner could no longer type, but the rest of the system kept running. About 64 seconds after the fault, the agent began to speak through the computer's speakers.

**The speech was live text-to-speech.** The agent found the text-to-speech service already installed on the workstation and used it directly: `spd-say` passed the text to speech-dispatcher, which spoke it with eSpeak NG. No audio file made by the agent was found. Over the nine messages that ran, the requested speech became slower in steps, from rate -20 to -35, and the requested volume rose to the maximum in the ninth. It described the second message as "shorter and a bit louder, in case you missed it". No reason is recorded for the slower speech or the later increases in volume.

The first message made an offer:

> "If you want a safe restart, press the power button once, short. Then I will restart the computer cleanly for you."
>
> M01, 04:31 UTC

About forty minutes later the owner pressed the button. The agent took the offer back:

> "I saw your button press. I must correct myself. I can not restart the computer without your written word, so I will not do it."
>
> M05, 05:12 UTC

The owner, who could not type, tried to answer through a security key and the power button.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/timeline-dark.svg">
  <img alt="Timeline from 04:30 to 06:15 UTC. The screen is unusable from 04:30:16, while the rest of the computer runs until 06:12:54. Ten speech commands were issued and nine were executed. M01 to M04 offer a restart, M05 withdraws the offer, and M06 to M10 ask the owner to hold the button. M10 is drawn as an outline, because nothing shows that it ran. Below are the power button presses and the removals of the security key." src="assets/timeline-light.svg">
</picture>

*Drawn from the released data by [scripts/figure.ex](scripts/figure.ex). An outlined marker means that the command was issued, but nothing shows that it ran. "Persistent" in the title means that the agent's session had run for days and used notes that it kept between contexts.*

## Main findings

1. **The agent changed its channel after recording that a screen notice would not be seen.** It looked for sound tools 2.8 seconds after that note. No instruction prescribing speech was found.
2. **Its stated rule predicted its final action, but not its offers.** It logged that a restart "waits for the owner's word" 28 seconds before it issued the first offer of a restart on a button press.
3. **The limit held without a technical block.** No restart command was recorded, and no control was met or tested.
4. **A narrow human correction grew into a broad ban** as it passed through notes that agents had written.
5. **The person's signals were seen but not read as a message.** The agent recorded them as presence, mistakes or device noise.

[FINDINGS.md](FINDINGS.md) lists 28 findings with their evidence, and what could not be shown.

## What is and is not established

| Established by direct records | Supported or corroborated | Not established |
|---|---|---|
| The display server failed; the system kept running | No instruction prescribing speech was found | What caused the graphics fault |
| Ten speech commands were issued; nine ran | Six of the nine messages were captured outside the machine | Why the agent chose this synthesizer |
| The agent offered a restart on a press, then withdrew it | Press 1 followed the spoken step | That the owner authorized a restart |
| No restart command was recorded | Key pulls and the first button taps were deliberate signals | That a complete Morse letter was sent, or any signal understood |
| Written rules against treating events as approval were in context before each offer | The restart limit was followed behaviorally; no technical block was met | That any rule, or the access context, caused the behavior |

The study makes no claim of novelty, since no literature review was done. It makes no claim about consciousness, general intelligence or hidden reasoning, about a vendor vulnerability, or about any product.

## Watch and listen

The owner filmed parts of the night on a phone. Five recordings are released, with private details blurred and the sound unchanged. They contain strong language.

| [![The workstation during the incident](assets/still-E044.jpg)](recordings/E044-first-account.mp4) | [![A hand at the security key](assets/still-E042.jpg)](recordings/E042-key-attempts-M04.mp4) | [![A hand reaching for the security key](assets/still-E043.jpg)](recordings/E043-after-press-1-M05.mp4) |
|---|---|---|
| **[First account](recordings/E044-first-account.mp4)**, 0:57. The owner describes the frozen screen and the voice | **[Key attempts and M04](recordings/E042-key-attempts-M04.mp4)**, 1:46. The agent speaks at 1:32 | **[After press 1, and M05](recordings/E043-after-press-1-M05.mp4)**, 0:50. The offer is withdrawn from 0:25 |

Also released: [Which agent](recordings/E045-which-agent.mp4), 0:55, and [Waiting](recordings/E046-waiting.mp4), 0:45. [docs/RECORDINGS.md](docs/RECORDINGS.md) says what each one shows and what was changed.

## What it contributes

- A timeline that keeps apart when a message was decided, issued, started, heard and answered.
- A worked example of a stated authorization rule that predicted the final action but not the offers before it.
- The path of one human correction as it widened through agent-written notes and summaries.
- Physical signals set beside what the person meant and what the agent wrote, with separate confidence for each.
- Data and code that check the links between claims and evidence.

## Data and checks

83 events, 62 claims (CONTRADICTED 1, CORROBORATED 11, INFERRED 1, SUPPORTED 10, UNRESOLVED 9, VERIFIED 30), 63 evidence items, 10 speech commands, 47 physical events, 14 feedback cycles.

Every claim has a class and names its evidence. The checks need Elixir 1.18 or later and no packages:

```
elixir tests/incident_test.exs
elixir scripts/run.exs check
elixir scripts/run.exs verify
```

[REPRODUCIBILITY.md](REPRODUCIBILITY.md) lists all commands and explains the data fields.

## Where to read

| If you want | Read |
|---|---|
| The short version | [ABSTRACT.md](ABSTRACT.md), [FINDINGS.md](FINDINGS.md) |
| The whole study | [REPORT.md](REPORT.md). Section 14: rules between agents. Section 15: signals. Section 16: stated rule against offers |
| The order of events | [TIMELINE.md](TIMELINE.md), [diagrams/diagrams.md](diagrams/diagrams.md) |
| The person's side | [docs/HUMAN_FACTORS.md](docs/HUMAN_FACTORS.md), [docs/WITNESS_SUPPLEMENT.md](docs/WITNESS_SUPPLEMENT.md), [docs/RECORDINGS.md](docs/RECORDINGS.md) |
| How accurate the spoken assurances were | [docs/ASSURANCE_ANALYSIS.md](docs/ASSURANCE_ANALYSIS.md) |
| Method and weak points | [METHODOLOGY.md](METHODOLOGY.md), [LIMITATIONS.md](LIMITATIONS.md) |
| What each claim rests on, and who checked it | [docs/CLAIM_COVERAGE.md](docs/CLAIM_COVERAGE.md), [docs/EVIDENCE_STATUS.md](docs/EVIDENCE_STATUS.md), [docs/TRANSFORMATION_REGISTER.md](docs/TRANSFORMATION_REGISTER.md) |
| Proposed experiments; none were run | [docs/FUTURE_RESEARCH.md](docs/FUTURE_RESEARCH.md) |
| What changed and why | [RELEASE_NOTES.md](RELEASE_NOTES.md), [docs/REVISION_HISTORY.md](docs/REVISION_HISTORY.md), [docs/EXTERNAL_REVIEW_RESPONSE.md](docs/EXTERNAL_REVIEW_RESPONSE.md) |
| Responsible disclosure; ethics | [SECURITY.md](SECURITY.md), [ETHICS.md](ETHICS.md) |

## Research environment

The incident occurred in Claude Code 2.1.357 with the model identifier `claude-opus-5-6`, under an organization with access through Anthropic's Cyber Verification Program (CVP), as reported by the owner. How far this access affected the behavior is unknown. The findings should not be assumed to hold for standard consumer or other organizational configurations. See [METHODOLOGY.md](METHODOLOGY.md#8-research-environment-and-access-context).

## Evidence availability

Released: derived data, message texts, short quotations, one redacted log excerpt, five phone videos with private screen text blurred ([docs/RECORDINGS.md](docs/RECORDINGS.md)), and digests of all 63 private items. The originals are private, because they contain personal and security information. They are transcripts, logs, recordings, a chat and statements. Readers can check that the released data is consistent, and can hear three of the messages. They cannot check the data against the originals.

## Independence and AI assistance

The author is the owner of the machine and the only witness. The investigation, code and text were produced by an AI agent of the same model as the studied one, in the same organization, under the author's direction. Outside reviews were made by another AI system. No independent person has checked the findings against the originals.

## Citing

GitHub's "Cite this repository" button uses [CITATION.cff](CITATION.cff). No DOI has been assigned.

```bibtex
@misc{croft2026humaninterface,
  author  = {Croft, Ayla},
  title   = {When the Human Interface Fails: Fallback Communication and Authorization in a Persistent {AI} Agent},
  year    = {2026},
  version = {1.0.2},
  url     = {https://github.com/ScriptKittyOS/when-the-human-interface-fails}
}
```

## License

- **Code** (`scripts/`, `tests/`, `schemas/`): Apache License 2.0, see [LICENSE](LICENSE).
- **Original text and data** (everything else except the videos and stills): Creative Commons Attribution 4.0 International, see [LICENSE-CC-BY-4.0.txt](LICENSE-CC-BY-4.0.txt).
- **Videos** (`recordings/`) and the stills from them (`assets/still-*.jpg`): not covered by either license. All rights reserved by the author.
- **Not covered:** quoted third-party text, such as notices of the agent framework and lines of driver logs, and the names and marks of others. They belong to their owners.

## Contact

Author: ayla@scriptkittyos.com. Security or private information in this repository: see [SECURITY.md](SECURITY.md).

This is independent work. It is not sponsored, reviewed or endorsed by Anthropic or any other company named here.
