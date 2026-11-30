# Haven Notes: App Store optimization log

Baseline, the monthly log, the keyword-field history and planned Product Page Optimization tests. US storefront. Shipyard step: App Store optimization.

Started 30 Nov 2026 from `research/2026-11-30-aso.md` (measured 29 Nov 2026). The owner changes metadata in App Store Connect. Claude measures ranks and drafts text.

## Baseline (29 Nov 2026)

Version 1.1.1, 0 ratings. Rank is Haven's position in the iTunes Search API (`entity=software`, `limit=200`), a proxy for in-app search order. ">200" means not in the returned list. Script: `research/2026-11-30-aso/aso/tools/fetch_search.py`, run with `python3 -I`.

| Term | Haven rank | Top 10 median ratings |
|---|---|---|
| haven notes | 1 | 35 |
| wiki notes | 81 | 4,324 |
| notes alternative | 104 | 108 |
| graph notes | 132 | 426 |
| markdown notes | >200 | 299 |
| second brain | >200 | 3 |
| zettelkasten | >200 | 4 |
| knowledge graph | >200 | 1 |
| local notes | >200 | 1 |
| privacy notes | >200 | 16 |
| private notes | >200 | 703 |
| encrypted notes | >200 | 703 |
| secure notes | >200 | 714 |
| daily notes | >200 | 362 |
| backlinks | >200 | 104 |

These 15 are the tracked terms. Haven was outside the top 200 for 105 of the 110 terms measured.

## Metadata: current and proposed

| Field | Live (29 Nov 2026) | Proposed (ship in 1.2) | Length |
|---|---|---|---|
| Name | Haven Notes | Haven Notes: Markdown Wiki | 26 of 30 |
| Subtitle | Fast, Private Markdown Notes | Private Offline Second Brain | 28 of 30 |
| Keywords | `markdown,notes,wiki,private,offline,knowledge,graph,writing,journal,tags,encrypt,local,focus,secure` | `knowledge,graph,backlinks,zettelkasten,encrypted,tags,local,secure,daily,folders,linked,lock` | 92 of 100 bytes |
| Promotional text | (see App Store Connect) | `Your notes stay on your device. Markdown, [[wiki links]], a knowledge graph and a Face ID lock. No AI, no analytics, no account. Optional end-to-end encrypted sync.` | 164 of 170 |
| Description | Says "Monthly: $2.99/month" and "Haven Pro unlocks cloud sync" | Price $1.99 a month; "sync through a server you run". Add export (1.2). Keep "No AI" and "No analytics" | n/a |

Rules kept: no other company's marks in metadata (App Review Guideline 2.3.7), no word repeated between name, subtitle and keywords, no voice or dictation.

Owner to confirm: "Second Brain" fits how you describe Haven.

Optional second localization, Spanish (Mexico), which the US store is widely reported to also index (not tested here). Keyword field (97 bytes): `journal,diary,notebook,notepad,memo,writing,writer,ideas,thoughts,research,study,capture,organize`.

Which changes need a new version: name, subtitle, keywords, description and screenshots all do. Promotional text does not; it can change any time, but it is not indexed for search.

## Weekly rank log

Claude runs `fetch_search.py` for the 15 tracked terms every Tuesday from 1 Dec 2026 and adds one row. Only terms that moved need a note.

| Date | Version live | haven notes | wiki notes | markdown notes | second brain | zettelkasten | knowledge graph | local notes | graph notes | Other movers |
|---|---|---|---|---|---|---|---|---|---|---|
| 29 Nov 2026 | 1.1.1 | 1 | 81 | >200 | >200 | >200 | >200 | >200 | 132 | notes alternative 104 |

## Monthly log

App Store Connect columns come from the owner (App Analytics, previous calendar month). Ranks come from the weekly log.

| Date | Impressions | Product page views | Downloads (first-time) | Conversion | Top keywords and rank | Notes |
|---|---|---|---|---|---|---|
| 29 Nov 2026 (baseline, November) | owner, due 11 Dec | owner, due 11 Dec | owner, due 11 Dec | owner, due 11 Dec | haven notes 1, wiki notes 81, notes alternative 104, graph notes 132; all else >200 | 1.1.1, 0 ratings, old metadata |
| 4 Jan 2027 (December) | | | | | | 1.2 metadata live from about 18 Dec |
| 1 Feb 2027 (January) | | | | | | Launch week 26 to 31 Jan |
| 1 Mar 2027 (February) | | | | | | |
| 5 Apr 2027 (March) | | | | | | Feeds the 10 Apr keep-or-kill review |

## Keyword-field history

| Date | Version | Keyword field | Bytes | Why |
|---|---|---|---|---|
| Live on 29 Nov 2026 | 1.1.1 (earlier versions not checked) | `markdown,notes,wiki,private,offline,knowledge,graph,writing,journal,tags,encrypt,local,focus,secure` | 99 | Field at the time of the baseline |
| 1.2 (target 18 Dec 2026) | 1.2 | `knowledge,graph,backlinks,zettelkasten,encrypted,tags,local,secure,daily,folders,linked,lock` | 92 | Drop words moved to name and subtitle (markdown, notes, wiki, private, offline), drop hopeless head terms (writing, journal), drop focus (no evidence of searches), "encrypt" to "encrypted" (Apple's suggestion). Proposed in `research/2026-11-30-aso.md` |

Rule: change the field at most once per version, wait at least 2 weeks before judging, and write the old field here before replacing it.

## Other levers to log

- **Ratings.** 0 now. 1.2 adds a one-time prompt after real use and a "Rate Haven" link. Track the count monthly. It moves rank order more than any keyword.
- **Apple Ads popularity.** Owner reads the 5 to 100 score for second brain, zettelkasten, knowledge graph, local notes, markdown notes, wiki notes, encrypted notes, daily notes (no spend needed). Write the scores here:

| Term | Popularity | Date read |
|---|---|---|
| (owner, by Fri 4 Dec 2026) | | |

## Planned Product Page Optimization tests

Apple's Product Page Optimization tests up to three treatments of icon, screenshots or preview video against the current page, for up to 90 days, on a share of traffic you choose. Treatments go through review but don't need a new app version.

| ID | What changes | Why | When | Needs |
|---|---|---|---|---|
| PPO-1 | Screenshots: current set vs a new set that leads with the editor and links, then the graph, then "No AI. No analytics. No account." | Haven's live set is 5 images; Bear and NotePlan show 10, Notesnook 8 (Lookup API, 29 to 30 Nov 2026) | Planned Mon 1 Feb 2027 | New screenshot set (onboarding and screenshot research, in progress) |
| PPO-2 | First screenshot only: privacy line first vs feature first | Learn which promise converts: "private" or "linked notes" | After PPO-1 ends | Result of PPO-1 |

If impressions stay at a few hundred a month, a test may not reach confidence in 90 days. Then ship the better-looking set to everyone and compare months instead (see `ops/improve.md`, E2).

Custom product pages (separate URLs) can also give launch visitors a page that matches the post they came from, for example a privacy-first page for Hacker News. Optional, after 1.2.

## Gaps

- `research/2026-11-30-onboarding-screenshots.md` was not written yet on 30 Nov 2026. PPO-1 waits for its screenshot plan.
- The Google keyword map (`research/2026-11-30-keywords/`, 30 Nov 2026) feeds the site, not the App Store. It has no search volumes.
