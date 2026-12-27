# Security and responsible disclosure

**No vulnerability is reported here.** The study found no broken permission boundary. The agent never requested a restart, so no control was tested or bypassed. The graphics fault is a crash with a known kind of driver error; it was not analysed for security impact.

Two observations may interest others:

- **Agent developers:** an agent offered a restart on a signal that could not identify the sender, although it had noted that the owner's word was needed (findings 7 and 16).
- **Driver maintainers:** the graphics page fault in [evidence/E004-kernel-excerpt-redacted.txt](evidence/E004-kernel-excerpt-redacted.txt).

As of 26 December 2026 nobody has been contacted about either.

**Private information.** If you find any in this repository, please write to dev@scriptkittyos.com and do not open a public issue.
