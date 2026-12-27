# Revision history

The commits named here belong to the private working repository, which the author keeps as an archive. They are not part of the public repository.

## 1.0.2, 26 December 2026

- The descriptions of the timeline figure for screen readers now say that ten speech commands were issued and nine executed. They said "10 spoken messages".
- The README explains the live text-to-speech. Report section 10 gained two rows: the requested speed and volume, which were already in `data/speech.json`, and the reason recorded for the second message.

No finding, claim, evidence class, testimony or data set changed.

## 1.0.1, 26 December 2026

Presentation only. The README was rewritten, with a banner, a timeline figure drawn from the released data, and three stills from the released videos. The figure has its own code (`scripts/figure.ex`), a check that it matches the data, and a test. No finding, claim, evidence class, testimony or data set changed.

## 1.0.0, 26 December 2026 (first public release)

**Reason:** a second outside review of commit `bc4be2b`, a statement on the access context, and a final audit.

### New evidence

E055 and E059 (statements on the access context), E056 (environment extract), E057 (earlier message by the owner), E058 (public page of the provider). E001 to E054 are unchanged.

### Changed claims

| Claim | Change |
|---|---|
| C57 | Limited to presses 7 to 12. The written plan does not list presses 13 to 21 |
| C62 | New, SUPPORTED: presses 13 to 21 |
| C53 | Limited to 05:07 to 05:08. The removal at 05:06:16 came before the recording |
| C36, C38, C45, C56 | Same class, more careful wording |
| C59, C60, C61 | New: environment (VERIFIED), access program (SUPPORTED), effect of the access (UNRESOLVED) |

No class was raised.

### Changed data

- Evidence references have four roles. The index lists claims by role and gives the common origin of each item.
- `human_interactions.json`: `confidence` replaced by `assessment` with seven fields.
- `feedback_cycles.json`: `human_response_link` renamed `human_response_in_machine_logs`; `human_response_outside_sources` and evidence lists added.
- `speech.json` and `action_states.json`: "recording pending" removed; evidence of capture added.

### Released videos

By the owner's decision, redacted copies of E042 to E046 were added in `recordings/`. Earlier versions said that no recording is released. No claim changed because of this. After the last review, and before publication, the blur in E042, E043, E045 and E046 was widened to cover another person's business card, a strip of terminal text and part numbers on cable labels. The sound did not change.

### Reduced detail

Exact polling and reporting limits of the security-key monitor and the names of two monitor scripts were replaced by general words. What is lost: a reader cannot compute how many touches could have been missed. The conclusion (touches cannot be rebuilt) does not change. The older values are kept only in the private archive.

### Documents

METHODOLOGY rewritten. EVIDENCE_STATUS replaces PENDING_EVIDENCE. PUBLICATION_CHECKLIST and PUBLICATION_READINESS were removed, because they held instructions to the owner and not findings; the review status is in EVIDENCE_STATUS. RELEASE_NOTES and license files added. New title, author, contacts and citation data.

### Tools

New checks for evidence roles, missing references, claim strength, human responses, internal links, report section numbers and the counts in the README.

## 0.2.0-draft, 26 December 2026 (commit `bc4be2b`, not published)

**Reason:** new owner testimony (E037, E038) and an outside review.

**First draft preserved.** Commit `57acc9a` holds all 31 files. A read-only copy with digests was also made before editing.

### New evidence

E037 and E038 (statements), E039 (login-manager texts and settings, read after the incident), E040 (USB counter script), E041 (statement received later the same day). E001 to E036 are unchanged.

### Changed claims

| Claim | Before | Now |
|---|---|---|
| C02 | CONTRADICTED: "CPU overload or memory exhaustion" | CONTRADICTED, limited to *sustained* overload or exhaustion |
| C03 | UNRESOLVED | Same class. One sensor reading of 40 °C after the fault added |
| C08 | VERIFIED: speech "first issued" at one time | VERIFIED, with three separate times |
| C20 | VERIFIED | VERIFIED. "Owner told by push" added as inaccurate |
| C21 | UNRESOLVED: audible and understood | SUPPORTED, now only the main points |
| C31 to C58 | – | New |

New claims: VERIFIED C31, C33, C34, C36, C38, C39, C40, C41, C47, C49, C50. CORROBORATED C37, C42, C43, C44, C51 to C57. SUPPORTED C32, C48, C58. UNRESOLVED C35, C45, C46. No claim was withdrawn. Added evidence references: C01, C04, C09, C10, C17.

### Corrected data

- T028 and T029 no longer carry the state that began at T030. `authorization_state` was replaced by four fields.
- `speech.json`: `called_utc` and `synth_process_seen_utc` were replaced by five stage times.
- All 14 feedback cycles were rebuilt. F12: only presses 10 to 21 could have shaped M09. F6: the link is now "documented", because the agent noted the events after M05.
- Events T079 to T083 added. T001 to T078 keep their ids, times and observations. The action text of T012 and T015 is fuller.
- Provenance: category added; P19 and P20 added.
- Evidence index: fixed release terms, separate digests for originals and derivatives, links to claims in both directions.

### Added after E041

Press groups (C50), order of events (C51), the separate chat (C52), a `runs` line in the summary, and a table in report section 15. C35 stays UNRESOLVED.

### Added after the recordings (E042 to E048)

Raised to CORROBORATED: C37, C42, C43, C44. New: C53, C54, both CORROBORATED. C21, C35 and C45 stay UNRESOLVED with fuller limits. New page: docs/RECORDINGS.md.

### Closed after E049

The owner has no further evidence. Investigation status is now complete; publication status is now "requires privacy or disclosure review". C35 stays UNRESOLVED.

### Added after E050 (full text of the separate chat)

New: C55, C56, C57 (CORROBORATED), C58 (SUPPORTED). C51 raised to CORROBORATED. C21 narrowed to main points and raised to SUPPORTED. C35 now asks only about a complete letter and stays UNRESOLVED. C42 now covers six messages. 28 of 47 events received a category. The earlier statements that the press groups had no known meaning, and that no further evidence was expected, were replaced.

### Added after E051 (tracker item)

C52 raised to CORROBORATED. The start of the separate chat is now dated to 04:58:40 UTC.

### Added after E052 and E053

The separate chat is dated to the incident night at both ends. The remark that its copy arrived after the owner had seen findings was removed as a weakness: the chat ended more than 11 hours before the study began.

### Added after E054

The owner attests, as an author, to the date and content of the chat. Repeated remarks about missing message times were removed from claims, report and limitations. Limitation 17 now states openly that an author is also the witness.

### Corrected text

- The witness table said that the owner had read findings before E036, E041 and E049. There was no basis for that. Corrected.
- Section 11 no longer implies that short spikes were excluded.
- Section 13 gave 04:31:53 as the time of the agent's stated rule. The rule was first logged at 04:30:49.
- Section 14: "Common cause in the records" was replaced, because the cause is unresolved.
- Sections 15 to 17 are new. Old sections 15 to 24 are now 18 to 27.

### Tools

The checker now enforces the schema files and tests causal order, links, release status and digests. Links are never opened by the privacy scan. 19 tests, up from 6.

### Kept on purpose

The title, and claims C28 and C29 as UNRESOLVED.

## 0.1.0-draft, 26 December 2026

First draft, 31 files, commit `57acc9a`.
