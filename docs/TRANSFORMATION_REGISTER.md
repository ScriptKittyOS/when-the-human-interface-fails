# From private evidence to public files

Private originals stay outside this repository. This table shows how each public item was made.

| Public item | Private source | What was done | What was left out |
|---|---|---|---|
| `data/events.json`, `data/events.csv` | E001, E003, E011, E012, E013, E014 | Times read by script; descriptions written by hand; three touch times typed from the monitor stream | Commands, paths, process numbers, project names |
| `data/speech.json` | E001, E011; delivery from E042 to E045, E048, E050 | Message texts exact; stage times read by script; delivery notes by hand | The rest of each command; full transcripts |
| `data/feedback_cycles.json` | E001 and the two files above; human responses from E037, E042, E043, E048, E050 | Order computed by script; links judged by hand; machine-log links and outside sources kept in separate fields | Exact words of the owner |
| `data/human_interactions.json` | E001, E003, E012, E037, E039 to E043, E048, E050 | Times and intervals by script; quotations short; product name of the key replaced; seven separate judgements by hand | Device numbers and models; exact testimony; exact limits of the touch counter |
| `data/assurances.json` | E001, E034 | Written by hand; statements exact | Commands |
| `data/instruction_provenance.json` | E002, E031, E032 | Short quotations; one private subject summarised; the other agent's name replaced | Project content |
| `data/claims.json`, `data/action_states.json` | All | Written by hand. Each evidence reference has a role | – |
| `data/cpu_temperature.csv` | E008 | Rows from the incident window, times changed to UTC | Other days |
| `data/system_activity.csv` | E009, E010, E023 | Five columns selected, times changed to UTC | Other columns and days |
| `evidence/E004-kernel-excerpt-redacted.txt` | E004 | Lines selected; host name, addresses and process numbers replaced | Other lines |
| `recordings/*.mp4` | E042 to E046 | Reduced to 720p; private screen text, another person's business card and readable cable labels blurred; hidden file data removed; sound copied unchanged; nothing cut | Text of terminals, desktop icons and browser bars; the card; part numbers on cables; dates and device details |
| `assets/still-*.jpg` | E042 to E044 | Single pictures cut from the released videos | As for the videos |
| `assets/banner.svg` | E043 | Quotation from M05; loudness of the sound from 0:24.5 to 0:49.5 in 240 equal steps, scaled for display | All else in the recording |
| `evidence/evidence-index.json` | Private manifest | Digests and sizes copied; release terms, common origin and links to claims added | Storage paths, sources and script names |
| Research environment (README, report section 5, METHODOLOGY) | E055 to E059 | Model, client version and mode copied; the rest paraphrased | Account and organization identifiers, access level, exact messages |
| `docs/WITNESS_SUPPLEMENT.md` | E027, E036 to E038, E041, E049 to E055, E057, E059 | Paraphrased | Exact text, personal details and the pasted chat |

The map of replaced terms is private. `original_sha256` belongs to the private file. `derivatives[].sha256` belongs to the public excerpt or copy.
