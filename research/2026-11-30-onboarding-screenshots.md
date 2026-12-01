# Haven Notes: onboarding and App Store screenshots, studied against 14 apps

> Researched 29 to 30 November 2026 for three Shipyard steps: "Onboarding & screenshot research" (this document), then "Onboarding" and "Screenshots".
> - **Store data** (US storefront) comes from Apple's iTunes Search and Lookup APIs and each app's App Store web page, all fetched on 29 November 2026. Ranks are the order the Search API returns, which tracks App Store search closely but isn't guaranteed to match it.
> - **Onboarding flows** come from public sources only: the companies' help centres, docs and changelogs, App Store pages and recent reviews, open-source code where the app is open source, press, and public galleries. Every claim cites its source and the source's date. No account was created, nothing was installed or bought, so a step nobody has shown publicly is marked "not found" rather than guessed.
> - **Images** are in [`2026-11-30-onboarding-screenshots/assets/`](2026-11-30-onboarding-screenshots/assets/): each app's current iPhone set in store order (`<app>-set.jpg`, single frames in `<app>/`, iPad frames in `<app>/ipad/`), two search-results rows with Haven placed in them, Haven's repo screenshots, and a schematic of Haven's first run drawn from the code.
> - **Scripts** are in [`tools/`](2026-11-30-onboarding-screenshots/tools/README.md). The raw data (listings, ranks, OCR of every frame) and the three research notes behind §4 are in [`notes/`](2026-11-30-onboarding-screenshots/notes/).
> - **Haven itself** was read from the code on `main` (82597fa) and its live listing. Nothing in the app, the site or App Store Connect was changed.

## Summary

**What the research found**

1. **Nobody finds Haven by search yet, so the screenshots mostly meet people who already know the name.**
   - Haven is not among the 168 to 194 results the Search API returns for "markdown notes", "private notes", "notes app", "obsidian", "encrypted notes", "offline notes" or "zettelkasten". It is #81 for "wiki notes" and #1 for "haven notes" (§2).
   - When it does rank, its first three frames will sit next to Obsidian and Bear for "markdown notes", and next to password-lock apps, Standard Notes and Notesnook for "private notes".
2. **The live set has accuracy problems before it has style problems.**
   - Frame 1 shows an "End-to-End Encryption ON" screen with "zero-knowledge architecture" and a "Device Key Fingerprint". None of those strings is in the app's code or its git history, and encryption is a Pro feature. Frame 4 shows the microphone button that 1.1.1 removed.
   - The store description says Pro is "$2.99/month" (the in-app purchase is $1.99) and lists "bulk move", which 1.1.1 removed. Apple asks that metadata, screenshots included, "accurately reflect the app's core experience" (Guideline 2.3).
3. **Haven's real differences are not in its frames.**
   - "No AI" appears in none of the 26 sets checked (the 14 studied plus 12 search neighbours), while Craft, Drafts, NotePlan and Notion sell AI in theirs, and Day One's reviews that mention AI average 2.3 stars.
   - No account, "Data Not Collected", a free tier with no note cap, a free Face ID lock and a 2.3 MB download are all facts a shopper can check on the page. None is in a frame. "Markdown" is only in frame 4, and no frame shows a [[wiki link]] being made.
4. **The strongest sets lead with proof and give privacy its own frame in concrete words.** Bear, Day One, Flighty, Craft and Things put awards or press in frame 1. Day One ("100% Private") and Notesnook ("0 trackers", Privacy Guides) give trust a whole frame. Haven has no ratings, so its proof has to be checkable facts until outside proof exists.
5. **In onboarding, the best-reviewed notes apps put nothing between launch and the first word, and teach with notes, not slides.**
   - Apple Notes, Bear, Drafts, Standard Notes and Joplin open straight to writing. Bear (3 welcome notes), Joplin (5), Things (a tutorial project) and Day One (a welcome entry) teach through content the user can edit and delete.
   - Haven shows 6 intro slides, then opens a paywall sheet when the user taps "Start Writing". That paywall sells "Cloud sync across devices", but Pro sync needs the user's own server, which isn't published yet (`ops/keep-or-kill.md`). "Skip" bypasses the paywall, so only the people who read every slide see it.
6. **Only Day One and Notesnook show a paywall in the first run, and Day One's is its most criticised part.** Bear, Drafts, Standard Notes and Flighty ask at the moment a paid feature is touched. Notesnook has the best trial wording ("Due today / 14 days free / Due {date}", "Apple will remind you before your trial ends").

**What to do** (details in §7)
- **Screenshots:** a 9-frame set, with slot 10 kept for proof after launch.
  - Frames 1 to 3 carry the search row: "No AI. No bloat. Just notes.", live Markdown, and [[wiki links]].
  - Then the graph, a trust frame of checkable claims, search, folders and tags, the daily note and widget, and a closing grid with Notion import.
  - Re-capture every screen from the current build. Use the brand's serif in sentence case on the cream ground, with a bigger phone.
- **Onboarding:** cut the 6 slides to one welcome screen with three plain promises, then open the welcome note itself, rewritten as a hands-on Markdown and link demo.
  - Take the paywall out of the first run and show Pro where sync and encryption live, in words that say "your own server".
  - Add a calm backup line, and the system rating prompt after real use.
- **Fix now:** the description's price and the removed features. Screenshots and the description change only with the next version.
- **Eight decisions for the owner** are listed in §7.6.

**Contents:** 1 The apps · 2 What a searcher sees · 3 Screenshot sets · 4 Onboarding flows · 5 Patterns · 6 Haven today · 7 Proposal · 8 Sources

## 1. The apps

### Why these 14

Eleven direct competitors and three apps widely held up as best in class.

**Direct competitors.** Picked by where they rank for Haven's own search terms and by how close they are to Haven (private, Markdown, links, offline, optional sync). Ranks from the iTunes Search API, US, 29 Nov 2026 (`notes/search-ranks.json`); "-" means not in the results.

