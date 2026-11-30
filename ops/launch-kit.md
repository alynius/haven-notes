# Haven Notes: launch kit

Announced where the users are: Product Hunt, Reddit and Show HN, directories, the waitlist, Apple featuring. Shipyard step: Launch.

Written 30 Nov 2026. These are drafts. **The owner posts, submits and sends every one of them.** Claude does not post, email or contact anyone.

## When to launch

After 1.2 is live, not before. 1.2 brings export of all notes as a Markdown ZIP, Help, Feedback and Rate links, a rating prompt, and security and sync fixes. Without export, "your notes are yours" is only half true, and the first question on HN will be "how do I get my notes out?"

Three conditions, all three:

1. 1.2 is live and has run for about 2 weeks with no serious bug reports.
2. The store page has the new name, subtitle, keywords and the corrected description (no "$2.99/month", no "cloud sync").
3. Sync between two devices with encryption on works in the owner's own test. If it doesn't, leave Pro out of every post below.

Best case, the sync server is public by then too (owner decision). Each draft has a line for both cases.

Proposed dates (see `ops/roadmap.md`):

| Date | What |
|---|---|
| Tue 15 Dec 2026 | Apple featuring nomination submitted |
| Week of 4 Jan 2027 | Directory listings |
| Tue 26 Jan 2027 | Product Hunt, and the waitlist email that morning |
| Wed 27 Jan 2027 | Show HN |
| Thu 28 Jan 2027 | r/iosapps |
| Fri 29 Jan 2027 | r/macapps |
| Sun 31 Jan 2027 | r/apple (Sunday is the developer day, see rules below) |

One post per place, spread over days, each written for that place. No cross-posting the same text.

Use App Store campaign links so App Store Connect shows which post brought downloads: the store URL plus `?pt=<provider ID>&ct=producthunt&mt=8` (and `ct=hn`, `ct=r-apple`, `ct=r-iosapps`, `ct=r-macapps`, `ct=waitlist`). The owner gets the provider ID from App Store Connect's campaign link generator.

Facts every post must keep straight:

- Free: every note feature. Pro: $1.99 a month or $19.99 a year, adds end-to-end encrypted sync through a server you run. Haven runs no server.
- No AI, no analytics, no account.
- iPhone, iPad and Mac only.
- Never mention voice dictation (removed in 1.1.1).
- Never call the sync easy or "cloud".

## Product Hunt

Free to post. The Launch Guide lists no fee (read 30 Nov 2026). Field limits from the guide: name 40 characters, tagline 60, description 500, maker comment 5,000, up to 3 launch tags, gallery images 1270x760, logo 240x240. The launch goes live at midnight Pacific time and runs the whole day. The guide says to ask for feedback, never for upvotes. Source: https://help.producthunt.com/en/articles/17834537-4-build-your-product-page

Other Product Hunt products are already called "Haven", so use the full name.

**Name:** Haven Notes

**Tagline (47 characters):** Private Markdown notes for iPhone, iPad and Mac

Alternative (50): Markdown notes with wiki links. No AI, no account.

**Link:** the App Store campaign link with `ct=producthunt`.

**Pricing:** Free options.

