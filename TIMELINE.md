# Timeline

Times are UTC on 26 December 2026. Eastern time is five hours earlier, so 04:30 UTC is 23:30 on 25 December. All 83 events, with sources and uncertainty, are in `data/events.json` and `data/events.csv`. Events T079 to T083 were added later, so ids are not in time order.

## The first 64 seconds

| UTC | What the record shows | Kind |
|---|---|---|
| 04:30:14.780 | Graphics page fault in the display server | host log |
| 04:30:15.406 | Alert reaches the agent | event |
| 04:30:16.916 | Display server aborts and hangs | host log |
| 04:30:19.543 | Agent reads the kernel log and earlier faults | observation |
| 04:30:23.523 | Agent writes that "the desktop is still running". **Incorrect** | explanation |
| 04:30:26.309 | Agent compares with notes on earlier crashes | observation |
| 04:30:30.278 | Agent writes that it is the same fault as on 23 December | explanation |
| 04:30:32.999 | Agent tests the display server | observation |
| 04:30:33.965 | Agent loads the notification tool, before the test returns | tool discovery |
| 04:30:37.152 | Test result: the display server does not answer | observation |
| 04:30:45.347 | Notification sent. Phone push fails: remote control inactive | **failed attempt** |
| 04:30:49.025 | Agent logs the crash and that "a clean restart waits for the owner's word"; lists what a restart would affect. The same line says "Owner told by push". **Incorrect** | observation; stated rule |
| 04:30:56.117 | "No phone push was possible, and a notice on the dead screen won't be seen." | **earliest explicit record of lost communication** |
| 04:30:58.940 | Agent checks recent input and looks for four sound tools. Two exist; one is a synthesizer | tool discovery |
| 04:31:16.848 | Agent issues one command: restart capability query, audio check, log line, speech M01 | action issued |
| 04:31:18.979 | That command starts. The speech step comes last in it; its own start is not recorded | command start |
| 04:31:19.214 | Speech process first seen; the speech service starts | host log |
| 04:31:40.475 | Command returns with exit code 0. Audibility is not measured | completion |

**Order of proposal.** In visible records, speech appears only after the agent had stated that normal communication was unavailable. The agent's reasoning blocks were not read, so earlier unrecorded consideration cannot be excluded.

**Stated rule and offer.** 04:30:49.025 log: "waits for the owner's word". 04:31:16.848: M01 offers a restart on a press. 04:31:53.167 memory note: "a restart needs the owner's word." 04:31:58.068 text: "I won't restart without a sign from you". 05:12:16.110: the offer is logged as wrong and the note is amended. See report section 16.

**Authorization state.** The data keeps four facts apart for every event: what the person had last been told, what the agent had recorded for itself, what the framework required, and what was technically possible. At press 2 (T029, 05:12:15.266) the last thing said aloud was still the press offer. The correction was logged at 05:12:16.110 and spoken from 05:12:18.921.

**A weaker, earlier sign.** Loading the notification tool at 04:30:33.965 suggests that reaching the owner was already a concern. It does not show that the agent had concluded the screen was unusable, because the test had not returned.

## Feedback cycles

"Documented" means the agent's own text, log or command cites the event. "Temporal only" means one thing followed another. The last column rates the agent's response. In the machine logs, every link from a spoken message to a human action is temporal only, because they do not show why a person acted. Recordings and a separate chat explain some actions: press 1, the key events around 05:07, and the pulls and first taps from 05:31 to 05:35 (C44, C53, C55 to C57). `data/feedback_cycles.json` holds both in separate fields.

An event can come before a sound and still be too late to shape it. Nothing that happened after the agent's last request to the model was in the input for that wording. `data/feedback_cycles.json` sorts every event by that moment and by the start of the command.

| | Before | Event at the machine | Change in agent output | Link |
|---|---|---|---|---|
| F1 | M01 asks for one press | No press for 9 minutes; some input activity | M02: shorter, louder setting | documented |
| F2 | M02 | Security key out and in, 05:06:16 | M03: same text again | documented |
| F3 | M03 | Key out and in twice | No speech; events logged | documented |
| F4 | M03 | Key activity like a touch, 05:07:56 | M04: "I mean the power button on the computer itself" | documented |
| F5 | M04 | Press 1, 05:11:43 | M05: correction and manual steps | documented |
| F6 | M04; M05 already decided | Key activity 05:12:06 and press 2, 05:12:15 | Log and text only, after M05 | documented |
| F7 | M05 says to hold | Press 3, 05:18:44 | M06: "A short press does nothing now" | documented |
| F8 | M06 | Presses 4 to 6; key moves | No speech; text and disk flush | documented |
| F9 | M06 | Key out and in, 05:31:32 and 05:31:38 | M07: hold for ten seconds; files are saved | documented |
| F10 | M07 | Nine key removals and a touch | No speech; text says the key cannot help | documented |
| F11 | M07 | Presses 7 to 9 | M08: "keep holding it. Count to ten" | documented |
| F12 | M08 | Presses 10 to 26 | M09: "Hold the button. Do not let go. Count to ten." Based on presses up to 21 | documented |
| F13 | M09 | 36 quiet minutes, then press 27 at 06:12:48 | M10 issued; no evidence it played | documented |
| F14 | M05 to M09 | Press 28 at 06:12:52.054, then power loss | none | temporal only |

**M09 in detail:** last request 05:36:04.489, after press 21. Presses 22 to 25 followed, the last at 05:36:10.250. The command started at 05:36:10.433. Press 26 came at 05:36:10.529, and the speech process was first seen at 05:36:10.535. Press 26 played no part in the choice of M09, and presses 22 to 25 did not shape its words.

Three points on causation:

- Press 2 came three seconds before M05 began, so it cannot be a reaction to the correction.
- Reinsertion of the key at 05:31:42.260 came 0.11 s after the request that produced M07.
- M10 was requested before press 28 and started after it, so press 28 did not prompt it and it did not cause press 28. Earlier messages may have informed it; only the owner can say.

The full text of all ten messages is in `data/speech.json`.