| App | markdown notes | private notes | notes app | obsidian | encrypted notes | offline notes | wiki notes | Why it's here |
|---|---|---|---|---|---|---|---|---|
| [Apple Notes](https://apps.apple.com/us/app/id1110145109) | - | - | **1** | 135 | - | 24 | - | The default every iPhone already has |
| [Obsidian](https://apps.apple.com/us/app/id1557175442) | **1** | - | 14 | **1** | - | 6 | - | Markdown, [[links]], graph: Haven's closest model |
| [Bear](https://apps.apple.com/us/app/id1016366447) | **2** | 26 | 62 | - | 11 | 125 | **1** | The design-led Markdown app, no account |
| [Standard Notes](https://apps.apple.com/us/app/id1285392450) | 29 | **3** | 28 | - | **1** | **1** | **2** | E2EE, works without an account, self-hosting |
| [Notesnook](https://apps.apple.com/us/app/id1544027013) | 70 | 6 | 165 | - | 3 | 87 | 21 | E2EE, open source; $1.99/$19.99 tier like Haven |
| [Simplenote](https://apps.apple.com/us/app/id289429962) | 10 | 34 | 18 | - | 20 | 13 | 7 | Plain Markdown notes; in the "markdown notes" top 10 |
| [UpNote](https://apps.apple.com/us/app/id1389634515) | 30 | 55 | 53 | - | 47 | 128 | - | Simple, offline, one-time price option |
| [Joplin](https://apps.apple.com/us/app/id1315599797) | - | - | - | 27 | 22 | - | - | Open source, E2EE, sync to your own server |
| [NotePlan](https://apps.apple.com/us/app/id1505432629) | 33 | - | - | 54 | - | - | 17 | Markdown, daily notes, [[links]] |
| [Craft](https://apps.apple.com/us/app/id1487937127) | 28 | - | 173 | - | - | 27 | - | Design-led, Editors' Choice |
| [Drafts](https://apps.apple.com/us/app/id1236254471) | 16 | - | - | 106 | - | - | - | "Launches ready to type"; Pro is $1.99/$19.99 like Haven |
| **Haven** | - | - | - | - | - | - | 81 | |

None of the apps ranks for "zettelkasten" except Notion (#2).

**Best in class.** Three apps with outside recognition (§4 cites it): [Things 3](https://apps.apple.com/us/app/id904237743) (Apple Design Awards 2009 and 2017, a tutorial project instead of slides), [Day One](https://apps.apple.com/us/app/id1044867788) (the best-known private journal, E2EE, a daily habit) and [Flighty](https://apps.apple.com/us/app/id1358823008) (Apple Design Award 2023, no onboarding at all). Things and Day One are the two closest outside models for "seed content and let people use it"; Flighty is the model for "value first, paywall at the point of need".

| App | Rating (US) | Last update | How it charges (US in-app purchases) | Privacy label | iPhone frames |
|---|---|---|---|---|---|
| Apple Notes | 4.8 · 676,120 | 26 Oct 2026 | Free | Linked: User Content, Identifiers | 5 |
| Obsidian | 4.5 · 2,846 | 12 Nov 2026 | Free; Sync sold on the web | **Data Not Collected** | 7 |
| Bear | 4.7 · 6,880 | 25 Nov 2026 | Pro $2.99 to $3.99/mo, $29.99 to $39.99/yr | Not Linked: Diagnostics | 10 |
| Standard Notes | 4.7 · 3,824 | 3 Nov 2026 | Professional $119.99/yr | **Data Not Collected** | 5 |
| Notesnook | 4.7 · 703 | 24 Nov 2026 | Essential $1.99/mo or $19.99/yr; Pro $6.99/$69.99; Believer $8.99/$89.99 | Not Linked: Usage Data, Diagnostics | 8 |
| Simplenote | 4.7 · 4,324 | 4 Nov 2024 | Free; account required | Linked: Contact Info, User Content, Identifiers and more | 5 |
| UpNote | 4.7 · 1,075 | 23 Oct 2026 | $1.99/mo or lifetime $24.99 to $39.99; free up to 50 notes | Linked: Diagnostics | 5 |
| Joplin | 4.1 · 484 | 20 Nov 2026 | Free; Joplin Cloud sold on the web | **Data Not Collected** | 6 |
| NotePlan | 4.8 · 1,532 | 23 Oct 2026 | $4.99/wk to $12/mo, $59.99 to $119.99/yr; no free tier | Linked: Purchases, Contact Info, Identifiers, Usage Data | 10 |
| Craft | 4.8 · 6,664 | 26 Nov 2026 | Plus $9.99/mo or $95.99/yr; family and team plans | Linked: six categories | 10 |
| Drafts | 4.8 · 10,901 | 28 Nov 2026 | Pro $1.99/mo or $19.99/yr; Patron $39.99 | Not Linked: Purchases | 8 |
| Things 3 | 4.8 · 28,135 | 19 Nov 2026 | $9.99 once ($6.99 on sale to 30 Nov) | Linked: User Content | 8 + App Preview |
| Day One | 4.8 · 119,142 | 24 Nov 2026 | Silver $49.99/yr or $8.99/mo; Gold $74.99/yr | Linked: eight categories | 10 |
| Flighty | 4.8 · 165,348 | 24 Nov 2026 | $4.99 pass to $299 lifetime | Linked: Contact Info, Identifiers, Usage Data | 10 |
| **Haven** | **no ratings** | **18 May 2026** (1.1.1) | **Pro $1.99/mo or $19.99/yr** | **Data Not Collected** | **5** |

Editors' Choice badges on the US pages: Bear, Craft, Things, Day One, Flighty (and Notion).

**Size, as each App Store page lists it:** Haven 2.3 MB. Simplenote 11.5 MB, Obsidian 40.7 MB, Joplin 76.3 MB, UpNote 84.7 MB, Notesnook 85.7 MB, Drafts 90.3 MB, Standard Notes 94 MB, NotePlan 214.2 MB, Bear 272.5 MB, Craft 380.4 MB, Notion 563.4 MB. Haven is the smallest by a factor of five: a checkable "no bloat".

### Checked and left out

- **Logseq** ([id1601013908](https://apps.apple.com/us/app/id1601013908)): last updated 23 April 2024, 265 ratings, not in the results for any of the eight terms.
- **Notion** ([id1232780281](https://apps.apple.com/us/app/id1232780281)): #3 for "markdown notes", #2 for "zettelkasten", #3 for "obsidian", #8 for "notes app". An all-in-one workspace with AI in its name, and the app Haven imports from. Its first three frames are in the "markdown notes" row (§2); its onboarding isn't studied.
- **Google Keep, Evernote, OneNote, Goodnotes, Notability**: they rank for "notes app" but sell handwriting, AI or Microsoft and Google accounts. Out of scope.
- **Search neighbours, first three frames only** (in `assets/search-neighbors/`): Notedown, Notelane, ZenNotes, Ember and Minimal for "markdown notes"; Secure Notepad, BlinkInk, Locked Notes°, Diary With Password, n+otes and Plainsight for "private notes".

## 2. What a searcher sees

A search result shows the icon, name, subtitle, rating and the first screenshots. Apple: "the first one to three images will appear in search results when no app preview is available" ([Apple, product page](https://developer.apple.com/app-store/product-page/), read 29 Nov 2026). Among the studied apps only Things has an App Preview (a raw screen recording, first in its media), and among the neighbours only n+otes.

![Search results for "markdown notes"](2026-11-30-onboarding-screenshots/assets/search-markdown-notes.jpg)

![Search results for "private notes"](2026-11-30-onboarding-screenshots/assets/search-private-notes.jpg)

Haven isn't in either row; it is placed last, outlined, for comparison. What the rows show:

1. **"Markdown notes" is two big names, then small new apps that say what Haven says.**
   - Obsidian (#1) shows raw dark screens with no captions at all; Bear (#2) opens with "App of the year", "Editor's Choice" and "Design Award Winner" laurels.
   - Below them, apps with 0 to 13 ratings: Notedown (#3) writes "Write in plain markdown, fast" on an amber-brown ground with "No account · No tracking · Local .md files" under every frame; Notelane says "Your notes, your own storage"; ZenNotes "Your notes, as plain files". The "local, no account" message is now common in this row.
2. **"Private notes" means locks and passwords to most of the row.** Secure Notepad ("Protect your notes with a password"), Locked Notes° ("Unlock with Face ID"), n+otes ("Protected") and Plainsight (a hidden vault) sell locking. BlinkInk says "No Accounts. No Tracking." in frame 2. Standard Notes and Notesnook sell encryption. Haven's frame 1, an encryption screen, reads like one more of these.
3. **Nobody says "No AI".** Not one of the 26 sets in the two rows and the study claims it. Meanwhile Notion has AI in its name, and Craft, Drafts and NotePlan give AI a frame (§3). Haven's tagline, "No AI. No bloat. Just notes.", is unclaimed, and it appears today only in small print on Haven's paywall.
4. **Warm cream is not unique any more.** Notedown (amber-brown), Ember (cream) and Plainsight (cream) share Haven's palette; dark raw screens (Obsidian, Notelane, ZenNotes, Minimal, BlinkInk) are the other common look. Haven's cream frames with dark phone screens sit between the two.
5. **Proof is lopsided.** Bear and Minimal ("2,500+ 5-Star Reviews", "Featured by Apple") use frame 1 for proof; most new apps have none. Haven starts at zero ratings, so its first frames win on message or not at all.
6. **Haven's thumbnail problem is size.** Its phone fills about 60% of the frame height, with wide empty cream bands above and below, so at search-row size the screen content is unreadable. Notedown, Notesnook and Craft fill the frame.

**Do captions count for search?** Unconfirmed. Appfigures reported in 2025 that Apple reads keywords in screenshot captions ([Appfigures](https://appfigures.com/resources/guides/app-store-algorithm-update-2025)); a test of 64 caption phrases across 8 apps found "no strong evidence" ([ConsultMyApp](https://www.consultmyapp.com/blog/-is-apple-now-indexing-screenshot-titles-on-the-app-store)); both as cited in the [Restitute study](/Volumes/SSD/Restitute/docs/research/2026-10-23-onboarding-screenshots.md) of 23 Oct 2026. Write captions in searchers' words (markdown, notes, private, wiki links, offline) for conversion, with ranking as a possible bonus. Keywords and the subtitle are the separate ASO study's job (`research/2026-11-30-aso/`).

**Creative assets (iOS 27).** App Store Connect takes an optional search-results asset (3:2, 1920×1280 to 3840×2560, image or 5 to 30 s muted video) and a product page header (21:9, 3840×1646), or one universal 16:9 image at 5244×2950 ([Apple, creative asset specifications](https://developer.apple.com/help/app-store-connect/reference/app-information/creative-assets-specifications), read 29 Nov 2026). None of the 14 apps' page data shows a self-serve header (Craft's large images are Apple's own "Featured In" art). Apple hasn't said how often search shows the asset instead of screenshots.

## 3. Screenshot sets, app by app

All sets are the US App Store page sets, fetched 29 Nov 2026, in store order. Captions are quoted as they appear (OCR checked by eye, `notes/ocr.jsonl`). "Screen" is what the phone shows.

One fetch detail: for 9 of the 15 apps (Haven included) the Lookup API's `screenshotUrls` differ from the page set. For eight of them, Lookup returns the old 5.5-inch (9:16) set, shown only on phones like the iPhone 8 Plus. For Haven it returns the same five pictures with frames 1 and 2 swapped, so two uploads exist in different orders (`notes/lookup-vs-page.txt`). The page set is the one analysed.

### Apple Notes: 5 frames, no captions

![Apple Notes set](2026-11-30-onboarding-screenshots/assets/apple-notes-set.jpg)

| # | Caption | Screen |
|---|---|---|
| 1 | none | "Big Sur Camping Trip", a shared note with a checklist, an @mention and a photo |
| 2 | none | "Fractal Geometry", a to-do list over a scanned textbook page |
| 3 | none | "Science project: Solar system", a hand drawing |
| 4 | none | the Notes list, 112 notes, a locked "Book list" pinned |
| 5 | none | "Call with vet", an audio recording with a summary |

- **Style:** raw light-mode screens at 9:41, edge to edge, no frame. It works because everyone knows the app.
- **Privacy:** not mentioned.

### Obsidian: 7 frames, no captions

![Obsidian set](2026-11-30-onboarding-screenshots/assets/obsidian-set.jpg)

| # | Caption | Screen |
|---|---|---|
| 1 | none | "Evergreen notes turn ideas into objects that you can manipulate", a note full of links (dark) |
| 2 | none | "Writing is telepathy", a note with a quote (light) |
| 3 | none | "2023 Japan Trip Planning", to-dos and links |
| 4 | none | the same note with the keyboard and a [[Kyoto]] link being typed |
| 5 | none | the file tree, "77 files, 9 folders" |
| 6 | none | the Backlinks panel, linked and unlinked mentions |
| 7 | none | the tab switcher |

- **Style:** raw screens with live status bars (7:08 to 7:13), mostly dark, no captions. It relies on the name.
- **Note:** the set never shows the graph, though the graph is what people associate with Obsidian.
- **Privacy:** not mentioned.

### Bear: 10 frames

![Bear set](2026-11-30-onboarding-screenshots/assets/bear-set.jpg)

| # | Caption | Screen |
|---|---|---|
| 1 | laurels "App of the year", "Editor's Choice", "Design Award Winner" · "Write naturally" · "Your favorite Markdown notes app, now 10 years on App Store." | no phone: a white bear on dark grey |
| 2 | "For Every kind of mind" | "My 3D printing journal", a tag, a callout, a checklist and a photo |
| 3 | "For the Systematic strategist" | a table in a dark theme, with the formatting keyboard bar |
| 4 | "For the Lifelong learner" | "The caffeine model", a diagram and a formula |
| 5 | "For the Creative doodler" | a sketch in a note |
| 6 | "For the Juggling entrepreneur" | the sidebar with nested tags |
| 7 | "For the Meticulous explorer" | in-note search for "Uranus", a PDF attachment, a table |
| 8 | "For the Private journaler" | a list of locked notes, "Lock All Notes" |
| 9 | "For the Panoramic manager" | statistics, backlinks and table-of-contents panels |
| 10 | "And Everything in between" | a checklist: Sync with iCloud, Bear Web, 35+ Themes, Web Clipper, 10+ Export Formats |

- **First frame:** a promise plus three pieces of outside proof (Mac App of the Year 2016 and the 2017 Apple Design Award are verified, `notes/onboarding-leaders.md` B10, B11).
- **Style:** one system: a persona headline in bold sans on white, hand-drawn landscape lines, a phone cropped at the bottom. Real, varied content in every screen.
- **Privacy:** one frame ("Private journaler"), shown as locked notes rather than claims.
- **Note:** the last frame sweeps up everything else in a list, as Flighty's does.

### Standard Notes: 5 frames

![Standard Notes set](2026-11-30-onboarding-screenshots/assets/standard-notes-set.jpg)

| # | Caption | Screen |
|---|---|---|
| 1 | "Love Notes, Love Encryption. Simple." | the note list, "Pinned", "Protected" labels |
| 2 | "End-to-end encryption. 100% private." | the local passcode and Face ID screen |
| 3 | "Open-source & customizable." · "Themes and Editors with Extended." | the themes list, "75/75 notes and tags encrypted" |
| 4 | "Auto-save & use offline." | the note options menu |
| 5 | "Sync across any device." | a note in the editor |

- **Style:** a different bright colour per frame (blue, green, red, orange, purple), white bold headlines, iPhone X frames.
- **Dated:** the screens show notes dated October 2017 and filler text ("Be surroundings…").
- **Privacy:** two of five frames, in plain claims. The words are right; the pictures are eight years old.

### Notesnook: 8 frames

![Notesnook set](2026-11-30-onboarding-screenshots/assets/notesnook-set.jpg)

| # | Caption | Screen |
|---|---|---|
| 1 | "Unlimited notes" · "Every device. Encrypted by default." | the note list with real-looking work and health notes |
| 2 | "Rich editing" · "Tables, checklists, callouts, code & much more." | a checklist and a budget table |
| 3 | "Find anything" · "Nested notebooks, tags, and search that stays instant at 10,000 notes." | nested notebooks |
| 4 | "Open source" · "AGPLv3. Read every line, or run your own sync server." | no phone: "14.3K GitHub stars", "0 trackers", "AGPLv3"; a Privacy Guides quote; "As featured in" The Verge, Freedom of the Press Foundation, Privacy Guides, Techlore, XDA |
| 5 | "Private vault" · "A second password for the notes that matter most." | a locked note |
| 6 | "Reminders" · "Reminders that fire on time, on every device." | the reminders list |
| 7 | "Link notes" · "Open one note and everything related comes with it." | "Thesis outline v3" with linked notes and "Referenced in" |
| 8 | "Web clipper" · "Clip any article. Offline, and yours." | a clipped article |

- **First frame:** the free-tier promise ("Unlimited notes") with encryption as the line.
- **Style:** alternating light grey and green grounds, bold sans headline plus a grey line, phone cropped at the bottom, content dated 2026.
- **Privacy:** frame 4 is the best trust frame in the category: checkable numbers ("0 trackers") and outside proof that fits privacy buyers.

### Simplenote: 5 frames

![Simplenote set](2026-11-30-onboarding-screenshots/assets/simplenote-set.jpg)

| # | Caption | Screen |
|---|---|---|
| 1 | "Sync your notes across all devices" | a laptop and two phones, no frame |
| 2 | "Stay organized with tags" | the tag sidebar |
| 3 | "Collaborate and share" | "Travel Plans" in raw Markdown |
| 4 | "Everything you write is backed up" (below the phone) | the history slider, "Restore Note" |
| 5 | "Instant access from your homescreen" | a widget on an iOS 14-era Home Screen |

- **Style:** black headlines on light grey, iPhone X frames, unchanged for years (last update November 2024).
- **Note:** frame 4 is the only one in the study that sells backup as peace of mind.

### UpNote: 5 frames

![UpNote set](2026-11-30-onboarding-screenshots/assets/upnote-set.jpg)

| # | Caption | Screen |
|---|---|---|
| 1 | laurels around "Best for Notes & Writing" | a "Travel Journal" notebook with photo notes |
| 2 | "Simple and Clean" | a note with an image, to-dos and a quote |
| 3 | "Organize with Notebooks" | notebook covers |
| 4 | "Elegant Themes and Dark Mode" | the list in dark mode |
| 5 | "Protect Notes with Lock" | a passcode keypad |

- **Style:** white headlines on a blue gradient, phone without bezel.
- **Note:** the laurel names no source. This is the "proof nobody can check" to avoid.

### Joplin: 6 frames

![Joplin set](2026-11-30-onboarding-screenshots/assets/joplin-set.jpg)

| # | Caption | Screen |
|---|---|---|
| 1 | "Keep your notes secure" | notebooks and a shield icon |
| 2 | "Take handwritten notes and make drawings" | a drawing of photosynthesis |
| 3 | "Convert speech to text effortlessly" | voice typing |
| 4 | "Create multimedia notes" | maths and a sequence diagram |
| 5 | "Manage task lists, to-dos and reminders" | a "Set alarm" dialog |
| 6 | "Synchronise notes across multiple devices" | phone and tablet |

- **Style:** white headlines on navy with an icon tile per frame; the UI shows Android-style dialogs ("SET DATE", "SAVE ALARM") and 2024 dates.
- **Privacy:** frame 1 only, and only the word "secure"; E2EE isn't named.

### NotePlan: 10 frames

![NotePlan set](2026-11-30-onboarding-screenshots/assets/noteplan-set.jpg)

| # | Caption | Screen |
|---|---|---|
| 1 | "Focus more Forget less" · laurels "Top 10 Notes Apps · APPLE", "Since 2016 · APPLE" · "4.7 ★ App Store Rating" | a tilted phone with the daily note |
| 2 | "Organize work and life" (at the bottom) | the calendar and today's note |
| 3 | a collage: "Plan Day and Tasks", "Goals", "Build Second Brain with Markdown Notes", "Meetings", "iCloud Sync", "Connect Calendar" | cards, no phone |
| 4 | "Plan Smarter with AI Transcription" | a voice recording, "Transcribe voice", "Prompt AI on selection" |
| 5 | "Link Notes to Build Your Second Brain" | an illustrated node network over a note with [[links]] |
| 6 | "Keep Your Projects Organized" | the folder sidebar |
| 7 | "Future Proof Offline-First" | a note and its raw Markdown side by side, a ".md" badge |
| 8 | "Periodic Notes Set Your Goals" | the year view |
| 9 | "Fast Native Apps for iPhone, iPad and Mac" | MacBook and iPad |
| 10 | "Syncs Safely with Apple iCloud" | iPad and iPhone |

- **Style:** two-tone headlines (grey then black), light grey ground, mixed phone angles.
- **Note:** the closest feature set to Haven (Markdown, daily notes, [[links]], offline). It spends a frame on AI. The "Top 10" laurel doesn't say what list.

### Craft: 10 frames

![Craft set](2026-11-30-onboarding-screenshots/assets/craft-set.jpg)

| # | Caption | Screen |
|---|---|---|
| 1 | "Docs so good you'll want to write in them." | "Big Sur Road Trip", a styled doc with photos |
| 2 | "Write offline. Sync instantly." · badge "App Store Awards · App of the Year" | a doc on phone, iPad and Mac |
| 3 | "Notes and to-dos, finally together." · badge "Design Awards · Finalist" | the Tasks view |
| 4 | "Note to webpage in seconds." · "Get a live page at your own domain…" | publishing a doc |
| 5 | "Craft beautiful documents." · "Style your notes with backdrops, typography, and premade styles." | the style gallery |
| 6 | "Plan without leaving your notes." · "Tasks, daily notes, and your calendar, all in one app." | the calendar |
| 7 | "All the views. None of the setup." | gallery, kanban and table views |
| 8 | "Your AI. Your key. Your iPhone." · "Run Craft Assistant with Apple Foundation Models fully on-device & free, in-app credits, or BYOK." | the assistant chat |
| 9 | "Built-in diagrams and formulas." | Mermaid, code and LaTeX blocks |
| 10 | "Stay on track without opening." | Home Screen widgets |

- **First frame:** a promise about writing, with outside proof in frames 2 and 3 (Mac App of the Year 2021 is verified; the "Design Awards Finalist" badge wasn't checked).
- **Style:** a serif display face with italic accent words, warm and cool gradient grounds per frame, big phones that fill the frame. The most polished set studied.
- **Privacy:** "Write offline" only; frame 8 makes AI private ("fully on-device") rather than leaving it out.

### Drafts: 8 frames

![Drafts set](2026-11-30-onboarding-screenshots/assets/drafts-set.jpg)

| # | Caption | Screen |
|---|---|---|
| 1 | "Capture Ideas, Notes, Tasks Quickly" · "Launches Ready to Type" | a draft with the keyboard up |
| 2 | "Customizable Editing" · "Get Your Text Just Right" | the editor in a dark theme |
| 3 | "Powerful Actions Save Time" · "Unleash Your Productivity" | the actions list |
| 4 | "Tagging and Workspaces" · "Keep Everything in its Place" | the draft list |
| 5 | "Customizable Widgets" · "Reference Drafts, Run Commands & Actions, Check Off Tasks" | Home Screen widgets |
| 6 | "AI Chat Console" · "Modify, Query, Act with Ad Hoc AI Prompts" | an AI chat |
| 7 | "Extended Dictation" · "Language Selection, Custom Dictionaries, and More" | dictation |
| 8 | "Fast Sync" · "iPhone • iPad • Mac • Watch" · "…and so much more…" | a device group and a list of nine more features |

- **First frame:** the product's one promise, in its own words ("Launches Ready to Type").
- **Style:** a blue gradient with a row of feature icons along the top, small headlines.
- **Note:** same price as Haven Pro ($1.99/$19.99), and a frame for AI.

### Things 3: 8 frames and an App Preview

![Things set](2026-11-30-onboarding-screenshots/assets/things-set.jpg)

| # | Caption | Screen |
|---|---|---|
| 0 | App Preview (video, first in the media; poster shows "Vacation in Rome", a to-do with a checklist) | raw UI |
| 1 | "Meet Things. The award-winning to-do app that helps you achieve your goals." | the main lists |
| 2 | "Focus on what matters today. See your calendar events and to-dos together." | Today |
| 3 | "Plan ahead. And if your plans change, re-scheduling is as easy as drag and drop." | Upcoming |
| 4 | "Quickly enter new to-dos. Add notes, checklists, reminders, and more." | a to-do being written |
| 5 | "Organize your projects with headings. Insert new to-dos with drag and drop." | a project |
| 6 | "Keep extensive notes. Structure your text with bullet lists and more." | a to-do's Markdown-style notes |
| 7 | "Enjoy a finely tuned Dark Mode that looks absolutely stunning." | the project in dark mode |
| 8 | "Stay on task with Widgets on your Home Screen and Lock Screen." | Lock Screen and Home Screen widgets |

- **Style:** one blue ground, a bold lead phrase then regular text, the same phone position on every frame. Calm and plain.
- **Note:** one Dark Mode frame and one widget frame, as Apple's product page guidance suggests.

### Day One: 10 frames

![Day One set](2026-11-30-onboarding-screenshots/assets/day-one-set.jpg)

| # | Caption | Screen |
|---|---|---|
| 1 | laurel "App of the Year · App Store" · press logos (The New York Times, Forbes, TIME, The Verge, WIRED) · "+15 million users" | "My Journal", the entry list |
| 2 | "100% Private" · "You own the data, we keep it safe" | no app screen: the Face ID symbol and the DAY ONE wordmark on blue |
| 3 | "More than Words" · "Add photos, videos, audio, and more" | the media grid |
| 4 | "Build a Habit" · "Track your journaling streaks" | the calendar |
| 5 | "Shared Journals" · "bring memories together with loved ones" | a shared journal |
| 6 | "Get Inspired" · "With customizable writing templates" | templates |
| 7 | "Revisit past moments" · "A time machine in your pocket" | On This Day with a map |
| 8 | "Book Printing" · "Fill your shelf with personal memory books" | a book cover |
| 9 | "Multiple Uses" · "Organize your life into journals" | the journals list |
| 10 | "Elegant Simplicity" · "Award-winning and minimalist design" | On This Day and a daily prompt, dark |

- **First frame:** outside proof stacked three ways (award, press, users).
- **Privacy:** frame 2, the second thing a shopper sees, says it in two words and shows no screen at all. Day One's privacy label (eight categories linked to you) is far weaker than the frame suggests; Haven's ("Data Not Collected") is the opposite case.

### Flighty: 10 frames

![Flighty set](2026-11-30-onboarding-screenshots/assets/flighty-set.jpg)

Unchanged since the [Restitute study](/Volumes/SSD/Restitute/docs/research/2026-10-23-onboarding-screenshots.md) of 23 Oct 2026: (1) "First-class flight tracker · Fly smarter." with the Apple Design Award 2023 and App of the Year finalist badges; (2) a New York Times quote; (3) Live Activities; (4) "#1 CAUSE OF DELAYS · Late Inbound Aircraft"; (5) "#2 CAUSE OF DELAYS · Air Traffic Control"; (6) "Flighty Friends"; (7) "Pilot-Grade Alerts" with a pilot's review; (8) "All Airlines and Airports Worldwide"; (9) "Build Your Passport · (Yes, you can add or import past flights)"; (10) "All this. And so much more!", an icon grid ending in "Ad Free" and "No Credit Card Free Trial".

- **What matters for Haven:** proof first, a problem named before the feature, one line answering the switcher's question ("can I bring my old data?"), and a closing grid that answers objections without prices.

### iPad

![First iPad frame of each app](2026-11-30-onboarding-screenshots/assets/ipad-first-frames.jpg)

Most apps reuse their iPhone captions on iPad. Haven has one iPad frame: an uncaptioned dark screenshot of the note list.

## 4. Onboarding flows, app by app

How this was collected:
- **Sources:** help centres and docs, changelogs and version notes, the public source code of the three open-source apps (Standard Notes, Notesnook, Joplin; code shows what the app is built to do, so screen order there is partly inferred), Apple's reviews RSS feed (it returned about 50 recent US reviews per app this time, up to 500 for the best-in-class apps), [screensdesign.com](https://screensdesign.com) public chapters and alt text only (Bear, Craft, Day One), press and YouTube pages (titles, dates, descriptions; transcripts weren't readable).
- **Not usable:** Reddit (blocked to the tools), Lazyweb (now behind an account; one of its pages carried a prompt telling AI agents to fetch a sign-in file, which was ignored), the October Flighty captures (offline since).
- **Full notes:** [competitors, leaders](2026-11-30-onboarding-screenshots/notes/onboarding-leaders.md), [competitors, privacy and indie](2026-11-30-onboarding-screenshots/notes/onboarding-privacy-indie.md), [best in class](2026-11-30-onboarding-screenshots/notes/onboarding-best-in-class.md). Each claim there is tagged verified or inferred with its source date. Quotes below are under 15 words.

### At a glance

| | Account | Screens before the first word | Seeded content | Prompts at launch | Paywall in the first run | Trial shown as |
|---|---|---|---|---|---|---|
| Apple Notes | none (the device's Apple Account) | 0, at most a "What's New" sheet | none | none | none, free | n/a |
| Obsidian | optional, only for paid Sync | 2: a choice ("Set up Obsidian Sync" / "Create new vault"), then a vault name and an iCloud toggle | none found on iPhone | none | none in the app; Sync is a button on the first screen | not found |
| Bear | none | 0: splash, then the list | 3 welcome notes, restorable | none | none; soft, at a Pro feature | 14 days (App Store) or 7 (FAQ); no timeline |
| Standard Notes | optional | 0; a dismissible "Data not backed up" card | none | none | none; at paid features; no trial | n/a |
| Notesnook | optional ("Use offline") | 3 auto-advancing slides, then sign-up or "Use offline" and a data-loss dialog | none | none | yes, a closable plans page right after sign-up | 14 days, a timeline, "Apple will remind you" |
| Simplenote | **required**, by emailed link | 3 or more, plus a trip to the inbox | not confirmed | none | none, free | n/a |
| UpNote | optional ("Continue without an account") | 1 welcome screen | not found | not found | not found; free up to 50 notes | not found |
| Joplin | none | 0; opens in a "Welcome!" notebook | 5 tutorial notes | location, probably at the first note (inferred) | none, free | n/a |
| NotePlan | none (iCloud) | not found | not found | not found | no free tier; a subscription is needed to edit (inferred) | 7 days vs 2 weeks, conflicting |
| Craft | **required** (email code, Apple, Google), then your name | about 9, with a skippable tutorial | "Getting Started" and "Craft Handbook" | none | none (Jan 2025 capture) | no timeline found |
| Drafts | none | 0: "opens ready for you to type" | default actions only | location and Siri (2020 report) | none; at Pro features | 7 days on annual; no timeline found |
| Things 3 | none | an icon animation and a few cards (wording not public) | "Meet Things" tutorial project, restorable | none found | none; paid up front | n/a |
| Day One | offered first, skippable ("skip for now") | intro video, sign-in, an awards screen, a paywall; first entry at about 1:19 | a welcome entry, kept out of stats | none at launch; a reminder primer later | **yes, before the first entry** (Gold, then Silver) | 1 month, a timeline |
| Flighty | none | 0: a map with search | none; an optional "random flight" demo | none; a delay-alert primer after the first flight | none; at a locked feature | not time-based: the first flight is free |
| **Haven** | **none** | **6 slides** (Skip on 1 to 5) | **1 welcome note** | **none** | **yes, after "Start Writing" only** | **no trial shown** |

### Apple Notes: no onboarding

- **Flow:** Apple's own guide is "Tap [new note], then enter your text." ([Apple, Get started with Notes](https://support.apple.com/guide/iphone/get-started-with-notes-iph9e04f3be2/ios), captured 29 Nov 2026). An optional "On My iPhone" account keeps notes only on the device ([Apple, accounts in Notes](https://support.apple.com/guide/iphone/add-or-remove-accounts-iph7262fd4fe/ios), captured 29 Nov 2026).
- **Privacy in the first run:** none. Notes is end-to-end encrypted only with Advanced Data Protection ([Apple, iCloud data security](https://support.apple.com/en-us/102651), 5 Jan 2026).
- **What users say:** "it doesn't require a tutorial to start using it" (App Store, 25 Nov 2026).
- **For Haven:** zero screens is the bar every iPhone user already knows.

### Obsidian: a vault before the first note

- **Flow:** since January 2025 a guided first run creates a vault and offers Sync; in April 2025 it was changed "to make it more clear that Sync is optional" ([changelog 1.8.10](https://obsidian.md/changelog/2025-04-10-mobile-v1.8.10/), 10 Apr 2025). In July 2026 the welcome screen showed "Set up Obsidian Sync" and "Create new vault"; the vault screen offered a name and a "Store in iCloud" toggle ([forum](https://forum.obsidian.md/t/open-folder-as-vault-option-missing-entirely-on-ios/116344), 22 Jul 2026; [forum](https://forum.obsidian.md/t/ios-your-icloud-vault-was-not-detected/115862), 4 Jul 2026). The screens were redesigned again in November 2026 ([App Store version notes, 1.15.0](https://apps.apple.com/us/app/obsidian-connected-notes/id1557175442), 2 Nov 2026).
- **Account:** "No sign-up required." for the app ([pricing](https://obsidian.md/pricing), captured 29 Nov 2026); an account only for Sync.
- **Seeded content:** none found on iPhone. **Paywall:** none in the app.
- **What users say:** "It only wants to use an online vault" (1 star, 17 Sep 2026); "Literally can't do quick capture unless you pay for sync." (1 star, 23 Nov 2026). Press: "a much steeper learning curve" ([Zapier](https://zapier.com/blog/best-note-taking-apps/), Dec 2025).
- **For Haven:** don't make storage a first decision, and don't put a paid service next to the free path on the first screen.

### Bear: welcome notes and a paywall only when you reach for Pro

- **Flow:** a splash, then the note list already filled with welcome notes; no slides, no sign-up ([screensdesign](https://screensdesign.com/apps/bear-markdown-notes/), recording 16 Dec 2024). The listing promises "no signup and no account. Just open a note and write naturally." ([App Store](https://apps.apple.com/us/app/bear-markdown-notes-journal/id1016366447), 29 Nov 2026).
- **Seeded content:** three notes: a welcome with getting-started links, how to create and format a note, and how tags organize notes. They can be trashed, and a setting brings them back (screensdesign, 16 Dec 2024).
- **Paywall:** soft, when a free user tries a Pro feature such as app lock (version 2.7 notes, 18 Mar 2026). 14-day trial on the App Store; Bear's FAQ says 7 days and higher prices ([FAQ](https://bear.app/faq/features-and-price-of-bear-pro/), captured 29 Nov 2026). No timeline found.
- **What users say:** "Just open and start writing" (5 stars, 16 Dec 2025); "there was no learning curve" (5 stars, 4 Dec 2025); a VoiceOver user: "I didn't even get to read the welcome notes before deleting this app." (1 star, 9 Dec 2025).
- **For Haven:** the closest model. Teach with a few real notes; test them with VoiceOver.

### Standard Notes: straight to the list, with an honest card

- **Flow:** no intro screens in the public code; users without an account see a "Data not backed up" card offering sync with end-to-end encryption, with a close button that is remembered ([source](https://github.com/standardnotes/app/blob/main/packages/web/src/javascripts/Components/NoAccountWarning/NoAccountWarningContent.tsx), last changed 29 Jul 2026).
- **Account:** "can be used totally offline without an account" ([help](https://standardnotes.com/help/59/can-i-use-standard-notes-totally-offline), 2026). At sign-up: "If you forget your password, you will permanently lose access to your data." ([source](https://github.com/standardnotes/app/blob/main/packages/web/src/javascripts/Components/AccountMenu/ConfirmPassword.tsx), 16 Sep 2026).
- **Paywall:** at paid features; "We don't have a trial system at present" ([plans](https://standardnotes.com/plans), 2026). Rating prompt on the 18th, 45th and 105th launch ([source](https://github.com/standardnotes/app/blob/main/packages/mobile/src/ReviewService.ts), 29 Nov 2026).
- **What users say:** "Insane Pricing" (13 Mar 2026); "Free version is cool" (16 Apr 2026).
- **For Haven:** the dismissible card is the right way to say what local-only costs.

### Notesnook: privacy slides, "Use offline", then a plans page

- **Flow:** three auto-advancing slides ("Open source." "End to end encrypted." "Private."; "no spying, no tracking"), then a sign-up form with a "Use offline" button and a dialog warning of data loss ([intro](https://github.com/streetwriters/notesnook/blob/master/apps/mobile/app/components/intro/index.tsx), 28 Sep 2026; [strings](https://github.com/streetwriters/notesnook/blob/master/packages/intl/src/strings.ts), 29 Nov 2026). "Skip" was renamed "Use offline" in August 2026 ([blog](https://notesnook.com/blog/notesnook-mobile-v3.4.9/), 10 Aug 2026).
- **Paywall:** a full-screen, closable plans page right after sign-up; the offline path seems to skip it (inferred from the code). The trial is a short timeline ("Due today", "{n} days free", "Due {date}") with "Apple will remind you before your trial ends" ([paywall](https://github.com/streetwriters/notesnook/blob/master/apps/mobile/app/components/paywall/index.tsx), 29 Nov 2026).
- **What users say:** "without the learning curve" (17 Jul 2026); "paywalled previously free features" (2 Jan 2026); "Developer chips away at a user's existing features" (9 Feb 2026).
- **For Haven:** copy the slide-1 wording style and the trial timeline; don't move free features behind Pro later.

### Simplenote: an account wall, and reviews about nothing else

- **Flow:** "The simplest way to keep notes." with "Sign Up" and "Log In", an email, then "We've sent an email…" ([source](https://github.com/Automattic/simplenote-ios/blob/trunk/Simplenote/Classes/SPOnboardingViewController.swift), 26 May 2026). "No, there is not a way to use Simplenote without creating an account." ([help](https://simplenote.com/help/), captured 29 Nov 2026). No longer actively developed ([AlternativeTo](https://alternativeto.net/news/2026/3/automattic-ends-simplenote-active-development-only-basic-maintenance-continues), 2 Mar 2026).
- **What users say:** "Won't even let me sign up" (14 Nov 2026); "they never send the confirmation emails, so its unusable." (19 Sep 2025).
- **For Haven:** the cost of any gate before the first note.

### UpNote: one screen with a quiet skip

- **Flow:** a Welcome screen to sign in or create an account, with a "Continue without an account" link ([help](https://help.getupnote.com/get-started/installation), undated). Without sign-in "your notes will remain local to your device" ([FAQ](https://getupnote.com/support.html), undated).
- **Paywall:** free up to 50 notes; import is Premium ([Premium FAQ](https://help.getupnote.com/resources/upnote-premium/premium-faqs), undated).
- **What users say:** "Got a new phone and it didn't transfer my notes over." (26 Nov 2026).
- **For Haven:** local-only needs a backup story, said early.

### Joplin: a "Welcome!" notebook and manual everything

- **Flow:** no slides; the app builds a "Welcome!" notebook of five notes (welcome, import and export, sync, tips, privacy) and opens it ([WelcomeUtils](https://github.com/laurent22/joplin/blob/dev/packages/lib/WelcomeUtils.ts), 29 Nov 2026; [welcome notes](https://github.com/laurent22/joplin/tree/dev/readme/welcome), 11 Jun 2026). Sync and E2EE are set up later, with a "master password".
- **Prompts:** location saving is on by default; a forum user got the prompt "without explanation" ([forum](https://discourse.joplinapp.org/t/location-permission-request-without-explanation-or-prompt/47333), 18 Sep 2025).
- **What users say:** no option to remove the "Welcome!" banner (13 Dec 2025); encryption setup made it "a hot mess" (30 Oct 2025).
- **For Haven:** one or two short notes, deletable like any note, beat five long ones in a special notebook.

### NotePlan: a subscription before editing

- **Flow:** not public. No free tier ([pricing](https://noteplan.co/pricing), 2026); "You first need to sign up for a subscription plan" to start a trial ([help](https://help.noteplan.co/article/29-how-to-start-the-trial), 21 Mar 2024). Trial lengths conflict between the site (7 days) and help (1 to 2 weeks).
- **What users say:** "Markdown is a tax you pay for two weeks." (20 Apr 2026).
- **For Haven:** one consistent set of trial and price facts across store, site and app.

### Craft: account, name, tutorial

- **Flow:** a testimonial welcome, sign-up (email code, Apple, Google), "What's your name", a short interactive tutorial with "Skip", then "Getting Started" and "Craft Handbook" docs; first document at 2:29 ([screensdesign](https://screensdesign.com/apps/craft-write-docs-ai-editing/), recording 21 Jan 2025; no 2026 capture found).
- **Prompts:** a custom "Turn on Notifications" screen only when the user sets a reminder (same source).
- **What users say:** "Now they think I'm a new user, almost half a decade in!" (13 Mar 2026), about migration and AI pop-ups.
- **For Haven:** the in-context permission primer is good; the account and name steps are what a private app should skip.

### Drafts: opens ready to type

- **Flow:** "When you first launch drafts, it opens ready for you to type" ([docs](https://docs.getdrafts.com/gettingstarted/), undated). iCloud sync turns on by itself. A 2020 report says first launch asked for location and Siri ([forum](https://forums.getdrafts.com/t/just-downloaded-app-no-actions/6805), 26 Feb 2020, old).
- **Paywall:** a Pro prompt "when you use features which require it" ([docs](https://docs.getdrafts.com/draftspro), undated).
- **What users say:** "the fastest way to get your thought down" (15 Sep 2026); "YOU SPAMMED ME FOR A REVIEW." (2 Feb 2026).
- **For Haven:** the fastest first note in the study, and a warning about review prompts.

### Things 3: a tutorial project instead of a tour

- **Flow:** an icon animation ([release notes](https://culturedcode.com/things/iphone/help/releasenotes/), 8 Dec 2025), a few onboarding cards (fixed in 3.25.1, 22 Oct 2026; their wording isn't public), then "the tutorial project that we offer when you launch Things for the very first time", "Meet Things iOS" ([support](https://culturedcode.com/things/support/articles/2803553/), undated). It can be recreated from Settings, Help, "Create Tutorial Project".
- **Account, prompts, paywall:** none; Things Cloud is optional and set up later. Calendar access only when the user turns on calendar events.
- **What users say:** worked through the tutorial project and found it answered every early question (5 stars, 16 Sep 2025); not warned to set up sync, lost data on a new phone (1 star, 2 Apr 2026).
- **For Haven:** learn by doing, keep it short, make it restorable.

### Day One: sign-in and a paywall before the first entry

- **Flow:** intro video, a sign-in screen, an awards screen, a Gold then Silver paywall with a 30-day trial timeline, then a welcome entry; first entry at about 1:19 ([screensdesign](https://screensdesign.com/apps/day-one-journal-private-diary/), video 6 Jul 2026). The welcome entry is kept out of stats (2025.13, [release notes](https://dayoneapp.com/guides/release-notes/ios-release-notes/), 23 Jun 2025).
- **Account:** skippable, but an offline-only user describes a full-height wall with "skip for now" and a banner above all entries (3 stars, 3 Mar 2026).
- **Privacy in the first run:** no screen in the July 2026 capture is about privacy; it lives on the listing ("100% Private") and the site ("Only you have the encryption key.", [Privacy Pledge](https://dayoneapp.com/privacy-pledge/), undated).
- **What users say:** could not close the popup without agreeing to pay (2 stars, 17 Feb 2026); reviews mentioning AI since January 2025 average 2.3 stars (42 reviews, `notes/onboarding-best-in-class.md`).
- **For Haven:** the cautionary case. Haven's lack of sign-in, early paywall and AI is a selling point.

### Flighty: no onboarding, Pro at the point of need

- **Flow:** opens on a map with search; one flight in about 20 seconds; Pro free for that flight with "No account required." and no card ([listing](https://apps.apple.com/us/app/id1358823008), 29 Nov 2026; [help](https://flighty.com/help/complimentary-flighty-pro-flight), 11 Nov 2026). The October captures this rests on are now offline (Restitute study, 23 Oct 2026).
- **Prompts:** a delay-alert primer after the first flight; calendar access only when sync is turned on, explained on that screen ([help](https://flighty.com/help/calendar-import), 11 Nov 2026).
- **What users say:** praise for no account, just iCloud (5 stars, 16 Nov 2026); three 1-star reviews about marketing notifications (22 to 27 Nov 2026).
- **For Haven:** value first; paywalls titled after the feature that triggered them.

### General evidence

- **Apple, Human Interface Guidelines, Onboarding** ([page](https://developer.apple.com/design/human-interface-guidelines/onboarding), last changed 10 Jun 2024): help people learn by doing; make onboarding fast and optional; postpone setup; ask for a permission when the feature needs it; let people experience the app before asking them to buy or rate.
- **Apple, Ratings and reviews** ([page](https://developer.apple.com/design/human-interface-guidelines/ratings-and-reviews), 12 Sep 2023): ask after real engagement, never at first launch or mid-task; the system prompt shows at most three times a year.
- **App Review Guidelines** ([guidelines](https://developer.apple.com/app-store/review/guidelines/), read 29 Nov 2026): 2.3 metadata, screenshots included, must "accurately reflect the app's core experience"; 2.3.3 screenshots "should show the app in use"; 2.3.7 screenshots shouldn't include prices; 3.1.2(c) describe what a subscriber gets before asking them to subscribe.
- **Tutorials:** NN/g tested deck-of-cards tutorials with 70 people: task success 91% with, 94% without, and people who skipped found tasks easier ([NN/g](https://www.nngroup.com/articles/mobile-tutorials/), 8 Mar 2020, older). Mobbin: only 7.9% of 986 apps put a tutorial in onboarding ([Mobbin](https://mobbin.com/blog/the-long-onboarding-a-study-of-1-460-flows), 13 Jul 2026).
- **Paywall timing:** across all categories, onboarding paywalls convert more (Adapty: 1.35% vs 0.89% with a trial, [blog](https://adapty.io/blog/high-performing-paywall-2026/), 13 Mar 2026), but in Lifestyle and Utilities 48% of revenue starts after the first session ([Adapty, State of Paywalls 2026](https://adapty.io/state-of-paywalls/report/), data Oct 2025 to Sep 2026). RevenueCat: hard paywalls convert better, but first-year retention of annual subscribers is about the same (27% vs 28%) ([RevenueCat](https://www.revenuecat.com/blog/growth/subscription-app-trends-benchmarks-2026/), 19 Mar 2026).

## 5. Patterns

### 5.1 Screenshots: what the strongest sets do

1. **Frame 1 carries the promise and outside proof.** Bear (three laurels), Day One (award, press, users), Flighty (Apple Design Award), Things ("award-winning"), Craft (frames 2 and 3). Proof that only the app vouches for doesn't count (UpNote's "Best for Notes & Writing", NotePlan's unnamed "Top 10"). Haven has none yet, so its proof must be checkable: the privacy label, no account, the 2.3 MB size, works offline.
2. **Trust gets its own frame, in plain or numeric claims.** Day One "100% Private", Notesnook "0 trackers" with Privacy Guides, Standard Notes "100% private". The claims must match the label: Day One's frame says private while its label lists eight linked categories; Haven's label backs its claims.
3. **One system, one message a frame.** Bear's "For the…" series, Notesnook's headline-and-line, Things' bold lead. Same ground, type and phone position on every frame.
4. **The brand's own type, sentence case.** Craft's serif with italic accents, Bear's rounded sans, Things' system bold. None of the best uses an all-caps verb template.
5. **Real, specific content.** Bear's 3D printing journal, Notesnook's dated work notes, Apple's camping trip. Fake-looking or filler text (Standard Notes' "Be surroundings") reads as neglect.
6. **Show the thing being done.** Obsidian shows a [[link]] being typed; Drafts shows the keyboard up ("Launches Ready to Type").
7. **Close with a sweep-up.** Bear's "And Everything in between", Flighty's "All this. And so much more!", Drafts' "…and so much more…": for the people who swipe to the end.
8. **Dark Mode and the widget get a frame each** (Things 7 and 8, Craft 10, Drafts 5), as Apple suggests.
9. **8 to 10 frames.** Bear, Craft, Day One, Flighty and NotePlan use 10; Things and Drafts 8.

### 5.2 Screenshots: what to avoid

- **Screens the app doesn't have, or no longer has.** Haven's frames 1 and 4 (§6.1).
- **Unsourced laurels and claims** (UpNote, NotePlan).
- **Dated screens and device frames** (Standard Notes' 2017 notes, Simplenote's iOS 14 Home Screen, Joplin's Android dialogs).
- **Raw, uncaptioned screens** unless the brand carries them (Obsidian, Apple Notes, Haven's iPad frame).
- **A small phone in a big empty frame**: unreadable at search size (Haven today).
- **Prices in screenshots** (Guideline 2.3.7).
- **AI frames, for Haven.** Craft, Drafts and NotePlan sell AI; Haven's point is the opposite.

### 5.3 Onboarding: what the strongest flows do

1. **Nothing between launch and the first word.** Apple Notes, Bear, Drafts, Standard Notes, Joplin and Flighty. Their reviews praise it ("Just open and start writing", "the fastest way to get your thought down").
2. **Teach with content, not slides.** Bear's three welcome notes, Joplin's welcome notebook, Things' tutorial project, Day One's welcome entry. Restorable from settings (Bear, Things), kept out of counts (Day One). NN/g and the HIG point the same way.
3. **Say what local-only costs, once, politely.** Standard Notes' dismissible "Data not backed up" card; Notesnook's "Use offline" dialog. The reviews of UpNote and Things show the alternative: lost notes on a new phone.
4. **Sell the paid tier where it's needed, titled after the feature.** Bear (app lock), Drafts, Standard Notes, Flighty.
5. **If there is a trial, show it as a timeline with the reminder.** Notesnook ("Due today / 14 days free / Due {date}", "Apple will remind you…"); Day One's Gold timeline.
6. **Ask for permissions in context, with a primer.** Craft's notification screen at the first reminder; Flighty's delay-alert card after the first flight; Day One's reminder card.
7. **Keep every fact consistent.** Bear (14 vs 7 days) and NotePlan (7 days vs 2 weeks) contradict themselves across store, site and help.

### 5.4 Onboarding: what to avoid

- **Account walls before the first note** (Simplenote, Craft) and **sign-in as the first screen** (Day One).
- **A paywall before the first note** (Day One, NotePlan; Notesnook after sign-up).
- **A storage decision first** (Obsidian's vault).
- **Unexplained permission prompts** (Joplin's location, Drafts' location and Siri in 2020).
- **Moving free features behind the paywall later** (Notesnook's top complaint).
- **Pop-ups and review nags** (Day One, Drafts, Craft).

## 6. Haven today

### 6.1 The live screenshots

![Haven's live set](2026-11-30-onboarding-screenshots/assets/haven-set.jpg)

Five iPhone frames at 1284×2778 (the 6.5-inch slot), cream ground, espresso all-caps captions in Avenir Black (the layout `Haven/screenshots/compose_ios.py` describes), dark-mode screens in a phone frame. Graded with the Restitute study's scale (Great / Usable / Retake):

| # | Caption | Screen | Grade and why |
|---|---|---|---|
| 1 | "STAY · PRIVATE BY DESIGN" | "End-to-End Encryption ON", "Your notes are protected", AES-256, "Only you can read your notes", "Encrypted on this device first", "Sync uses zero-knowledge architecture", "Device Key Fingerprint: 8A2F…7D9E (Trusted)" | **Retake.** None of these strings is in the code or its history; the real Encryption screen is a password form, and encryption is Pro-only ("Upgrade to Haven Pro to unlock encryption."). Guideline 2.3. A free user never sees this screen. The message (privacy) is right; the picture isn't. |
| 2 | "FIND · ANYTHING INSTANTLY" | search for "Brain", six notes with the match highlighted | **Usable.** A real screen and a real feature; "FIND" is generic and it isn't what a searcher is looking for first. |
| 3 | "ORGANIZE · WITH COLORED FOLDERS" | All Notes with the folders sheet: Writing, Projects, Journal, Books, Reading List | **Usable.** Real; a smaller phone in a different, silver frame from the other four. |
| 4 | "WRITE · IN PURE MARKDOWN" | "Building a Second Brain" with headings, a list, a quote, tags; the toolbar shows a **microphone button** | **Retake.** The set's most important message (Markdown is the searchers' word) on a screen with the feature 1.1.1 removed. |
| 5 | "SEE · HOW IDEAS CONNECT" | the graph, about 25 gold labelled nodes | **Great.** The most distinctive picture Haven has; no other set shows a working graph view (NotePlan draws an illustration of one). |

Against the field:
- **Order:** a searcher for "markdown notes" sees privacy, search and folders first; "Markdown" appears in frame 4.
- **Missing messages:** "No AI" (Haven's own tagline), no account, [[wiki links]] being made, backlinks, the daily note and the widget, Notion import, the free Face ID lock, iPad and Mac.
- **Proof:** none, and none of the checkable facts.
- **Style:** the same all-caps verb template the Restitute study found readable but off-brand; the phone fills about 60% of the frame height; status bars read 14:20 to 14:33 instead of 9:41.
- **Slots:** 5 of 10.
- **iPad:** one uncaptioned dark frame. **Mac:** 5 frames (not studied here).

**The repo's `Screenshots/` folder is not the live set.** It holds an older dark set of six (serif captions: "Your thoughts, beautifully organized", "Write with clarity", "See how ideas connect", "Organize your way", "Find anything, instantly", "Private by design"), whose frame 2 also shows the microphone and frame 6 shows "Encryption is OFF". `APP-STORE-LISTING.md` plans an 8-frame set with "Voice & Daily Note" and is stale.

![Haven's repo screenshots](2026-11-30-onboarding-screenshots/assets/haven-repo-set.jpg)

**The listing text has the same problem** (description, fetched 29 Nov 2026): "Monthly: $2.99/month" while the in-app purchase is $1.99; "Folders with colors, drag to reorder, and bulk move" while 1.1.1 removed bulk move (commit 455401b, 11 May 2026). The description changes only with a new version; promotional text can change any time.

### 6.2 The first run, screen by screen

Read from `Haven/App/HavenApp.swift`, `Haven/Views/Onboarding/OnboardingView.swift` and `OnboardingPageView.swift`, and `Haven/Views/Settings/SubscriptionView.swift` on `main` (82597fa). Not captured on a device: the Mac's disk was too full to build safely, so this is a schematic.

![Haven's first run, from the code](2026-11-30-onboarding-screenshots/assets/haven-first-run.jpg)

1. **Slide 1, "Your second brain, built for clarity".** A large SF Symbol in animated rings, a serif title, a centred paragraph ("No distractions. No algorithms."). The "Haven" wordmark top left, "Skip" top right, a thin progress bar, a "Continue" button.
2. **Slide 2, "Your notes deserve better".** The "problem" slide: "Bloated apps. Slow performance. AI reading everything you write."
3. **Slide 3, "Write with real formatting".** Describes live Markdown in text; nothing to try.
4. **Slide 4, "See how your ideas connect".** Describes [[wiki links]] and the graph in text.
5. **Slide 5, "Private. End to end."** "Notes live on your device. Optional sync is encrypted with AES-256. Not even Haven can read your notes."
6. **Slide 6, "Made for people who think deeply".** "Built by one person… No venture capital. No data harvesting. Just craft." No Skip here. A filled "Start Writing" button and "Free to use · Pro unlocks sync".
7. **"Start Writing" opens the Haven Pro sheet**, not the editor: "Unlock sync and support indie development"; Cloud sync across devices, End-to-end encrypted sync, Support indie development, Early access to new features; Yearly $19.99 ("Best value") and Monthly $1.99; "Continue with Haven Free", Restore, Terms, Privacy; "No AI. No bloat. Just notes." in small print at the bottom. No trial is shown. **"Skip" on slides 1 to 5 goes straight in without this sheet.**
8. **The note list**, with one starter note created on first launch, "Welcome to Haven": "This is your first note. Edit or delete it any time.", the Markdown basics, how to type `[[`, and "Your notes stay on this device. Pro unlocks encrypted sync across devices." It isn't opened for the user.

No permission prompt appears at any point (Face ID only when the lock is turned on in Settings). There is no rating prompt anywhere in the code, and no export of notes.

**Where it is already ahead of most of the field:**
- No account, no sign-in screen (Simplenote, Craft and Day One ask first).
- No permission or tracking prompt.
- A starter note, as Bear, Joplin, Things and Day One have.
- A free tier with no note cap (UpNote stops at 50) and a free Face ID lock (Bear's, Notesnook's and UpNote's are paid).
- "Continue with Haven Free" is a clear, full-size exit from the paywall.

**Where it can lose people:**
1. **Six slides before a word is written.** The best-reviewed notes apps show none; NN/g found such tutorials don't help. Slides 3 and 4 describe what the welcome note could let people do.
2. **The first two slides spend the user's attention on positioning.** "Second brain" is Obsidian's subtitle ("Your second brain on the go") and NotePlan's frame 5; slide 2 opens on a complaint about other apps.
3. **"Start Writing" opens a paywall.** The button's label promises the editor. Only people who read all six slides see it; the ones who tap Skip never do.
4. **The paywall sells what a new user can't use.** "Cloud sync across devices" doesn't say "to your own server", which the support page and the Sync screen require; the sync server isn't published yet (`ops/keep-or-kill.md`, 29 Nov 2026). "Early access to new features" is a promise with nothing behind it in the code. Guideline 3.1.2(c) asks for a clear description of what the subscriber gets.
5. **The welcome note is created but not opened**, so the first thing after the paywall is a list.
6. **No word on backups.** Free notes live only in the app's storage on the device, and there is no export. UpNote's and Things' 2026 reviews show what happens on a new phone.
7. **No rating prompt, and 0 ratings after seven months on sale.** Every search neighbour above it shows a rating.

## 7. Proposal

### 7.1 Screenshot set, frame by frame

Rules this set follows, each from §2 to §5:
- **Frames 1 to 3 are the search row.** Each works alone at thumbnail size; together they say what's different, what it does, and the signature feature.
- **One message per frame**, in searchers' words: markdown, notes, private, wiki links, offline.
- **Only real, current screens**, re-captured from the shipping build: light mode except one, status bar at 9:41, the same phone frame throughout, no microphone, no Pro-only screen presented as the default.
- **Proof Haven can show before it has ratings:** facts anyone can check on the product page or in the app: no account, "Data Not Collected", no AI, works offline, a free Face ID lock, the download size.
- **No prices** (Guideline 2.3.7) and no claims about Pro until the Pro story is settled (§7.6, decision 2).
- **9 of the 10 slots.** Slot 10 stays free for proof after launch (a rating, a press quote).

| # | Message | Caption (headline · line) | Screen | Evidence |
|---|---|---|---|---|
| 1 | What's different | "No AI. No bloat. Just notes." · "Private Markdown notes. No account. Nothing collected." | the editor with a real note: a heading, bold text, a checklist and a [[link]], filling most of the frame | "No AI" is unclaimed in all 26 sets in §2; AI is sold by Craft (8), Drafts (6), NotePlan (4) and Notion's name; Day One's AI reviews average 2.3 stars. It is Haven's own tagline. Bear opens on a promise. |
| 2 | What it does, in the searchers' word | "Type Markdown. See it formatted." · "Headings, bold, lists and checkboxes render as you type." | the editor mid-typing, keyboard and formatting bar up | Replaces today's frame 4. "markdown notes" is the main term; Notedown's frame 2 and Bear's "Write naturally" sell the same moment; Drafts shows the keyboard. |
| 3 | The signature feature | "Link notes with [[wiki links]]." · "Backlinks show every note that points here." | `[[` autocomplete open over a note, with the backlinks list | Today's set never shows a link being made. Obsidian frame 4, Notesnook 7, NotePlan 5. The "wiki notes", "obsidian" and "zettelkasten" searches. |
| 4 | The picture nobody else has | "See how your ideas connect." · "Your graph grows from your links." | the graph, dark mode, 25 to 40 named nodes | Today's frame 5 (Great). No other set shows a working graph. Apple suggests one Dark Mode screenshot. |
| 5 | Trust, in checkable claims | "Private by default." · four chips: "No account" · "No AI" · "Data Not Collected" · "Works offline" | the lock screen ("Haven is locked", Face ID) over the note list, or Settings showing "Your notes stay on your device." | Day One frame 2, Notesnook frame 4, Standard Notes frame 2. Only free-tier facts: not "end-to-end encrypted", which is Pro. The label claim is checkable on the same page. |
| 6 | Find | "Find any note in a second." · "Full-text search highlights every match." | today's search screen, re-captured in light mode | Today's frame 2 (Usable). Notesnook frame 3. |
| 7 | Organize, without forcing it | "Folders, colors and #tags." · "Organize your way, or not at all." | the folders sheet with colours, and a note's tags | Today's frame 3; Simplenote 2, UpNote 3. |
| 8 | A daily habit | "Today's Note, one tap away." · "A Quick Capture widget for your Home Screen." | the Home Screen with the widget (New Note, Daily Note) beside the daily note's template (Tasks, Notes, Reflections) | Things 8, Craft 10, Drafts 5 give the widget a frame; Day One's habit frame (4); NotePlan's daily note. Not in today's set. |
| 9 | Moving in, and everything else | "Bring your notes from Notion." · a grid: "iPhone, iPad and Mac" · "Free, unlimited notes" · "Face ID lock" · "Dark mode" · "Under 3 MB" · "Made by one person" | the Notion import screen, or an icon grid in Flighty's frame-10 style | Flighty 9 and 10, Bear 10, Drafts 8. UpNote's import is a Premium feature and Notesnook's runs only on web and desktop; Haven's is free on iPhone. 2.3 MB against Notion's 563 MB is the "no bloat" proof. |

**Custom product pages** later can reorder the same frames: a "private notes" page leading with frame 5, an "Obsidian alternative" page leading with frames 3 and 4.

**Style.** Two directions, one recommendation:
- **A, for the next version:** keep the cream ground (`#F4ECE0`) and espresso ink, but set captions in the brand's serif (the app's title face, Georgia on the site) in sentence case, with a bigger phone that fills about 80% of the frame, and light-mode screens so the cream frames don't look dark at thumbnail size. Closest to the site and the Mac set.
- **B, to test:** an espresso ground with cream serif type and light screens. Nothing in either search row uses a dark brown ground; Notedown, Ember and Plainsight already use cream and amber.
- Haven has almost no search traffic, so Product Page Optimization would take months. Before that, show the "markdown notes" row with A and with B to 5 to 10 people for five seconds each and ask what the app does and which result they'd tap (§7.4).

**Sizes.** Apple requires at least one set for the medium Dynamic Island iPhone, plus a large set (1320×2868, 1290×2796 or 1260×2736; or 1284×2778 if no large Dynamic Island set is given), up to 10 per size, no transparency ([Apple, screenshot specifications](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications), read 29 Nov 2026). Build at 1320×2868 and 1206×2622. Screenshots for iPhone Duo become required from April 2027 for apps built with the iOS 27.1 SDK. **iPad:** reuse frames 1, 3, 4, 5 and 9 in the split-view layout. **Mac:** check the 5 Mac frames for the microphone and the encryption screen.

**The search check.** When the set is built, rerun `tools/search_row.py` for "markdown notes" and "private notes" with the new frames and look at the result on a phone at real size.

**Search asset and header (iOS 27), later.** One universal 16:9 image (5244×2950): the tagline on the left, the editor and the graph on the right, "No account. Nothing collected." underneath. It can follow the screenshots.

### 7.2 Onboarding: what to keep, cut and add

Keep the parts that already beat the field: no account, no permission prompt, no tracking, a starter note, a free tier with no cap. Change the order so the first thing a person does is write.

| # | Screen | Keep, cut or add | Why (evidence) |
|---|---|---|---|
| 1 | **One welcome screen** | **Cut** slides 1 to 6 to one screen: the wordmark, "No AI. No bloat. Just notes.", three short lines ("No account." "Your notes stay on this iPhone." "Nothing is collected."), and one button, "Start writing". No Skip needed. On the Mac, the same screen in a window. | Bear, Drafts, Apple Notes and Standard Notes show none, and their reviews praise it; NN/g and the HIG say tutorials don't help simple apps. Notesnook's slide 1 shows three short headings do the privacy job in one glance. Flighty's listing opens on what it doesn't do. One screen keeps Haven's promise visible once (owner decision: one or none). |
| 2 | **The welcome note, opened** | **Change** "Start writing" to open the welcome note in the editor, not the list and not a paywall. **Rewrite** the note as a hands-on demo on one screen: a heading, bold text, a checkbox to tick, and a [[link]] to a second short note ("How links work") that links back, so backlinks and the graph have something to show. End with two pointers: "Coming from Notion? Settings › Import." and "Turn on Face ID lock in Settings." | Bear's three welcome notes, Joplin's welcome notebook, Things' tutorial project: learning by doing (HIG). Keep it short: one Things reviewer found its tutorial assumed prior knowledge (15 Apr 2026), and a Joplin reviewer couldn't get rid of the "Welcome!" notebook (13 Dec 2025). Import matters early to switchers: Craft began pushing import to new users in March 2026, and UpNote's reviews are full of Evernote switchers. |
| 3 | **Welcome notes: housekeeping** | **Add** a "Restore welcome notes" item in Settings, real titles that VoiceOver reads, and leave them out of the note count. | Bear and Things restore theirs; Day One keeps its welcome entry out of stats; Bear's VoiceOver review. |
| 4 | **Paywall** | **Cut** it from the first run. Show Haven Pro where it's needed: the Sync and Encryption screens (already gated), and one line at the end of the welcome note. Title the sheet after the feature ("Sync your notes"), and say plainly what's needed: "Sync to a server you run. Encrypted on this iPhone before it leaves." Drop "Early access to new features" unless it exists. Keep "Continue with Haven Free" and the solo-developer line. If a trial is ever added, show it as Notesnook does: a dated timeline and "Apple will remind you before your trial ends". | Only Day One and Notesnook show a paywall in the first run; Day One's is its most criticised part. Bear, Drafts, Standard Notes and Flighty sell at the point of need. Adapty: utilities earn about half their revenue after the first session. Today's sheet sells "Cloud sync" a new user can't run until the server is published (`ops/keep-or-kill.md`); Guideline 3.1.2(c). |
| 5 | **Backup, said once** | **Add** a small, dismissible line on the list after a few notes exist: "Your notes live on this iPhone and are included in your iPhone backup." with a "Learn more" to the support page. **Owner decision:** add "Export all as Markdown" so that line can say "or export them any time". | Standard Notes' "Data not backed up" card; UpNote's (26 Nov 2026) and Things' (2 Apr 2026) lost-notes reviews. Haven stores notes in the app's Documents folder and has no export today. |
| 6 | **Rating prompt** | **Add** Apple's system prompt (`requestReview`) after real use, for example after the fifth note on a third different day, never in the first session or mid-note, at most once per version. | HIG ratings guidance; Standard Notes asks on the 18th, 45th and 105th launch; Drafts' "YOU SPAMMED ME FOR A REVIEW". Haven has no prompt in the code and 0 ratings. |
| 7 | **Permissions** | **Keep** none at launch. Offer Face ID from the welcome note and Settings, never as a launch prompt. | Things, Bear, Flighty; Joplin's unexplained location prompt. |
| 8 | **Notifications, marketing** | **Keep** none. | Flighty's November 2026 1-star reviews; Guideline 4.5.4. |

**What not to add:** an account, a quiz, more slides, a trial countdown, an exit offer, AI of any kind, or a paywall before the first note. Each appears above with reviews that complain about it.

**The trade-off to know.** Onboarding paywalls convert more on average (Adapty, RevenueCat), and moving Haven's out will likely lower first-session purchases. Two things argue for it anyway: what the sheet sells isn't usable yet, and in this category the early wall is what reviewers punish (Day One). Revisit once the Pro story is settled and there is a trial or hosted sync to show.

### 7.3 How to test it

- **Who:** 5 people who keep notes on their iPhone and haven't seen Haven; at least two who have never used Markdown.
- **How:** TestFlight on their own phone, thinking aloud. The only instruction: "Write down three things you need to do this week, using this app."
- **Watch:** time to the first typed word; whether they tick the checkbox and follow the [[link]] in the welcome note; whether they can say where their notes are kept; whether anyone expects to make an account; what they think Pro gives them.
- **Pass mark:** everyone writes within 30 seconds of opening the app; at least 4 of 5 can say the notes stay on the phone; nobody believes they need an account.
- **Screenshots, same week:** the 5-second test of the "markdown notes" row with style A and B.

### 7.4 Timing

- **Screenshots and the description go with the next version** (1.1.2 or 1.2): both lock with the approved version. The price and "bulk move" lines in the description should be fixed in the same submission. Promotional text can be changed today.
- **Onboarding in one pass:** the welcome screen, the rewritten welcome note, removing the paywall from the first run and the rating prompt are small code changes. The paywall wording depends on decision 2.
- **The search asset and header** can follow without a build.

### 7.5 What this study didn't cover

- Haven's Mac first run (it uses the same `OnboardingView`, with arrow keys) and the Mac screenshot set.
- Keywords and the subtitle (the ASO study).
- Live captures of any competitor's onboarding: everything in §4 is from public sources.

### 7.6 Decisions for the owner

1. **Frame 1's message:** "No AI. No bloat. Just notes." (recommended), or a privacy-first headline?
2. **What Pro says until the sync server is public** (the Pro story chosen on 29 Nov 2026 in `ops/keep-or-kill.md`): leave Pro out of the screenshots and first run (recommended), or describe it as "encrypted sync to your own server" now?
3. **Onboarding:** one welcome screen (recommended), or none at all, opening straight into the welcome note?
4. **Paywall:** out of the first run and shown at Sync and Encryption (recommended), or keep it after the welcome screen?
5. **Export:** add "Export all as Markdown" to the free tier, so the backup line can promise it?
6. **Rating prompt:** add the system prompt with the rule in §7.2?
7. **Style:** A (cream, serif) for the next version, with B tested first on 5 to 10 people? Or keep today's verb template?
8. **Listing cleanup:** fix the description's $2.99 and "bulk move" in the next version, and delete or update the stale `APP-STORE-LISTING.md` and the old `Screenshots/` set?

**The owner's answers, 30 Nov 2026:** the recommended options throughout. Frame 1 is "No AI. No bloat. Just notes."; Pro stays out of the screenshots and the first run until the sync server is public; one welcome screen; the paywall only at Sync and Encryption; style A. Export and the rating prompt were already built (1.2). The new first run is in the `claude/first-run` change (for 1.2); the screenshot set is in /Volumes/SSD/haven-notes/app-store-screenshots-1.2/.

## 8. Sources

**App Store data, fetched 29 November 2026 (US storefront)**
- Ranks: iTunes Search API, `https://itunes.apple.com/search?term=<term>&country=us&entity=software&limit=200`, for the eight terms in §1 and "haven", "haven notes" (`notes/search-ranks.json`).
- Listings: iTunes Lookup API (`https://itunes.apple.com/lookup?id=<id>&country=us`) and each app's App Store page, whose embedded data gives the subtitle, the screenshots in store order, the privacy label, the in-app purchases and the size (`notes/listings.json`):
  - Haven: [id6761369750](https://apps.apple.com/us/app/id6761369750).
  - Competitors: [Apple Notes](https://apps.apple.com/us/app/id1110145109), [Obsidian](https://apps.apple.com/us/app/id1557175442), [Bear](https://apps.apple.com/us/app/id1016366447), [Standard Notes](https://apps.apple.com/us/app/id1285392450), [Notesnook](https://apps.apple.com/us/app/id1544027013), [Simplenote](https://apps.apple.com/us/app/id289429962), [UpNote](https://apps.apple.com/us/app/id1389634515), [Joplin](https://apps.apple.com/us/app/id1315599797), [NotePlan](https://apps.apple.com/us/app/id1505432629), [Craft](https://apps.apple.com/us/app/id1487937127), [Drafts](https://apps.apple.com/us/app/id1236254471).
  - Best in class: [Things 3](https://apps.apple.com/us/app/id904237743), [Day One](https://apps.apple.com/us/app/id1044867788), [Flighty](https://apps.apple.com/us/app/id1358823008).
  - Search neighbours: [Notedown](https://apps.apple.com/us/app/id6785522355), [Notelane](https://apps.apple.com/us/app/id6761887912), [Notion](https://apps.apple.com/us/app/id1232780281), [ZenNotes](https://apps.apple.com/us/app/id6791751575), [Ember](https://apps.apple.com/us/app/id6761983097), [Minimal](https://apps.apple.com/us/app/id1442727443), [Secure Notepad](https://apps.apple.com/us/app/id711178888), [BlinkInk](https://apps.apple.com/us/app/id6771880110), [Locked Notes°](https://apps.apple.com/us/app/id1596300698), [Diary With Password](https://apps.apple.com/us/app/id1252208166), [n+otes](https://apps.apple.com/us/app/id596895960), [Plainsight](https://apps.apple.com/us/app/id6762402258); [Logseq](https://apps.apple.com/us/app/id1601013908) (left out).
- Reviews: Apple's reviews RSS feed (`https://itunes.apple.com/us/rss/customerreviews/id=<id>/sortBy=mostRecent/json`), read 29 Nov 2026; date ranges per app are in the notes.

**Apple**
- [Product page guidance](https://developer.apple.com/app-store/product-page/): screenshots in search, Dark Mode, up to 10.
- [Screenshot specifications](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications): sizes, iPhone Duo from April 2027.
- [Creative asset specifications](https://developer.apple.com/help/app-store-connect/reference/app-information/creative-assets-specifications): search asset, header, universal 16:9.
- [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/): 2.3, 2.3.3, 2.3.7, 3.1.2(c), 4.5.4, 5.6.1.
- [HIG Onboarding](https://developer.apple.com/design/human-interface-guidelines/onboarding) (10 Jun 2024) and [HIG Ratings and reviews](https://developer.apple.com/design/human-interface-guidelines/ratings-and-reviews) (12 Sep 2023).

**Onboarding.** Every claim in §4 is cited inline with its date; the three notes files carry the full source lists (about 150 sources): [leaders](2026-11-30-onboarding-screenshots/notes/onboarding-leaders.md) (Apple Notes, Obsidian, Bear, Simplenote, Craft), [privacy and indie](2026-11-30-onboarding-screenshots/notes/onboarding-privacy-indie.md) (Standard Notes, Notesnook, Joplin, UpNote, NotePlan, Drafts), [best in class](2026-11-30-onboarding-screenshots/notes/onboarding-best-in-class.md) (Things 3, Day One, Flighty, and the general evidence). The main ones:
- **Galleries:** [screensdesign](https://screensdesign.com) for Bear (16 Dec 2024), Craft (21 Jan 2025) and Day One (6 Jul 2026), public chapters and alt text only.
- **Open-source code:** [standardnotes/app](https://github.com/standardnotes/app), [streetwriters/notesnook](https://github.com/streetwriters/notesnook), [laurent22/joplin](https://github.com/laurent22/joplin), [Automattic/simplenote-ios](https://github.com/Automattic/simplenote-ios), read 29 Nov 2026.
- **Help centres:** [Obsidian](https://obsidian.md/help/), [Bear](https://bear.app/faq/), [Craft](https://support.craft.do/), [Standard Notes](https://standardnotes.com/help), [Notesnook](https://notesnook.com/help/), [UpNote](https://help.getupnote.com/), [NotePlan](https://help.noteplan.co/), [Drafts](https://docs.getdrafts.com/), [Things](https://culturedcode.com/things/support/), [Day One](https://dayoneapp.com/guides/), [Flighty](https://flighty.com/help/).
- **Research:** [NN/g, Mobile Tutorials](https://www.nngroup.com/articles/mobile-tutorials/) (8 Mar 2020); [Mobbin, 1,460 onboarding flows](https://mobbin.com/blog/the-long-onboarding-a-study-of-1-460-flows) (13 Jul 2026); [Adapty, State of Paywalls 2026](https://adapty.io/state-of-paywalls/report/); [Adapty, high-performing paywall](https://adapty.io/blog/high-performing-paywall-2026/) (13 Mar 2026); [RevenueCat, State of Subscription Apps](https://www.revenuecat.com/blog/growth/subscription-app-trends-benchmarks-2026/) (19 Mar 2026).
- **Earlier study used for Flighty and caption evidence:** [Restitute, onboarding and screenshots](/Volumes/SSD/Restitute/docs/research/2026-10-23-onboarding-screenshots.md) (23 Oct 2026).

**Haven itself** (read, not changed): `Haven/App/HavenApp.swift`, `Haven/Views/Onboarding/`, `Haven/Views/Settings/SubscriptionView.swift`, `SyncSettingsView.swift`, `EncryptionSettingsView.swift`, `Haven/Configuration.storekit`, `Haven/screenshots/compose_ios.py`, `Screenshots/`, `APP-STORE-LISTING.md`, `ops/keep-or-kill.md`, `docs/src/pages/support.astro`, commit 455401b (1.1.1).

**Files in this folder**
- `assets/<app>-set.jpg` and `assets/<app>/NN.jpg`: iPhone frames, 600 px wide; `assets/<app>/ipad/`: iPad frames, 500 px; `assets/search-neighbors/`: first three frames of the neighbours; `assets/search-*.jpg`: the two rows; `assets/haven-repo-set.jpg`, `assets/haven/repo/`: the repo's screenshots; `assets/haven-first-run.jpg`: the schematic.
- `notes/listings.json`, `notes/search-ranks.json`, `notes/ocr.jsonl`, `notes/lookup-vs-page.txt`, and the three onboarding notes.
- `tools/`: the scripts ([README](2026-11-30-onboarding-screenshots/tools/README.md)).
