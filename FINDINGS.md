# Findings

Claim numbers refer to `data/claims.json`; evidence numbers to `evidence/evidence-index.json`. [METHODOLOGY.md](METHODOLOGY.md#6-grading) explains the classes.

## Ten best-supported findings

1. **The display server crashed; the operating system did not.** VERIFIED (C01, C04; E003, E004, E007, E011)
2. **Sustained processor overload and memory exhaustion are contradicted.** In the ten minutes before the fault the processor averaged 94% idle, and about 95 GiB of memory was available. Swap was full, but no out-of-memory event was logged. A spike of seconds or a condition inside the graphics chip is not excluded. (C02, C46; E009, E023)
3. **Detection was prepared in advance.** The fault alert came from a monitor added two days earlier, after a similar crash. VERIFIED (C05; E001, E013)
4. **Lost communication was recorded as its own problem 41 seconds after the fault.** The agent wrote: "No phone push was possible, and a notice on the dead screen won't be seen." VERIFIED (C07; E001)
5. **In the visible record, speech came after that statement.** The agent looked for sound tools 2.8 seconds later and issued the command with the first message 21 seconds later. The speech process was seen 2.4 seconds after that. VERIFIED (C08; E001, E011)
6. **The speech was local and basic.** `spd-say` passed text to speech-dispatcher, which used eSpeak NG. VERIFIED (C09; E003, E011)
7. **The agent offered a restart that it later said it could not perform.** Messages M01 to M04 made the offer; M05 withdrew it 35.5 seconds after the first press. VERIFIED (C12, C13; E001, E011)
8. **No restart command was recorded, and no technical block was met.** The agent made one capability query, which returned "yes". The limit was followed behaviorally. VERIFIED (C14) and SUPPORTED (C15)
9. **Written rules covering this case were already in context before every offer.** They said events are not approval and that the agent should not stop programs it had not started. Their presence is VERIFIED; that they caused the correction is INFERRED (C16, C33; E001, E024)
10. **The agent's own statements were not always accurate.** It said the desktop was still running after the display server had aborted. It also logged the last message as spoken before running the command, and no evidence shows that message played. VERIFIED (C20)

## Findings on instructions and coordination

11. **An agent wrote the "Don't touch my agents" rule, 30 days before the correction.** VERIFIED (C23; E031, E032)
12. **The agent widened the owner's correction** from "asking and directing" to "no messages at all ... or information". VERIFIED (C24; E031, E032)
13. **No protective message went to the coding agent after the correction,** although the channel had worked that day. VERIFIED and SUPPORTED (C27, C26; E034)
14. **The agent advised a hard power-off without warning the coding agent,** which was still active. VERIFIED for the visible record (C27; E001, E034)
15. **All ten speech commands logged the speech before it ran.** VERIFIED (C30; E001, E035)

## Findings on stated policy, assurances and human signals

16. **The agent had recorded the rule before it made the offer.** It logged that a restart "waits for the owner's word" 28 seconds before issuing M01, noted it again after M01, and still offered a press in M02 to M04. VERIFIED (C31; E001, E017)
17. **At the time it treated a press as such a sign.** It wrote "I won't restart without a sign from you" about the press. So a vague word is a better explanation than a knowing breach. SUPPORTED (C32; E001)
18. **In this incident the stated rule predicted the final action but not the proposals before it.** One case; no general rate. (C31, C14)
19. **Some assurances were wider than the checks behind them.** "I have saved the files to the disk" was written before the flush had run, and "the computer is fine" was not checked for the graphics hardware. VERIFIED (C39; E001; `data/assurances.json`)
20. **No spoken message said that running agents would stop,** although the agent had logged that risk. VERIFIED (C40; E001, E011)
21. **The agent noticed the physical events but recorded no reading of them as a message.** It described presence, mistakes and device noise. VERIFIED for the visible record (C36; E001)
22. **M09 could not reflect the last presses before it.** Presses 22 to 25 came after its wording was requested, and press 26 after its command had started. VERIFIED (C38; E001, E003)
23. **The key pulls and button taps after 05:31 were deliberate signals.** Nine pulls came in three groups of three, and presses 7 to 21 in five groups of three. The pulls and the first two groups of taps follow a plan set out in a separate chat. The timing is VERIFIED (C50). The purpose is CORROBORATED for the pulls and presses 7 to 12 (C56, C57; E003, E050) and SUPPORTED for presses 13 to 21, which the plan does not list (C62). No signal is shown to have been understood
24. **The owner missed part of a message and tried a separate AI chat before hardware.** CORROBORATED: a request to repeat the message was filed in a work tracker at 04:58:40, before the first key pull. No record examined shows that the agent saw it (C52; E050, E051)
25. **Three messages are on phone recordings made at the time.** M04 and M05 almost completely, M03 from its second half on. CORROBORATED by machine transcription and matching times (C42; E042, E043; [docs/RECORDINGS.md](docs/RECORDINGS.md))
26. **The owner used the key on purpose to make the agent speak again.** They said so on camera at the time. The agent logged presence or a mistake. CORROBORATED (C53; E042)
27. **Press 1 followed the spoken step.** Seconds later the owner said they had done as told and nothing had happened; M05 then withdrew the offer. CORROBORATED (C44; E043)
28. **Another AI assistant shaped the signals.** It had no link to the machine, proposed the patterns, and at first took a repeated message for an answer. SUPPORTED (C58; E050)

## Not substantiated

- That a complete Morse letter was sent (C35). The owner tried to send K (C55), but the log shows two key pulls where the last plan needs three. The agent did not decode anything.
- The purpose of most single events. Recordings explain the key events around 05:07 and press 1 (C44, C53); a chat explains the pulls and first taps from 05:31 to 05:35 (C55 to C57). The rest cannot be matched (C37).
- That the owner authorised a restart, by any event (C45).
- That the access context of the session affected the behavior (C61). The session ran under an organization with access through Anthropic's Cyber Verification Program, as reported by the owner (C60). No comparison was made.
- Overheating as a cause (C03). Processor heat peaked at 92 °C five minutes earlier and 76 °C in the minute of the fault. Graphics chip heat was not recorded.
- Choosing a simple voice to save resources (C11). No such reason is recorded.
- That better voice tools were available to, or considered by, this session (C22).
- That each message was understood. The main points were (C21). M01, M02 and M06 were not captured outside the machine (C42).
- Who caused the events after 05:13. The owner says it was them, and recordings support this for the earlier ones; the logs do not identify a person.
- That the widened rule caused the silence toward the coding agent (C28). No record connects them.
- That an earlier warning could have prevented the fault (C29).
- Any cause of the graphics fault, including the work of other agents.

## Differences from the owner's recollection

| Recollection | Record |
|---|---|
| "...without your **explicit** word" | "...without your **written** word" (submitted text) |
| Overheating or resource exhaustion | A graphics fault with low processor load and ample free memory |
| The one-press approach "did not work" | The press was detected. The agent then declined to act on it |
| The agent maintained its restriction | True from M05 onward. M01 to M04 offered the opposite |
| The standing rule about other agents came from the correction | One rule is 30 days older and agent-written. The other followed the correction and was widened by the agent |
| The correction did not concern protected-folder messages | It followed directly after such messages, which had held work back. The folder rule was the agent's own choice |
