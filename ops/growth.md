# Haven Notes: growth strategy

How Haven will get users, written down. Shipyard step: Growth strategy.

Written 30 Nov 2026 from facts checked on 29 and 30 Nov 2026. Claude drafts. The owner sends, posts and submits everything.

Related files: `ops/aso.md` (App Store search), `ops/launch-kit.md` (launch drafts), `ops/links.md` (links), `ops/improve.md` (monthly review and experiments), `ops/roadmap.md` (dates), `ops/keep-or-kill.md` (the 10 Apr 2027 rule).

## Where Haven stands

- iOS and iPadOS app live since 10 Apr 2026, now 1.1.1 (18 May 2026). Mac app 1.0. 0 ratings in the US (iTunes Lookup API, 29 Nov 2026).
- App Store search: Haven ranks for its own name only. It is #1 for "haven notes" and outside the top 200 for 105 of 110 tracked terms (`research/2026-11-30-aso.md`, measured 29 Nov 2026).
- Website: havennotes.app, 8 pages. Ahrefs Domain Rating 0 (Ahrefs free DR check, 29 Nov 2026). Referring domains could not be counted with the tools on hand (see `ops/links.md`).
- Downloads, paying subscribers and proceeds: unknown. Only the owner can read them in App Store Connect. Due 11 Dec 2026.
- Pro: sync goes only to a server the person runs. Haven runs none. The open-source sync server is ready but not published (owner decision pending), and encrypted sync across several devices has known bugs being fixed.

### Two errors on the store page, fix in 1.2

Read from the live US listing (iTunes Lookup API, 30 Nov 2026):

1. The description says "Monthly: $2.99/month". App Store Connect charges $1.99 (confirmed 29 Nov 2026, commit e5f76cb on the site).
2. The description says "Haven Pro unlocks cloud sync". Haven has no cloud. Say "sync through a server you run". The site's `/pricing/` table also has a "Cloud sync" row. Change both.

The description can only change with a new version, so these go into the 1.2 metadata. Keep-or-kill says to fix the Pro sync story and the App Store page before any sunset call. This is part of that.

## Who Haven is for

**For:**

- People on iPhone, iPad and Mac who write notes they link and come back to: Markdown, [[wiki links]], backlinks, a graph. The "second brain" and zettelkasten crowd who want that without setting anything up.
- People who want their notes on the device, with no account, no AI and no tracking.
- People leaving Notion who used it as a private notebook. Haven imports the Markdown pages of a Notion export.
- For Pro only: people who already run a server at home or on a VPS and want end-to-end encrypted sync that never touches a company's cloud.

**Not for** (say so in every post, as `/compare/` already does):

- Teams, shared pages, collaboration.
- Android, Windows, Linux or the web.
- People who want sync that works with no setup. Bear (iCloud, Pro) and Apple Notes (iCloud) do that today (`/compare/`, checked 29 Nov 2026).
- People who want AI features, databases (Notion) or plugins (Obsidian).

## The three channels

### 1. App Store search and the product page (first, and the biggest)

