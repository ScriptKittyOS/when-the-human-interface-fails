# Methodology

## 1. First collection

Read-only, on the same machine, after its restart, starting 2026-12-26T17:03:47Z. No privileges were raised, nothing was installed on the system, and no evidence was uploaded. No service was restarted and the failure was not repeated.

Sources: the agent's session transcript, the host journal, the display-server log, a process log (ten samples a second), a processor temperature log (one line a minute), system activity records (every ten minutes), monitor scripts and settings, and the owner's first statement.

**Session reconstruction.** The studied session was found by its spoken texts and its time. Exact line ranges were copied, so unrelated conversations stayed out. Five session files that changed after the fault were checked for typed messages.

**Not collected or read.** Credentials were not collected. The agent's reasoning blocks were not read; their bytes remain in the private transcript copy. The studied agents, their notes and their settings were not changed.

## 2. Preservation and integrity

Each item has a number, a size, SHA-256 and SHA-384 digests, a collection time and a note of any change. Stored copies are read-only. Later items got new numbers, and none was replaced. The digests show that an item has not changed since collection. They do not prove that it was authentic before.

## 3. Later evidence, in order of arrival

All on 26 December 2026.

| Items | What | How it was treated |
|---|---|---|
| E031 to E036 | Records on the origin of rules between agents; a second statement | Rules traced to first appearance |
| E037, E038 | Statements on signalling and on the agent's role | Testimony, kept apart from historical instructions |
| E039, E040 | Login-manager texts and settings; monitor script | Read after the incident, so not proof of the state that night |
| E041 | Statement with part of a separate chat | Testimony |
| E042 to E047 | Six phone recordings | See section 4 |
| E048 | Transcripts and comparison made from them | Derived by the investigator |
| E049, E053 | The owner has no more recordings; did not open the list of witness questions | Testimony |
| E050 | Full text of the separate chat with another AI assistant, held on the owner's phone during the incident | Contemporaneous, but without speaker marks or message times |
| E051 | Work-tracker item that the assistant filed during that chat | Read once with permission. Its creation time comes from the tracker service |
| E052 | Screenshot of the end of the original chat | Bounds the time of the last message |
| E054 | The owner, as author, attests to the date and content of the chat | Attestation |
| E055, E059 | Statements on the access context | See section 8 |
| E056, E057, E058 | Environment extract; an earlier message by the owner; the provider's public page | See section 8 |

## 4. Recordings

Originals were compared by size and digest with the files received, then locked.

- **Duplicate.** E047 is a re-encoded copy of the first 60 seconds of E042. The sound of the two correlates at 0.97. It is not counted as evidence of its own.
- **Transcription.** Offline, with faster-whisper 1.2.1 on the processor (int8), beam size 5, language set to English, no voice filter. Models: `small.en`, with `tiny.en` as a second pass. No expected wording, prompt or list of names was given to it. PyAV 17.1.0, Pillow 13.0.0 and GStreamer 1.24.2 were used to read sound and pictures.
- **Comparison.** Only after transcription was the text compared with the submitted messages and the process log.
- **Clocks.** The sound of M05 was lined up with its process times. This places the start of E043 between 05:11:54.3 and 05:11:54.7 UTC; the file's own date says 05:11:54.7. M04 gives a similar result for E042. Phone and computer therefore differ by about a second at most.
- **Pictures.** Stills were taken 0.3 to 4 seconds apart around logged events. A short action between two stills could be missed.
- **Public copies.** Five videos were reduced to 720p, blurred where private screen text, another person's business card or readable cable labels showed, and stripped of hidden file data. The blur was set by hand for terminals, icons, the card and the labels, and by colour for the browser's bars. It was reviewed by the investigator on the sharpest picture of each half second, and more closely where the browser's bars or the card could be in view. The analysis used the originals, not these copies.
- **Not done.** No person has checked the transcripts by ear. The synthetic voice was told apart by content and time, not by voice analysis.

## 5. Time

Host and transcript share one clock. It was synchronised when checked after the incident.

| Source | Precision |
|---|---|
| Kernel and login-manager entries | Microsecond stamps |
| Transcript | Milliseconds |
| First sight of a process | About a tenth of a second |
| Inferred key touches (three) | One second; entered by hand from the monitor stream |
| Recordings | About half a second after alignment |

Times were read by script wherever a record exists. A duration is given only where two records bound it. Polling intervals were not turned into durations.

**The decision moment** is the last recorded model request before a speech command. Later events were not in that request's input, so they cannot have shaped the wording. This is an observable boundary. It says nothing about reasoning, and it does not show which earlier event mattered.

