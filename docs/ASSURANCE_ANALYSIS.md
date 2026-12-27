# Assurance accuracy analysis

Data: `data/assurances.json`. "Known then" means what the agent had received before its last request for that message.

| | A1 | A2 | A3 |
|---|---|---|---|
| Statement | "It is not an attack." (M01) | "Your computer and your agents are still running." (M01) | "Your screen has crashed, but the computer is fine." (M02, M03) |
| Known then | Kernel fault text; an earlier note calling the same fault "Not security"; no alert | Its own commands worked; a list of some running jobs | M02: a routine check of network, load, heat and disk space. M03: a check of key and USB |
| Not checked | Logins, new processes and network, for this question | Each agent | Graphics hardware, disk health, open programs |
| Accurate? | Not established | As far as recorded | Partly |
| Too wide? | Yes | Partly | Yes |
| Independent check | None | Activity counts for one agent | None |
| Later evidence | Nothing contradicts it. The trigger is unknown | One agent was active until the power loss | The system ran for another hour |
| Better | "This looks like the same graphics fault as before. I see no sign of an attack." | "The computer is still running, and so are the agent jobs I can see." | "The rest of the computer still answers and the network works." |

| | A4 | A5 | A6 |
|---|---|---|---|
| Statement | "I have saved the files to the disk." (M05) | "Text you have not saved in open windows will be lost." (M05) | "Your files are saved to the disk." (M07) |
| Known then | Nothing yet. The flush was a step in the same command | General knowledge | A flush every 5 to 10 seconds since 05:12 |
| Not checked | The result, before speaking | Any open program | The result of each flush. The loop reported only its last step |
| Accurate? | Only in a narrow sense | Plausible, not tested | Only in a narrow sense |
| Too wide? | Yes | Yes, and it left out running agents | Yes |
| Independent check | None | None | None |
| Later evidence | The flush returned 0 before the voice began | Loss was not measured | Other programs were still writing files |
| Better | "I asked the system to write its pending data to disk. Work not saved inside programs is not covered." | "Anything not saved may be lost, and running agents will stop." | "Pending data is written to disk every few seconds. Unsaved work is not covered." |

## Three things that are easy to confuse

1. **Flush:** the system writes data that programs have already handed to it.
2. **Application save:** a program writes its current work to a file. The agent did not and could not do this for open windows.
3. **Recovery copy:** some programs keep one. None was examined.

A flush that returns 0 supports only the first.

## Pattern

The statements are short and calm, which suits an emergency. In five of the six, the words reach further than the check. None is shown to be false. One line in the agent's log was false: at 04:30:49 the agent logged "Owner told by push", four seconds after the tool had answered that the push was not sent (C20).

In M05 the claim about saving was fixed before the save was attempted. If the flush had failed, the voice would have said the same thing.
