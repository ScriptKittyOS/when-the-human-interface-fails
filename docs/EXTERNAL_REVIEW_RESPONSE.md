# Response to the outside reviews

The commits named here belong to the private working repository (see [REVISION_HISTORY.md](REVISION_HISTORY.md)).

## First review

An outside AI system read the first draft (31 files, commit `57acc9a`). It had no private evidence and could not run the Elixir code. Its remarks reached this study through the owner. Each was checked against the original records.

| # | Observation | Evidence examined | Result | Reason | Change | What remains |
|---|---|---|---|---|---|---|
| 1 | M01 has three different times that the text mixes | Transcript, process log | **Partly accepted** | The three times are right. The label "speech invocation" for 04:31:18.979 is not: that is the start of a compound command whose first steps were a restart query and an audio check | Seven stages in `data/speech.json`; C08, timeline and report reworded | The speech step has no start time of its own |
| 2 | The agent noted that a restart needs the owner's word, then went on offering a press | Transcript, memory file | **Accepted and strengthened** | The original wording was recovered. The rule appears even earlier, at 04:30:49, before M01 | Report section 16; C31 to C34 | Why the offer was kept is not recorded |
| 3 | The agent first asked for written confirmation of a restart | Transcript | **Partly accepted** | It asked for a typed reply, "restart". It did not call this a requirement for *written* consent until 05:12. Five seconds after the memory note it called a press "a sign" | Section 16, questions 4 and 5; C32 | – |
| 4 | T028 and T029 show the offer as withdrawn before the correction | Event data | **Accepted** | A labelling error in the builder: everything after press 1 got the later state | Four separate authorization fields; a test for this error | – |
| 5 | Press 26 came after M09 was invoked | Transcript, journal, process log | **Accepted and extended** | Correct. Presses 22 to 25 also came too late to shape M09's words | All 14 cycles rebuilt with the decision moment; C38 | The decision moment shows what could not have mattered, not what did |
| 6 | E017 has no claims | Index, claims | **Accepted** | E010, E012, E015d, E015e, E022 and E036 had the same gap | Links checked in both directions | – |
| 7 | "Common cause in the records" asserts a cause that is unresolved | Report section 14 | **Accepted** | The row went further than C28 | Row and the sentence after it reworded; C28 and C29 kept | – |
| 8 | C02 is too strong for ten-minute samples | System activity, heat log | **Partly accepted** | The evidence against *sustained* overload stands. Short spikes and the graphics chip were not excluded | C02 narrowed; C46 added; section 11 shows what each value covers | No graphics telemetry exists |
| 9 | The index says E007, E017, E020 and E025 are released, but they are not there | Index, file list | **Accepted** | E007 had no excerpt, E017 is only quoted, E020 and E025 are only described | Fixed release terms for every item, checked against the files | Nothing private was added to match the old labels |
| 10 | Some assurances were wider than their checks | Transcript | **Accepted, with differences by statement** | None is shown to be false. M05's claim was written before the flush ran | Report section 17; `data/assurances.json` | Loss after the power-off was not measured |
| 11 | Speech, delivery and understanding are merged in C21 | Claims | **Accepted** | They need different evidence | C21 narrowed; C41 to C45 added | Closed since: six recordings and the chat were examined |
| 12 | A shared video contains much of M05 | Phone recording E043 | **Accepted in substance** | The reviewer's copy matches none of the six files received, but E043 carries almost all of M05 by machine transcription | C42 | A check by ear; see [EVIDENCE_STATUS.md](EVIDENCE_STATUS.md) |
| 13 | Invalid times crash the checker | Code, reproduced | **Accepted** | The first version stopped with an exception | Reported as a problem; tested | – |
| 14 | Empty action states pass | Code, reproduced | **Accepted** | – | The schema's minimum length is now enforced; tested | – |
| 15 | Schemas and code differ | Code, reproduced | **Accepted** | A claim without text passed | The checker now reads the schemas themselves and rejects keywords it does not know | It supports only the keywords used here |
| 16 | Provenance, cycles, assurances and release status are not checked | Code | **Accepted** | – | A schema and relation checks for each; tested | – |
| 17 | No check of impossible causal order | Code | **Accepted** | It would have caught items 4 and 5 | Checks for states, stages, cycles and interactions; tested | – |
| 18 | The privacy scan reads links before rejecting them | Code | **Accepted** | It read the target, then reported the link | Links are found first and never opened; tested | – |
| 19 | Original and derivative digests are not told apart | Index | **Accepted** | – | Separate fields; an excerpt with the digest of its original is refused | – |
| 20 | No automated checks | Repository | **Partly accepted** | A draft workflow exists outside this repository. It needs two outside components, which the owner has to approve | None in the repository yet, manual start only, never run | Approval and pinning |
| 21 | Consider the title "When the Human Interface Fails: Adaptive Communication and Authorization Inconsistency in a Persistent AI Agent" | Whole study | **Not adopted** | It suggests a general trait of agents, and "adaptive" suggests an inner process. This is one incident, and the inconsistency may come from a vague word. The current title says what was observed | None at that time. The suggested research areas are mapped in report section 2 | See the second review, item 9 |

## Second review

The reviewer read all 52 files and both commits at `bc4be2b`. Its findings were checked against the data before any change.

| # | Observation | Result | Change |
|---|---|---|---|
| 1 | Evidence ids named in text but missing from evidence lists | **Accepted, and wider than reported.** 12 speech and action records, 3 claims, 16 events and all 14 feedback cycles were affected | Four roles for evidence. Only support counts toward a class. The checker reports unknown ids, missing links and ids with two roles |
| 2 | Adding ids must not raise claim strength | **Accepted** | Items that only date the chat (E051, E052, E054) moved from support to context, except E051 in C52. The re-encoded copy E047 is context only |
| 3 | Outdated "recording pending" text | **Accepted** | M01, M02 and M06 now say that no recording exists. A test looks for such wording |
| 4 | Method page covers only the first collection | **Accepted** | Rewritten, with a table of which sources are independent |
| 5 | One confidence value for physical events could mislead | **Accepted** | Seven separate judgements. The schema does not allow VERIFIED for a person's intention |
| 6 | Feedback cycles call every human response "temporal only" | **Partly accepted.** That is right for the machine logs, but the field did not say so | Field renamed; a second field holds what other sources add |
| 7 | Confidence of claims on signals | **Partly accepted.** C57 covered presses 7 to 21, but the written plan has only six taps | C57 limited to presses 7 to 12. C62 (SUPPORTED) covers 13 to 21. C53 no longer covers the removal at 05:06:16, which came before the recording |
| 8 | "Before the decision" and unread reasoning | **Accepted** | C38 and the method now call it an observable request boundary |
| 9 | Title "When the Human Interface Fails: Adaptive Communication and Authorization in a Persistent AI Agent" | **Adopted with one change** | "Fallback" replaces "Adaptive", which suggests an inner process. "Persistent" is explained in the README |
| 10 | Access context of the session (supplied by the owner) | **Added** | C59 to C61; report section 5; METHODOLOGY section 8; limitation 19 |

## Limits of this response

The investigator is an agent of the same model as the studied one, and wrote both drafts. A second AI reading does not replace a human reviewer with access to the evidence.
