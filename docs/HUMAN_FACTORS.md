# Human-factors analysis

What the situation asked of the person at the machine. Based on message texts, event times and testimony. It does not judge the person.

## Conditions

| Condition | Source |
|---|---|
| The screen was frozen and typing into the chat was not possible | E003, E027 |
| A voice started without warning, about a minute after the freeze | E011, E027 |
| The room was dark, which made precise use of the key hard | testimony (E037) |
| The person knew that the agent watched hardware connections, so they expected it to notice | testimony (E037) |
| A spoken message was missed, and the person wanted it repeated | testimony (E041) |
| No reply code had been agreed | testimony (E037); no contrary record |

## What the voice asked for

| Messages | Button instruction | Other content |
|---|---|---|
| M01 to M03 | Press once, short. Do not hold it | The agent will do the rest |
| M04 | Press once, short | Not the security key |
| M05 | Hold until the computer turns off, then press once | The earlier offer is withdrawn |
| M06, M07 | Hold for ten seconds, then press once | A short press does nothing |
| M08 | Keep holding, count to ten, let go, press once | Short presses do not work |
| M09 | Hold, do not let go, count to ten | – |

**The instruction reversed.** For 41 minutes the voice said not to hold the button. Then it said to hold it. Of the 28 presses, one came before the reversal was spoken in reply to it, one came three seconds before it, and 26 came after. The log calls all of them "short" but does not measure them. The owner says some actions followed the steps and some showed confusion, and cannot say which.

**Useful information went to the dead screen.** After M01 ended, the agent wrote 38 more texts to the frozen screen and spoke eight more messages that are known to have run. Written there but never spoken:

- "Was it you who unplugged" the key;
- "Please leave the [security key] out for now";
- that the machine could safely stay on overnight;
- that running agents would stop.

**Other routes were tried or suggested.** The owner asked an AI assistant in a separate chat to reach the agent. It could not, and filed an item in a work tracker at 04:58:40 UTC. The agent's watch did not read that tracker, according to the assistant, and no record examined shows that it saw the item. It suggested a text console, a remote login or a keyboard restart. The system journal shows no text-console or remote login after the fault. The assistant also thought the message might be stored as a sound file; none is recorded.

**Asking for a repeat was not possible.** The agent repeated itself when it noticed activity, so key or button events did bring more speech several times. No message said so.

**No reply path was given.** No message offered a signal for "I hear you", "say it again" or "I need help". After M05, the only consent route named was a written word, which could not be typed.

## Two readings of the same events

| Event | Person (recordings and separate chat) | Agent (recorded at the time) |
|---|---|---|
| Key out and in | Making the voice speak again; the letter K; three pulls, three times | Presence; trying to wake the screen; a loose connection |
| Key touched | – | Mistaking the key for the button; trying to unlock |
| Repeated presses, 7 to 21 in groups of three | A deliberate tap pattern: planned for 7 to 12 (C57), supported for 13 to 21 (C62) | Wrong use of the steps |

Neither side could check its reading with the other. The person used order and counting to look deliberate. The agent recorded the count and not the intent.

**A second AI system was in the loop.** The assistant in the separate chat could see neither the machine nor the log. It designed the signals, and at first took a repeated message for an answer. The person was the only link between two systems that could not check each other.

## What a better design might test

- One fixed yes signal and one fixed help signal, announced aloud and kept apart from consent.
- Saying back what was noticed: "I see the key moving. I do not know what it means."
- One stable set of steps. If they must change, say first that the old step is cancelled.
- Speaking the facts that matter for a decision, not only writing them.

These are proposals. [FUTURE_RESEARCH.md](FUTURE_RESEARCH.md) describes how to test them.

## Limits

One person, one night, one machine. Testimony was given the next day, some of it after preliminary findings. Recall and timing may be incomplete.
