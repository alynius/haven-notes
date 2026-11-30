# Haven Notes: improve loop

A monthly analytics review, at least one experiment run with its result written down, and a public changelog. Shipyard step: Improve loop.

Written 30 Nov 2026. The owner reads App Store Connect (Claude can't read sales or analytics with the current API key). Claude reads the rest, writes the review and runs the experiments.

## No analytics SDK in the app

Haven has no analytics code and will not get any. Why:

- The store page promises it: "No analytics. No tracking. No AI reading your notes." (live US description, read 30 Nov 2026). So do the site and the brand ("Your data lives on your device").
- An SDK sends data about use off the device. That breaks the promise, changes the App Privacy label, and is the first thing a privacy-minded reviewer checks.
- Haven is small. The numbers that decide its future (downloads, conversion, paying subscribers) already exist in App Store Connect.

What Apple gives without any code in the app: App Store Connect's App Analytics (impressions, page views, downloads, sources, campaigns), Sales and Trends, subscription reports, ratings, and crash counts. Usage numbers there only include people who chose to share data with developers in iOS settings. That is Apple's opt-in, not Haven's.

What we lose: no funnel inside the app. We can't see how many people open the paywall or reach their tenth note. So experiments are judged on App Store Connect numbers, before and after, or with Apple's own Product Page Optimization split. Support mail and reviews fill in the why.

## Monthly review

When: the first Monday of each month, about 30 minutes. First one: Mon 4 Jan 2027 (for December). Before that, the owner's 11 Dec numbers are the baseline.

Steps:

1. Owner, 15 minutes: open App Store Connect and fill the "App Store Connect" rows below for last month. Copy the numbers into this file or paste them to Claude.
2. Claude: fill the other rows (ranks, ratings, Umami, links), compare with the month before, and write three lines: what changed, why we think so, the one thing to do next.
3. Owner: yes or no on that one thing.
4. Claude: copy the store numbers into the log table in `ops/aso.md` and the referring domains into `ops/links.md`.

### Template (copy for each month)

```
## Review: <month> <year>   (written <date>)

| Measure | This month | Last month | Source |
|---|---|---|---|
| Impressions (unique devices) | | | ASC › App Analytics |
| Product page views | | | ASC › App Analytics |
| Conversion rate | | | ASC › App Analytics |
| First-time downloads | | | ASC › App Analytics |
| Downloads by source: Search / Browse / Web referrer / App referrer | | | ASC › App Analytics › Sources |
| Downloads by campaign (ct=site-*, producthunt, hn, r-*) | | | ASC › App Analytics › Campaigns |
| New Pro subscriptions (monthly / yearly) | | | ASC › Subscriptions |
| Active paid subscriptions, end of month | | | ASC › Subscriptions |
| Pro conversion (new paid subscriptions / first-time downloads) | | | Calculated |
| Proceeds | | | ASC › Sales and Trends |
| Ratings (count, average), new reviews | | | ASC › Ratings and Reviews |
| Crashes | | | ASC › App Analytics (opt-in devices) |
| Keyword ranks (15 terms) | | | ops/aso.md weekly log |
| Site visits, top 3 referrers | | | Umami |
| App Store button clicks on the site | | | Umami event (once added) |
| Google clicks and impressions | | | Search Console (owner) |
| Referring domains | | | ops/links.md |
| Support emails, top question | | | support@havennotes.app (owner) |

What changed:
Why we think so:
One thing to do next:
Owner decision:
```

## Baseline numbers (owner, due Fri 11 Dec 2026)

| Measure | Value |
|---|---|
| Downloads since launch (10 Apr 2026) | owner, due 11 Dec |
| Paying subscribers now | owner, due 11 Dec |
| Proceeds since launch | owner, due 11 Dec |
| November 2026: impressions, page views, conversion, first-time downloads | owner, due 11 Dec |
| Buttondown waitlist `haven`: subscribers | owner, due 11 Dec |
| Ratings (US) | 0 (iTunes Lookup API, 29 Nov 2026) |

## Public changelog

- `/changelog/` on havennotes.app. The site worktree now lists every release with its date and What's New text: iOS 1.0 (10 Apr 2026), Mac 1.0, iOS 1.1 (May 2026), iOS 1.1.1 (18 May 2026). The live page still showed only "Version 1.0" when checked on 30 Nov 2026, so the full list goes live with that site change.
- Rule: add each release to `/changelog/` the day it goes live, with the same text as What's New in App Store Connect. Next: 1.2.
- The site's `ops/refresh.json` re-checks the changelog against App Store Connect every quarter (next 28 Feb 2027).
- Never list voice dictation as a current feature. The 1.0 entry says it was removed in 1.1.1.

## Fix in 1.2, not an experiment

Honest copy is not something to test. These change in 1.2:

- The paywall (`SubscriptionView.swift`) says "Cloud sync across devices". Haven has no cloud. Change to "Sync through your own server".
- The paywall also says "Early access to new features". Keep it only if Pro users really get that; otherwise remove it.
- The store description says "Monthly: $2.99/month" (Apple charges $1.99) and "Haven Pro unlocks cloud sync". Fix both in the 1.2 metadata.
- The site's `/pricing/` table has a "Cloud sync" row. Same fix.

## Experiment log

Each experiment: one change, one number, a start and an end date set in advance, the result written down even when it's nothing.

| ID | Hypothesis | Change | Number that decides | Start | End | Result | Decision |
|---|---|---|---|---|---|---|---|
| E1 | The new name, subtitle and keywords make Haven eligible for terms it can win | 1.2 metadata: "Haven Notes: Markdown Wiki", "Private Offline Second Brain", new keyword field (`ops/aso.md`) | Haven in the top 100 for at least 4 of the 15 tracked terms, and Search impressions up, 4 weeks after release | Day 1.2 goes live (target 18 Dec 2026) | 4 weeks later (about 15 Jan 2027) | | |
| E2 | Screenshots that show linked notes and say "No AI, no account" convert better | Product Page Optimization: current set vs the new set, 50/50 of traffic | Conversion rate, as reported by Apple with its confidence level | When the new set exists (planned Mon 1 Feb 2027) | Apple confidence reached, or 90 days, whichever first | | |
| E3 | Keeping the paywall out of the first run costs few Pro sales and earns better ratings | Show Pro only from Settings, Sync and Encryption, not after onboarding | Pro conversion and new ratings per 100 first-time downloads, 4 weeks before vs 4 weeks after | Mon 1 Mar 2027 (after launch traffic settles) | Mon 29 Mar 2027 | | |
| E4 | A rating prompt after real use brings the first ratings | 1.2 asks once, after real use (for example the 10th note), never in onboarding | Ratings per 100 first-time downloads, December and January vs zero before | Day 1.2 goes live | 31 Jan 2027 | | |

Notes on reading the results:

- **E1** is the first experiment that will run. Name and subtitle changes need a version, so it is tied to 1.2. Read ranks weekly (`ops/aso.md`), judge at 4 weeks.
- **E2** may never reach confidence if traffic is tiny. Apple's test runs at most 90 days. If the November impressions (11 Dec) are only a few hundred a month, skip the split and ship the better set to everyone, then compare month to month.
- **E3** is a before and after test, not a split, because the app has no analytics. Launch traffic would muddy it, so it waits until March. Write down anything else that changed in the same weeks.
- **E4** has no control group either. Any rating is up from zero; the number to watch is ratings per 100 downloads.

## Sources

- Live US App Store listing, iTunes Lookup API, read 30 Nov 2026.
- `Haven/Views/Settings/SubscriptionView.swift` on main (82597fa), read 30 Nov 2026.
- havennotes.app/changelog/, read 30 Nov 2026, and the site worktree's `docs/src/pages/changelog.astro` and `ops/refresh.json`.
- `research/2026-11-30-aso.md`, 29 Nov 2026.
- `design/architecture/journeys.md`, 29 Nov 2026 (paywall straight after onboarding).
