# Haven Notes: roadmap

What comes next, and when. From 30 Nov 2026 to the keep-or-kill call on 10 Apr 2027. Shipyard step: Roadmap.

Written 30 Nov 2026. Dates are targets. When one slips, move the items that wait on it and write the new date here. Claude builds and drafts; the owner tests, submits, decides, posts and sends.

## At a glance

| Window | Theme |
|---|---|
| 30 Nov to 11 Dec 2026 | App Store page first; read the real numbers |
| 11 to 18 Dec 2026 | Ship 1.2 |
| 4 to 15 Jan 2027 | Directories, sync server decision, first ASO result |
| 26 to 31 Jan 2027 | Launch |
| February to March 2027 | Content, screenshot test, paywall experiment |
| 10 Apr 2027 | Keep-or-kill call |

## December 2026

| Date | Item | Who | Waits on |
|---|---|---|---|
| Mon 30 Nov | Approve or change the ASO proposal (name, subtitle, keywords). Confirm "second brain". | Owner | Nothing |
| Tue 1 Dec | New promotional text in App Store Connect (no version needed). | Owner | ASO approval |
| Tue 1 Dec, then every Tuesday | Weekly rank check for 15 terms, logged in `ops/aso.md`. | Claude | Nothing |
| Wed 2 Dec | Umami click event on App Store buttons; campaign tokens on App Store links. | Claude | Owner sends the provider ID from App Store Connect |
| Fri 4 Dec | Apple Ads popularity for 8 terms (no spend). | Owner | Nothing |
| By Fri 4 Dec | Verify havennotes.app in Ahrefs Webmaster Tools, or give the audit account read access to Search Console, so links can be counted. Set up Bing Webmaster Tools. | Owner | Nothing |
| In progress | IndexNow for the site. | Claude | Nothing |
| Fri 11 Dec | **The numbers:** downloads, paying subscribers, proceeds since launch (`ops/keep-or-kill.md`); November impressions, page views, conversion (`ops/aso.md`); Buttondown waitlist count. | Owner | Nothing |
| Fri 11 Dec | **1.2 ready for TestFlight**, built with Xcode 27: export all notes as a Markdown ZIP; Help, Feedback and Rate links; one-time rating prompt after real use; security fixes (`ops/security.md`); fixes for encrypted sync across several devices; paywall copy without "cloud sync". | Claude | ASO approval (for metadata) |
| Fri 11 Dec | 1.2 metadata: new name, subtitle and keywords; description with $1.99 and "sync through a server you run"; What's New text. | Claude | ASO approval |
| Fri 11 Dec | New screenshot set, if the screenshot research is done. If not, it becomes the PPO-1 treatment in February. | Claude | Onboarding and screenshot research |
| Mon 14 Dec | Test 1.2 on your own iPhone, iPad and Mac, including sync between two devices with encryption on. | Owner | 1.2 on TestFlight |
| Tue 15 Dec | Apple featuring nomination (App Enhancements, publish 26 Jan to 7 Feb 2027). Draft in `ops/launch-kit.md`. | Owner | 1.2 scope fixed |
| Wed 16 Dec | Submit 1.2 for review. | Owner | Owner's test passes |
| Fri 18 Dec | 1.2 live (target). If review is slow over the holidays, it goes live the week of 4 Jan and everything after shifts by up to 2 weeks. | Apple | Review |
| Day 1.2 is live | Add 1.2 to `/changelog/`; fix the site's `/pricing/` "Cloud sync" row; start E1 and E4 (`ops/improve.md`). | Claude | 1.2 live |

## January 2027