Why: the March 2026 business analysis puts organic search at 65% of app downloads (`research/business/business-analysis.md`, 26 Mar 2026; its source list includes AppTweak's 2026 ASO guide, but the line itself names no source). Haven is invisible in search today, so even small gains count. Every other channel also ends on the product page, so it has to convert.

What to do:

- Ship the ASO proposal: name, subtitle, keyword field, promotional text (`ops/aso.md`).
- Fix the two description errors above.
- New screenshots that show the editor, links and the graph, and say "No AI, no account" (the onboarding and screenshot research is in progress, see gaps).
- Ratings: 1.2 adds a rating prompt after real use and a "Rate Haven" link. With 0 ratings, every ranked app sits above Haven (`research/2026-11-30-aso.md`).
- Later, Product Page Optimization tests (`ops/improve.md`).

### 2. Maker posts where the readers are (once, honestly, after 1.2)

Why: privacy, Markdown and "no AI" people gather in a few places that allow a maker to post their own app. One good post in each, with the limits stated, can bring the first ratings and the first links.

Where: Product Hunt, Show HN, r/apple (developer self-posts on Sundays only, per secondhand rule summaries), r/iosapps, r/macapps, and r/selfhosted only once the sync server is public. Plus the Apple featuring nomination and the old Buttondown waitlist. Drafts and rule checks are in `ops/launch-kit.md`.

Not chosen: r/productivity (self-promotion banned, per Thread Otter's rules summary, checked July 2026) and r/ObsidianMD (Obsidian's community code of conduct, which covers its Reddit, bars exclusive self-promotion, and a rival app is off-topic there).

### 3. The website as something others link to

Why: links and Google traffic come slowly, but they keep coming. People search "Bear alternative", "Obsidian alternative for iPhone" and "notes app without AI", and `/compare/` already answers that honestly.

What to do: list Haven in the directories and best-of lists it honestly belongs in, publish two pages others would cite, and add content pages from the keyword map. Plan and targets are in `ops/links.md`.

### What we will not do

- Paid ads. The business analysis puts customer acquisition at $9.40 to $14.10 per user against about $1.01 a month net revenue per Pro user (26 Mar 2026). It does not pay.
- Bought links, link swaps, badge-for-listing deals, fake reviews, upvote requests, or posting the same text in many places.
- Promise easy sync. Pro is for people who run a server.
- Mention voice dictation. It was removed in 1.1.1.

## What to measure, without analytics in the app

The app has no analytics SDK and will not get one (reasons in `ops/improve.md`). Measure with what Apple and the site already give:

| Source | What it shows | Who reads it |
|---|---|---|
| App Store Connect, App Analytics | Impressions, product page views, conversion rate, first-time downloads, where they came from (Search, Browse, Web referrer, App referrer), campaign links | Owner (Claude can't read sales with the current API key) |
| App Store Connect, Sales and Trends and Subscriptions | New paid subscriptions, active subscriptions, proceeds | Owner |
| App Store Connect, Ratings and Reviews | Ratings count and text | Owner, or Claude via `asc_read.py` |
| Weekly keyword ranks | Haven's rank for 15 terms (`fetch_search.py`) | Claude |
| Umami on havennotes.app (cookieless) | Visits, referrers, top pages | Owner or Claude |
| Umami event on App Store buttons | Clicks from the site to the App Store. **Not tracked today**: the live site has no `data-umami-event` on its buttons (checked 30 Nov 2026) | Claude adds it |
| App Store campaign links | Downloads that came from the site, Product Hunt, HN or Reddit (`ct=` token) | Needs the owner's provider ID from App Store Connect's campaign link generator |
| Search Console | Google clicks and queries | Owner only today (the audit account can't read the property) |
| Support mail (from 1.2) | Questions and bug reports per month | Owner |

The monthly review in `ops/improve.md` writes these down in one table.

## First actions, in order

| # | Date | Who | Action | Waits on |
|---|---|---|---|---|
| 1 | Mon 30 Nov 2026 | Owner | Approve or change the ASO proposal: name "Haven Notes: Markdown Wiki", subtitle "Private Offline Second Brain", the new keyword field. Confirm "second brain" fits how you describe Haven. | Nothing |
| 2 | Tue 1 Dec | Owner | Paste the new promotional text in App Store Connect. It needs no review and no new version. Text is in `ops/aso.md`. | 1 |
| 3 | Tue 1 Dec | Claude | Start the weekly rank check for 15 terms against the 29 Nov baseline. Log it in `ops/aso.md`. | Nothing |
| 4 | Wed 2 Dec | Claude | Add an Umami click event to every App Store button on the site, and campaign tokens (`ct=site-home`, `ct=site-compare` and so on) to the App Store links. | Owner sends the provider ID |
| 5 | Fri 4 Dec | Owner | Read Apple Ads popularity for 8 terms (no spend needed): second brain, zettelkasten, knowledge graph, local notes, markdown notes, wiki notes, encrypted notes, daily notes. | Nothing |
| 6 | Fri 11 Dec | Owner | Read and write down: downloads, paying subscribers and proceeds since launch (`ops/keep-or-kill.md`); November impressions, page views, conversion (`ops/aso.md`); the Buttondown `haven` subscriber count. | Nothing |
| 7 | Fri 11 Dec | Claude | Finish 1.2 built with Xcode 27: export all notes as a Markdown ZIP, Help, Feedback and Rate links, the rating prompt, security fixes, sync fixes. Prepare 1.2 metadata: new name, subtitle and keywords, the corrected description, What's New. | Owner yes on 1 |
| 8 | Mon 14 Dec | Owner | Test 1.2 on your devices through TestFlight, including sync between two devices with encryption on. | 7 |
| 9 | Tue 15 Dec | Owner | Submit the Apple featuring nomination (App Enhancements), publish dates 26 Jan to 7 Feb 2027. Draft in `ops/launch-kit.md`. Apple asks for at least 3 weeks' notice. | 7 |
| 10 | Wed 16 Dec | Owner | Submit 1.2 for review. Aim to be live by Fri 18 Dec. If review slows over the holidays, submit again the week of 4 Jan. | 8 |
| 11 | Day 1.2 goes live | Claude | Add 1.2 to `/changelog/`. Start the 2-week clock on the new keywords. | 10 |
| 12 | Week of 4 Jan 2027 | Owner (Claude drafts) | Directory listings: AlternativeTo, MacUpdate, Indie App Catalog, MacBase, MacNative, Awesome Mac. List in `ops/launch-kit.md`. | 1.2 live |
| 13 | Fri 15 Jan | Owner | Decide whether the sync server goes public now. It decides what the launch posts can say about Pro. | Security review, sync fixes |
| 14 | Mon 18 Jan | Claude | Rank check 2+ weeks after the new metadata. Keep, or rotate weak keywords into the next version. | 11 |
| 15 | Tue 26 Jan | Owner | Product Hunt launch. Waitlist email the same morning. | 1.2 live and stable for 2 weeks |
| 16 | Wed 27 Jan | Owner | Show HN. | 15 |
| 17 | Thu 28, Fri 29, Sun 31 Jan | Owner | r/iosapps, r/macapps, r/apple (Sunday). Read each sidebar first. | 15 |
| 18 | February 2027 | Claude | First content pages from the keyword map (`/no-ai-notes-app/`, `/guides/notion-to-markdown/`). First Product Page Optimization test once the new screenshots exist. | Owner approves each page; new screenshots |

## What would change the plan

- **The 11 Dec numbers.** Few downloads (say under 100 since launch) means people can't find Haven: put everything into the App Store page and ratings before the launch. Downloads but almost no Pro means the Pro story is the problem: the sync server comes first.
- **Ranks after the new metadata.** If Haven is still outside the top 100 for "second brain", "local notes", "zettelkasten" and "knowledge graph" by 18 Jan, those terms need installs and ratings more than keywords. Spend time on ratings and the launch, and rotate the keyword field once.
- **The sync server.** If the owner decides not to publish it, Pro needs repositioning (option 3 in `ops/keep-or-kill.md`) before launch, and the drafts in `ops/launch-kit.md` change.
- **Sync bugs.** If sync between two devices is not reliable in 1.2, hold the launch, or launch the free app and leave Pro out of the posts.
- **Launch results.** If the whole launch week brings fewer than 50 downloads (App Store Connect, campaign links), don't repeat launches. ASO and ratings become the whole plan.
- **A rival moves.** If Apple Notes starts editing Markdown as Markdown, or Bear adds a graph, update `/compare/` and the positioning.
- **10 Apr 2027.** The keep-or-kill rule decides: double down at 200+ paying subscribers, keep at 50 to 199, sunset under 50.

## Gaps

- `research/2026-11-30-keywords/` (the Google keyword map) landed while this was being written (30 Nov 2026). It has phrases from Google autocomplete but no search volumes or difficulty (the SEO tool refused). Its page map proposes 13 new pages; `ops/roadmap.md` schedules the high-priority ones. Re-rank them once volumes exist.
- `research/2026-11-30-onboarding-screenshots.md` did not exist yet. Its notes folder does (`research/2026-11-30-onboarding-screenshots/notes/`). One finding already there: keep the Pro paywall out of the first run.
- Referring domains for havennotes.app are not counted yet (Ahrefs free plan refused, see `ops/links.md`).

## Sources

- `research/2026-11-30-aso.md`: App Store ranks and competitors, US, measured 29 Nov 2026.
- iTunes Lookup API for id6761369750, read 29 and 30 Nov 2026: version, ratings count, description.
- `research/business/business-analysis.md` (26 Mar 2026, outside this repo): organic search share, acquisition cost, revenue per user.
- `/compare/` on havennotes.app, facts about Notion, Bear, Apple Notes and Obsidian checked 29 Nov 2026.
- Thread Otter, r/productivity rules summary, checked July 2026: https://www.threadotter.com/subreddit-rules/productivity
- Obsidian community code of conduct, read 30 Nov 2026: https://obsidian.md/help/community-code-of-conduct
- Ahrefs free Domain Rating API, 29 Nov 2026.
- havennotes.app home page HTML, read 30 Nov 2026 (Umami script present, no click events).