**Launch tags (pick 3 from Product Hunt's list on the day):** note-taking, privacy, Mac or iOS.

**Description (462 characters):**

> Haven is a Markdown notes app for iPhone, iPad and Mac. Your notes stay on your device. Markdown formats as you type, [[wiki links]] connect notes, and backlinks and a graph show how they link. Folders, tags, full-text search, a daily note, Face ID lock, widgets, Notion import and export to Markdown. No AI, no analytics, no account. Every note feature is free. Haven Pro ($1.99 a month or $19.99 a year) adds end-to-end encrypted sync through a server you run.

**Maker comment (pinned first comment):**

> Hi Product Hunt, I'm Younes. I build Haven on my own.
>
> I wanted a notes app that opens straight into my notes, keeps them on my phone, and links them the way a wiki does. Most apps I tried either wanted an account, sent everything to their cloud, or added an AI assistant to the editor. So I made one that does less.
>
> What it does:
> - Markdown that formats as you type. The text stays Markdown.
> - [[Wiki links]] with autocomplete, backlinks, and a graph of how your notes connect.
> - Folders with colors, tags, full-text search, a daily note from a template.
> - Face ID lock, home-screen widgets, a Quick Note panel on the Mac.
> - Import the Markdown pages of a Notion export. Export every note as a ZIP of Markdown files.
>
> What it doesn't do, on purpose: no AI, no analytics, no account, no sharing or teams, no Android, Windows or web.
>
> Every note feature is free. Haven Pro ($1.99 a month or $19.99 a year) adds end-to-end encrypted sync. It syncs through a server you run yourself, so no company holds your notes, and that also means it takes some setup.
> [If the server is public:] The sync server is open source: [repo URL]. Setup takes [N] minutes with Docker.
> [If not:] The server is not public yet. If you don't run a server, the free app is the whole app.
>
> I'd like to hear what would stop you from moving your notes here, and what you'd want from a Mac and iPhone notes app that doesn't use AI. I'll be here all day to answer.

**Gallery (5 images, 1270x760, light and dark mix):**

1. The editor on iPhone: a note mid-sentence with live Markdown and the `[[` autocomplete open. Caption: "Markdown that formats as you type."
2. The knowledge graph on iPad with a node selected. Caption: "See how your notes connect."
3. A note with its backlinks visible. Caption: "Every link works both ways."
4. The lock screen and a plain statement. Caption: "No AI. No analytics. No account."
5. The Mac app with the Quick Note panel open. Caption: "The same notes on your Mac."

Optional sixth: Settings › Library › Export, with a Finder window of `.md` files. Caption: "Your notes leave as Markdown, any time."

Use the new App Store screenshot set as the source once it exists, so the two match.

**On the day:** reply to every comment. Don't ask anyone for upvotes, in the post or in messages.

## Show HN

Rules from https://news.ycombinator.com/showhn.html (read 30 Nov 2026): it must be something you made that people can try, ideally with no sign-up. Title starts with "Show HN". Don't ask friends to upvote or comment. Haven fits: free, no account.

HN readers will ask about the code, the crypto and the server. If the server is not public by launch, consider waiting for it: the self-hosting story is the most interesting part for this crowd.

**Title (73 characters):** Show HN: Haven, private Markdown notes with wiki links for iPhone and Mac

**URL:** the App Store campaign link with `ct=hn` (or https://havennotes.app if the owner prefers the site).

**Text (post it as the first comment):**

> I built Haven, a notes app for iPhone, iPad and Mac. Notes live in a local SQLite database on the device, with full-text search. You write Markdown that formats as you type, link notes with [[wiki links]], and see backlinks and a graph. No account, no AI, no analytics SDK. The app uses only Apple frameworks, no third-party dependencies.
>
> Sync is a paid add-on ($1.99/month or $19.99/year) and works only with a server you run. Notes are encrypted on the device before they sync (AES-GCM, key derived with PBKDF2 from a passphrase, stored in the Keychain). Conflicts are last-write-wins, and deletes are soft deletes.
> [If public:] The server is open source: [repo URL].
> [If not:] The server isn't public yet; I'm finishing a security review first.
>
> Known limits: Apple platforms only. No sharing. Conflict handling is simple.
>
> You can import the Markdown pages of a Notion export, and export everything as a ZIP of Markdown files.
>
> I'd welcome criticism of the sync design and the encryption, and of what's missing for you to use it daily.

Before posting, the owner checks each technical line against the 1.2 code (Claude can do this check on request).

## Reddit

**Rule check, read 30 Nov 2026.** Reddit refused every automated read (HTTP 403 on reddit.com and old.reddit.com, and the browser tools block the site). The rules below come from secondhand summaries, each dated. **The owner reads each subreddit's sidebar and rules page before posting.** If a rule says no, skip that subreddit.

| Subreddit | What the sources say | Fit | Source |
|---|---|---|---|
| r/apple | Developers may promote their own app on Sundays (California time), as a self-post only. Activity in the subreddit is expected. No blog or video promotion. | Yes, on a Sunday | Search summary of threadfox.vip/rules/apple ("rules read 2026-09-26"); a developer's account on r/iOSProgramming of a removal for posting outside the Sunday slot. The page no longer loads (30 Nov 2026). |
| r/iosapps | Developer launch posts carry a "Dev - Self Promotion" flair. Mods have pushed back on repeated "comment for a free code" posts. | Yes, with the flair | Mirrored r/iosapps listings in web search results, 30 Nov 2026 |
| r/macapps | Self-promotion allowed. Say you are the developer. Low-effort pitches are not welcome. Third-party guides add: once per developer per 30 days, otherwise the monthly megathread; use the right flair and the post template. | Yes, with disclosure | Thread Otter, last checked October 2026: https://www.threadotter.com/subreddit-rules/macapps ; Subriff guide (2026): https://subriff.com/guides/best-subreddits-for-promoting-apps |
| r/productivity | No self-promotion or advertising, no links, no listicles. | **No** | Thread Otter, last checked July 2026: https://www.threadotter.com/subreddit-rules/productivity |
| r/ObsidianMD | Obsidian's code of conduct covers its Reddit and bars exclusive self-promotion. A rival app is off-topic. | **No** | https://obsidian.md/help/community-code-of-conduct (read 30 Nov 2026) |
| r/selfhosted | Written rules take no clear position on promotion. Not permission. | Only once the sync server is public, and only about the server | Thread Otter, checked October 2026: https://www.threadotter.com/subreddit-rules/selfhosted |
| r/NoteTaking | Rules not found. | Skip until the owner reads the sidebar | None |

Write from the owner's own account, one that has taken part in the subreddit before. Answer comments. Don't post the same text twice.

### r/apple (Sunday self-post)

**Title:** I made Haven, a Markdown notes app for iPhone, iPad and Mac with no AI and no account

> I'm the developer. Haven is a notes app for people who write notes they link together.
>
> - Markdown that formats as you type, and stays Markdown.
> - [[Wiki links]], backlinks and a graph of your notes.
> - Notes stay on the device. Face ID lock. Widgets. A Quick Note panel on the Mac.
> - Import from a Notion export, export everything as Markdown.
> - No AI, no analytics, no account.
>
> All note features are free. Pro ($1.99/month or $19.99/year) adds end-to-end encrypted sync through a server you run, so it's for people who self-host.
>
> It's Apple-only and has no sharing. If you need those, Bear, Obsidian or Apple Notes will suit you better; I keep an honest comparison at havennotes.app/compare.
>
> App Store: [campaign link, ct=r-apple]
>
> Happy to answer questions about how it's built.

### r/iosapps (flair: Dev - Self Promotion)

**Title:** [Dev] Haven Notes: private Markdown notes with wiki links and a graph. Free, no account

> Hi r/iosapps, I'm the developer of Haven.
>
> It's a Markdown notes app for iPhone and iPad (and Mac). You type Markdown and it formats as you go. Type [[ to link another note; every note shows its backlinks, and the graph shows how everything connects. Folders with colors, tags, search, a daily note, Face ID lock, home-screen widgets.
>
> Notes stay on your device. There's no account, no AI and no analytics.
>
> Free for every note feature. Pro adds end-to-end encrypted sync, but only to a server you run yourself, so skip Pro unless you self-host.
>
> New in 1.2: export all your notes as a ZIP of Markdown files.
>
> [campaign link, ct=r-iosapps]
>
> I'd like feedback on the editor and the first run.

### r/macapps (disclose, use the flair the sidebar asks for)

**Title:** Haven Notes: native Markdown notes for Mac, iPhone and iPad, with wiki links, a graph and no AI

> Hi r/macapps, I'm the developer.
>
> Haven is a native SwiftUI notes app. On the Mac it has a Quick Note panel on a global shortcut, menu commands, and a normal Settings window. Notes are Markdown that formats as you type, linked with [[wiki links]], with backlinks and a graph.
>
> Everything stays on your Mac. No account, no AI, no analytics.
>
> Price: free for all note features. Pro is $1.99/month or $19.99/year for end-to-end encrypted sync to a server you run. There is no Haven cloud.
>
> Compared with Obsidian: no plugins and no setup, Apple-only. Compared with Bear: a graph, encryption of every note before sync, but no iCloud sync.
>
> Mac App Store: [campaign link, ct=r-macapps]

(The Bear and Obsidian lines come from `/compare/`, checked 29 Nov 2026. Re-check before posting.)

## Directories and lists

Read 30 Nov 2026 unless stated. "Swap" means the free tier asks for a link back, which the board rule forbids.

| Place | URL | Free? | Fit | Status |
|---|---|---|---|---|
| AlternativeTo | https://alternativeto.net/ | Free account (needs the owner to create it) | Yes. List Haven as an alternative to Bear, Obsidian, Apple Notes, Notion, Standard Notes and Notesnook. Tick the "No AI" feature (https://alternativeto.net/feature/no-ai/) and "Encrypted notes" (https://alternativeto.net/feature/encrypted-notes/). | Not listed. Claude drafts the entry |
| Product Hunt | https://www.producthunt.com/ | Free to post (no fee in the Launch Guide) | Yes | 26 Jan 2027 |
| MacUpdate | https://www.macupdate.com/help/submit-app | Free listing; leave price blank for free apps. Reviewed by staff; version must match the app's | Yes, the Mac app | Not listed |
| Indie App Catalog | https://indieappcatalog.com/ | Submit form, no paid tiers seen (saascity.io, 14 Nov 2026) | Yes, indie Apple apps | Not listed |
| MacBase | https://macbase.app/ | Free listing; featured spots paid (saascity.io, 14 Nov 2026) | Yes, Mac app | Not listed |
| MacNative | https://macnative.io/ | Free listing; boosts paid (saascity.io, 14 Nov 2026) | Yes. Native-only, and Haven is SwiftUI | Not listed |
| Awesome Mac | https://github.com/jaywcjlove/awesome-mac | Free, pull request | Yes, note-taking section. Large PR backlog | Not listed |
| awesome-markdown-editors | https://github.com/mundimark/awesome-markdown-editors | Free, pull request. Closed-source apps go on its COMMERCIAL.md page | Yes, on COMMERCIAL.md | Not listed |
| awesome-privacy | https://github.com/Lissy93/awesome-privacy | Free, pull request editing `awesome-privacy.yml`. Source "should" be open; closed-source entries need a reason and usually go under Notable Mentions; first stable release older than 4 months | Weak for the app (closed source). The sync server fits once public and 4 months old | Not now |
| Privacy Guides (site) | https://www.privacyguides.org/en/notebooks/ | n/a | **No.** Minimum criteria: "Clients must be open source." | Skip |
| Privacy Guides forum | https://discuss.privacyguides.net/ | Free account | Weak. Expect "closed source" pushback. Only to answer a direct question | Skip for launch |
| Mac App Index | https://macappindex.com/ | Free tier needs a badge and a followed link from your site | Swap | Skip |
| NativeShelf | https://nativeshelf.com/ | Free tier needs a badge with a dofollow link | Swap | Skip |
| Setapp | https://setapp.com/ | Application and revenue share | **No.** Haven sells Pro through the App Store; Setapp suits mature paid Mac apps | Skip |
| "No AI" directories | noaialternative.com | Did not resolve on 30 Nov 2026 | Unknown | Re-check in March |
| Homebrew Cask | https://formulae.brew.sh/cask/ | Free | No. Haven ships through the App Store | Skip |

## The waitlist

The old landing page (`/Volumes/SSD/haven-notes/haven-landing/index.html`) posted sign-ups to Buttondown, list `haven`. Subscriber count is unknown. **The owner checks it in Buttondown by 11 Dec** and writes it in `ops/improve.md`.

These people signed up before the app existed and may never have heard it launched. Send one email on Product Hunt day.

**Subject:** Haven is out, and 1.2 just shipped

> Hi,
>
> You signed up to hear when Haven was ready. It's on the App Store for iPhone, iPad and Mac, and version 1.2 is out.
>
> Haven is a Markdown notes app that keeps your notes on your device. Wiki links, backlinks, a graph, a daily note, Face ID lock. No AI, no analytics, no account. Every note feature is free.
>
> New in 1.2: export all your notes as Markdown, any time.
>
> Get it: [campaign link, ct=waitlist]
>
> If you try it, reply and tell me what's missing. I read every reply.
>
> Younes
>
> (You're getting this because you joined the Haven waitlist. Unsubscribe below.)

## Apple featuring nomination

Where: App Store Connect › Apps › Haven Notes › Featuring › Nominations › Create Nomination. Fields from Apple's help page (read 30 Nov 2026): name, type, description, publish date, related apps, platforms, countries or regions, localizations, optional In-App Event, up to 5 supplemental URLs, helpful details. Submit at least 3 weeks before the publish date; Apple suggests up to 3 months ahead for wider consideration. Source: https://developer.apple.com/help/app-store-connect/manage-featuring-nominations/nominate-your-app-for-featuring/

Apple says it weighs user experience, UI design, innovation, uniqueness, accessibility, localization and the product page, including ratings (https://developer.apple.com/app-store/getting-featured/, read 30 Nov 2026). With 0 ratings and English only, odds are low. It costs 15 minutes, so do it.

**Name:** Haven 1.2: take every note with you

**Type:** App Enhancements

**Description:**

> Haven is a private Markdown notes app for iPhone, iPad and Mac, made by one developer. Notes stay on the device, with [[wiki links]], backlinks and a knowledge graph. There is no AI, no analytics and no account.
>
> Version 1.2 adds export of every note as a ZIP of Markdown files [owner: add "in their folders" only if the shipped export keeps them], so people can leave or back up at any time. It adds Help, Feedback and Rate links in Settings, and security and sync fixes for Haven Pro's end-to-end encrypted sync, which runs through a server the user controls.
>
> Purpose: Haven is for people who want a calm, private place to write and link their thinking, without an assistant in the editor. 1.2 completes that promise: your notes come in from Notion as Markdown and leave as Markdown.

**Publish date:** 26 Jan to 7 Feb 2027 (the launch window). Submit by 15 Dec 2026.

**Platforms:** iOS (iPhone and iPad). Add macOS if the Mac app ships 1.2 too.

**Supplemental URLs:** https://havennotes.app, https://havennotes.app/compare/, https://havennotes.app/changelog/, a TestFlight public link if one exists.

**Helpful details:** Solo independent developer. Native SwiftUI with no third-party code. App Privacy label: [owner confirms it says Data Not Collected]. Accessibility: [owner adds only what is true and tested, for example VoiceOver labels or Dynamic Type].

## After the launch

Write the results in `ops/improve.md` the following Monday (1 Feb 2027): downloads by campaign token, ratings gained, Pro subscriptions, site visits by referrer, and what people asked for.