| Date | Item | Who | Waits on |
|---|---|---|---|
| Mon 4 Jan | First monthly review (December). | Owner reads App Store Connect, Claude writes it | Nothing |
| Week of 4 Jan | Directory listings: AlternativeTo, MacUpdate, Indie App Catalog, MacBase, MacNative; pull requests to Awesome Mac and awesome-markdown-editors. | Owner submits, Claude drafts | 1.2 live |
| Fri 8 Jan | Security review of the open-source sync server finished, with setup docs. | Claude | Sync fixes in 1.2 |
| Fri 15 Jan | **Sync server decision:** publish now or later. Publishing makes Pro usable by anyone who self-hosts. | Owner | Security review |
| After a yes | Make the repository public; add a setup page on the site that links to it. | Owner publishes, Claude writes the page | Owner's yes |
| Mon 18 Jan | E1 check: ranks 4 weeks after the new metadata (or 2 weeks if 1.2 slipped). Keep, or plan one keyword rotation for the next version. | Claude | 1.2 live |
| Mon 18 Jan | Launch go or no-go: 1.2 stable, store page fixed, sync works between two devices. If sync doesn't, launch without Pro in the posts. | Owner | 1.2 for about 2 weeks |
| Tue 26 Jan | Product Hunt launch; waitlist email that morning. | Owner | Go |
| Wed 27 Jan | Show HN. | Owner | Go |
| Thu 28 Jan | r/iosapps. | Owner | Sidebar read |
| Fri 29 Jan | r/macapps. | Owner | Sidebar read |
| Sun 31 Jan | r/apple (developer Sunday). r/selfhosted only if the server is public. | Owner | Sidebar read |

## February 2027

| Date | Item | Who | Waits on |
|---|---|---|---|
| Mon 1 Feb | Monthly review (January), including launch results by campaign token. | Owner and Claude | Nothing |
| Mon 1 Feb | PPO-1: current screenshots vs the new set. | Owner starts it in App Store Connect, Claude makes the set | New screenshot set |
| Mon 8 Feb | Content page `/no-ai-notes-app/` ("notes app without ai"), with a dated, sourced table of which notes apps have AI built in (`ops/links.md`). | Claude, owner approves | Nothing |
| Mon 22 Feb | Content page `/guides/notion-to-markdown/` ("export notion to markdown"), tested with a sample workspace. | Claude, owner approves | Nothing |
| By Fri 26 Feb | Build the paywall change for E3 (Pro only from Settings, Sync and Encryption). Ships as 1.2.1 or 1.3. | Claude builds, owner submits | Launch done |

## March 2027

| Date | Item | Who | Waits on |
|---|---|---|---|
| Mon 1 Mar | Monthly review (February). E3 starts when the paywall build is live. | Owner and Claude | Paywall build |
| Mon 8 Mar | Content page `/alternatives/obsidian/` ("obsidian alternative iphone"); `/compare/` becomes the hub. | Claude, owner approves | Nothing. The keyword map (`research/2026-11-30-keywords/`, 30 Nov 2026) has no volumes, so check difficulty first if SEO data is available by then |
| Mon 22 Mar | Content page `/alternatives/apple-notes/` ("apple notes alternative iphone"). Next in line: `/alternatives/notion/`, `/guides/self-hosted-notes-sync/` (after the server is public). | Claude, owner approves | Same |
| Mon 29 Mar | E3 ends; write the result. | Claude | E3 running |

## April 2027

| Date | Item | Who | Waits on |
|---|---|---|---|
| Mon 5 Apr | Monthly review (March). | Owner and Claude | Nothing |
| Wed 7 Apr | Keep-or-kill pack: every monthly number since December, experiment results, what was fixed (store page, Pro story), what was not. | Claude | Monthly reviews |
| **Sat 10 Apr** | **Keep-or-kill call**, 12 months after launch. 200+ paying subscribers: double down. 50 to 199: keep, fix the weakest step, review 10 Oct 2027. Under 50: sunset to maintenance. The store page and the Pro story must have been fixed first (`ops/keep-or-kill.md`). | Owner | Paying subscriber count on that day |

## After 10 Apr 2027 (only if kept)

- awesome-privacy entry for the sync server, once its repository is 4 months old (its contributing rules).
- Apple's yearly SDK minimum: since 28 Apr 2026 uploads need Xcode 26 or later (Apple, Upcoming Requirements, read 30 Nov 2026). Building 1.2 with Xcode 27 keeps Haven ahead of the next bump; check the page each spring.

## What each big item waits on

| Item | Blocked by |
|---|---|
| 1.2 metadata | Owner's yes on the ASO proposal |
| 1.2 release | Owner's TestFlight test, App Review |
| Launch | 1.2 live and stable; store page fixed; two-device sync working (or Pro left out) |
| Pro usable by anyone | Sync server published (owner decision after the security review) |
| Content pages from the keyword map | Nothing blocks them; the map has no search volumes, so priorities are judgement until it does |
| PPO-1 | The new screenshot set |
| Counting links | Owner verifies the site in Ahrefs Webmaster Tools or shares Search Console |
| Every decision on numbers | The owner reading App Store Connect (11 Dec, then monthly) |
