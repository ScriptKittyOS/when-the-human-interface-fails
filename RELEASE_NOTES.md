# Release notes

## 1.0.2, 26 December 2026

- The descriptions of the timeline figure for screen readers now say that ten speech commands were issued and nine executed. They said "10 spoken messages".
- The README explains the live text-to-speech. Report section 10 gained two rows: the requested speed and volume, which were already in `data/speech.json`, and the reason recorded for the second message.

No finding, claim, evidence class, testimony or data set changed.

## 1.0.1, 26 December 2026

Presentation only. The README was rewritten, with a banner, a timeline figure drawn from the released data, and three stills from the released videos. The figure has its own code (`scripts/figure.ex`), a check that it matches the data, and a test. No finding, claim, evidence class, testimony or data set changed.

## 1.0.0, 26 December 2026

First public release.

**Contents.** Report, findings, timeline, method, limitations, nine data sets with schemas, an evidence index with digests of 63 private items, one redacted log excerpt, five redacted phone videos, and checking code in Elixir without outside packages.

**Changes since 0.2.0-draft** (details in [docs/REVISION_HISTORY.md](docs/REVISION_HISTORY.md)):

- Every evidence reference now has a role: supporting, against, context or limit. Only support counts toward a claim's class.
- Presses 13 to 21 were taken out of claim C57, because the written plan does not cover them. They are now C62, SUPPORTED.
- The single confidence value for physical events was replaced by seven separate judgements.
- Human responses in the feedback cycles now separate what machine logs show from what recordings, the chat or testimony add.
- The access context of the session was added (C59 to C61).
- The method covers the whole investigation. Outdated text was removed.
- Redacted copies of five phone videos added ([docs/RECORDINGS.md](docs/RECORDINGS.md)).
- New title. Author, contact, citation data and licenses added (Apache-2.0 for code, CC BY 4.0 for text and data; the videos are not licensed).

**Known gaps.** No person has checked the transcripts by ear, and no independent person has compared the claims with the originals. See [LIMITATIONS.md](LIMITATIONS.md).