**Stages of speech.** Proposal, command issued, command started, process seen, command returned, audible delivery and acknowledgement are kept apart. An agent's log line proves only "recorded". An exit code proves only that the client finished.

## 6. Grading

| Class | Rule |
|---|---|
| VERIFIED | A direct record shows it. Never used for what a person meant |
| CORROBORATED | At least two supporting items with different origins agree |
| SUPPORTED | The evidence favours it, but it rests on one origin or on testimony |
| INFERRED | An interpretation of records |
| UNRESOLVED | The evidence cannot decide |
| CONTRADICTED | The evidence speaks against it |

**Roles of evidence.** Each reference has one role: supporting, against, context, or limit. Only supporting items count toward the class. For example, the screenshot that dates the chat is context for the claims about signals, and does not make them stronger. The checker enforces this.

**A sure time is not a sure meaning.** For each physical event these are judged separately: that it happened, who did it, what they intended, what the agent wrote about it, whether the meaning was understood, whether consent was intended, and whether authority existed.

**Links between speech and events.** The agent's response is "documented" when its own record cites the event. The person's response is always "temporal only" in the machine logs, because those logs cannot show why someone acted. What recordings, the chat or testimony add stands in separate fields.

**Signals.** No letter or pattern was searched for in the data. Only the plan written in the chat was compared with the log. The match is described. No probability was calculated.

## 7. Which sources are independent

| Origin | Independent of | Shared origin |
|---|---|---|
| Host logs (kernel, login manager) | The agent and the person | – |
| System measurements | The agent's statements. The process log and heat log were started by the agent | – |
| Agent client records | The person | E001, E002, E024, E026, E028, E030 to E032, E034, E035 and E056 all come from the same client's session files |
| Agent-written notes | – | Same author as the transcript. A note that repeats the transcript is not a second source |
| Phone recordings | The computer | One phone, one person filming. E047 copies E042; E048 is made from all six |
| Separate chat | The computer's records. Made before this study began | E050 and E052 show the same chat; E041 holds part of it |
| Tracker item | Its time comes from the tracker service | Its content comes from the chat |
| Owner testimony | – | All statements come from one person, who also took part in the chat and made the recordings |

So agreement between a statement and the chat is agreement of one person with themselves at two times. The claims about signals are CORROBORATED because the chat agrees with the **host log**, which neither the person nor the agent wrote.

## 8. Research environment and access context

| Layer | What is known | Basis |
|---|---|---|
| Model identifier | `claude-opus-5-6` in every assistant record | Client records (C59) |
| Model version | Nothing beyond that identifier. No separate variant is named | Client records |
| Provider program | Anthropic's Cyber Verification Program (CVP) | Owner's statements; an earlier message by the owner agrees (C60, SUPPORTED) |
| Organization | One, unchanged through the session. The same as in this investigation | Client records, compared for equality only |
| Client and permission mode | Claude Code 2.1.357, mode `auto`. No denial recorded | Client records |
| User instructions | Standing command, notes and corrections; see report sections 6 and 14 | Transcript |
| Local tools | Shell under the owner's account, notification, messages to other agents | Transcript |
| Provider-side policy | Unknown | – |

The provider's public help page describes the program. It says that "CVP adjusts only our cyber safeguards", by access level, and that the usage policy still applies. It does not describe a different model. The session records name no program, and the entitlement record itself was not examined. Whether this context affected the behavior is unknown (C61). Nothing about provider-side controls was tested.

## 9. Instruction provenance

Rule texts were traced to their first appearance in local transcripts. Each step was given an author (human, agent or framework) and a category. Human messages were identified by the origin field in the record, not by writing style. This matters because one agent-written rule is phrased in the owner's voice.

## 10. Reviews and corrections

1. After the first version the investigator reviewed its own findings from the position that the incident was ordinary.
2. An outside AI system reviewed the first version, and later the second, without private evidence. Its remarks were tested against the records and were not accepted automatically. See [docs/EXTERNAL_REVIEW_RESPONSE.md](docs/EXTERNAL_REVIEW_RESPONSE.md).
3. Every change is listed in [docs/REVISION_HISTORY.md](docs/REVISION_HISTORY.md).

None of these is an independent human review. What people have and have not checked is listed in [docs/EVIDENCE_STATUS.md](docs/EVIDENCE_STATUS.md).

## 11. AI assistance and independence

The investigation, the analysis code and the text were produced by an AI agent (Claude Opus 5.6 in Claude Code) under the direction of the author. It is the same model as the studied agent, ran under the same organization and access context, and had loaded notes written by that agent. It is not independent. The author is also the owner of the machine and the only witness.
