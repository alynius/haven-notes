# Sources for the alternatives pages and /no-ai-notes-app/ (1 Dec 2026)

Condensed from four research passes on 1 Dec 2026; each fact was read on the app maker's own site, help pages, blog, pricing page, Apple Support or the US App Store. The pages state these facts through docs/src/data/apps.ts and link the key sources inline. Use this list for the monthly refresh in ops/refresh.json.

Not reachable on 1 Dec 2026: Reddit threads (the reasons people switch come from the Obsidian and Bear forums, Hacker News and MacRumors instead). iA Writer's iPhone price differs between ia.net ($49.99) and the US App Store ($19.99 that day), so the pages say "one-time purchase" without a figure.

## Obsidian alternatives research (agent, 1 Dec 2026)

Obsidian: app free, no sign-up (obsidian.md/pricing). iOS listing free, iOS 15.6+, v1.15.1, "Data Not Collected" (apps.apple.com/us/app/obsidian-connected-notes/id1557175442).
Sync Standard $4/mo yearly or $5 monthly, 1 vault 1 GB; Plus $8/$10, 10 vaults 10 GB (obsidian.md/sync). Publish $8/$10.
Sync E2E default AES-256-GCM (obsidian.md/help/sync/security).
iOS vault: iCloud (Obsidian folder in iCloud Drive) or Obsidian Sync; Dropbox/GDrive/OneDrive/Syncthing not supported on iOS (obsidian.md/help/Getting+started/Sync+your+notes+across+devices).
Community plugins run on mobile except desktop-only (obsidian.md/mobile; docs.obsidian.md/Plugins/Getting+started/Mobile+development).
No built-in AI; roadmap: agent skills shipped Nov 2026, MCP in progress (obsidian.md/roadmap/).
Bases public 1.9.10 (18 Aug 2025). 1.15 mobile voice capture, PDF export.

Reasons (Obsidian forum): slow resume 1-3 s (forum.obsidian.md/t/extremely-slow-ios-app-wakeup/108392); startup ~2 s (…/113900); reloads, mobile plugins, capture (…/103069); iCloud vault not detected (…/115862); memory reloads with plugins (…/88015).

Bear: free; Pro $3.99/mo $39.99/yr on bear.app (App Store text still $2.99/$29.99); SQLite DB; [[wiki links]] + backlinks; CloudKit, E2E only with ADP, titles/tags unencrypted; per-note encryption (Pro); no built-in AI, Mac CLI/MCP; Mac, iPhone, iPad, Watch, Bear Web (Pro).
Logseq: public iOS app v0.10.9 Apr 2024; DB version beta for backers, native iOS invite-only since 20 Oct 2026; Sync $5/$15 via Open Collective.
Craft: free 1,500 blocks; Plus $9.99/mo $95.99/yr (US App Store); cloud-first; backlinks; no E2E (support.craft.do …19135342358812); built-in AI; Apple, Android, Windows, web.
iA Writer: $19.99 one-time iOS; Markdown files; iCloud/Dropbox/GDrive/OneDrive; wikilinks, no backlinks; no AI generator, Authorship feature.
1Writer: $4.99 one-time; Markdown files via iCloud/Dropbox/WebDAV; [[path]] links; last update Sep 2025.
NotePlan: $12/mo $99/yr; Markdown files, CloudKit/iCloud Drive; [[ ]] + backlinks; not E2E; built-in AI.
Notesnook: free plan; always E2E; open source; rich text, exports Markdown; backlinks "Referenced in"; no [[ ]] typing found; no AI; all platforms.
Joplin: free; Markdown in SQLite; backlinks only via plugins; E2E optional; all platforms.
Apple Notes: free; note links iOS 17+, no backlinks; export a note as Markdown; Markdown import converted to rich text since iOS 26; E2E with ADP; Apple Intelligence audio summaries.

## Notion offline alternatives research (agent, 1 Dec 2026)

Notion offline: 2.53, 19 Aug 2025, desktop + mobile apps only, not browser (notion.com/releases/2025-08-19, notion.com/help/use-pages-offline).
Per-page "Available offline" toggle in ••• menu; per device; subpages not included; Settings > Offline; can create pages offline.
Recents + Favorites download automatically on paid plans; Free picks by hand (notion.com/pricing). (Notion's offline guide says Business and Enterprise only; its help page, release note and pricing page say paid plans, which the page follows.)
Databases: first 50 rows of first view (help/use-pages-offline).
Not offline: embeds, AI blocks, forms, buttons, sharing/permissions; search shows downloaded pages first (notion.com/help/guides/working-offline-in-notion-everything-you-need-to-know).
Engineering blog Dec 2025: only pages marked for offline open without a connection (notion.com/blog/how-we-made-notion-available-offline).
Prices US: Plus $12 monthly / $10 yearly; Business $24 / $20; Enterprise custom. App Store Plus $11.99/$119.99.
Notion AI full on Business; Free/Plus limited trial.
Security: TLS + AES-256 at rest; no E2E (notion.com/security). Account sign-in required (implied).

Reasons: HN Aug 2025 offline thread news.ycombinator.com/item?id=44954665 (outages, speed, local files, lock-in); Anytype forum Mar 2026 community.anytype.io/t/notion-power-user-trying-anytype/30428; Obsidian forum Jan 2025.

Obsidian: free, no sign-up; Sync $4/$5; Markdown files offline; Bases (table, list, cards, kanban, map) obsidian.md/help/bases; no built-in AI; Win/mac/Linux/iOS/Android; no web.
Anytype: successor "Anytwo" announced Sept 2026 needs hard migration (community.anytype.io/t/anytwo-and-the-future-of-anytype/31235); free 100 MB remote; local-first, always works offline (doc.anytype.io/anytype/data/sync-and-backup); E2E; views list/grid/calendar/kanban/gallery/graph; AI alpha only.
AFFiNE: free plan unlimited local workspaces; Pro $7.99/$6.75; desktop keeps docs on device, offline without account (affine.pro/download); not E2E yet (affine.pro/blog/faq); table + kanban; AI add-on.
Capacities: free tier; Pro $9.99 yearly/$11.99; downloads all notes after login into app storage, logout deletes (docs.capacities.io/misc/offline-support); not E2E by choice; AI on Pro; all platforms.
Craft: free 1,500 blocks; Plus $9.99/$95.99 App Store; Mac/iPhone/iPad keep every doc on device (support.craft.do/en/introduction/offline); not E2E; collections with table/gallery/kanban; AI incl. on-device models.
Apple Notes: free; "On My iPhone" account keeps notes on device (support.apple.com/guide/iphone/add-or-remove-accounts-iph7262fd4fe/ios); E2E with ADP; tables only; Apple Intelligence.
Logseq: OG fixes only; DB beta since Jul 2026; iOS app last updated Apr 2024.
Joplin: free; E2E optional; Markdown tables; 3.7 AI chat beta desktop.
Notesnook: free plan unlimited notes, E2E default; saves to device first; full offline attachments need Essential; no databases; no AI.

## Bear alternatives + no-AI research (agent, 1 Dec 2026)

Bear Pro $3.99/mo $39.99/yr since 24 Nov 2026 (was $2.99/$29.99; existing subscribers keep old price without Bear Web); 7-day trial; no lifetime. blog.bear.app/2026/11/bear-web-is-almost-here-and-bear-pro-is-getting-a-new-price/
Pro adds iCloud sync, single-note encryption, app lock, Bear Web, themes, export PDF/HTML/DOCX/JPG (bear.app/faq/features-and-price-of-bear-pro/).
Sync: CloudKit only; ADP E2E note content, titles + tags unencrypted (bear.app/faq/syncing-privacy/).
Platforms: Mac, iPhone, iPad; no Android/Windows plans (bear.app/faq/what-about-bear-for-web-android-windows). Bear Web launched 24 Nov 2026 with Pro, any browser; not with ADP; no export/encrypted notes on web yet (blog.bear.app/2026/11/hello-bear-web/).
Links: [[wiki links]], Backlinks tab, nested tags.
AI: none built in; Bear 2.8 (29 Apr 2026, Mac) bearcli, Claude Connector, MCP server, opt-in (blog.bear.app/2026/04/bear-2-8-bearcli-claude-connector-and-mcp-server/).

Reasons: HN "Bear turns 10" Nov 2026 (Apple-only, SQLite lock-in, subscription no lifetime) news.ycombinator.com/item?id=50353383; Bear forum price thread Nov 2026 community.bear.app/t/…/20115; "Bear is not good" Mar 2026 …/18909; MacRumors Aug 2026 forums.macrumors.com/threads/markdown-in-notes.2487442/

Alternatives:
Obsidian free; Sync $4/$5 E2E; local Markdown; links, backlinks, graph; all platforms; no built-in AI.
Apple Notes free; iCloud; E2E with ADP; >> note links; no backlinks; imports Markdown iOS 26.
iA Writer: ia.net/writer/pricing says $49.99 Mac, $49.99 iPhone/iPad; the US App Store showed $19.99 on 1 Dec 2026, so the pages give no figure.
Craft free 1,500 blocks; Plus $9.99/$95.99; not E2E; built-in AI.
NotePlan $12/$99, no free tier; Markdown; links + backlinks; built-in AI (OpenAI).
Notesnook free tier 50 MB/month; from $19.99/yr; E2E; links + backlinks; no AI.
Typora $14.99, no mobile.
Ulysses $5.99/$39.99; iCloud; Apple only.
Simplenote free, not encrypted at rest, no longer in active development (simplenote.com/help/).
UpNote free to 50 notes, $1.99/mo or $39.99 lifetime; no E2E; no AI.

AI in notes apps:
Notion AI: Business + Enterprise; Free/Plus trial responses; full off switch only Enterprise (notion.com/help/notion-ai-faqs).
Apple Notes: Writing Tools; macOS 26 System Settings > Apple Intelligence & Siri toggle; iOS 27 per-feature controls, Screen Time > Content & Privacy Restrictions > Intelligence & Siri > Writing Tools (support.apple.com/guide/iphone/turn-restrict-access-apple-intelligence-iph3fed3f2c3/ios).
Evernote: AI Assistant, Semantic Search, AI Meeting Notes, on by default, off per feature in Settings > AI features (evernote.com/features/ai-features).
Craft: Assistant all plans, off per space per device.
Goodnotes: Goodnotes AI; AI Pass $9.99/mo.
OneNote: Copilot; Windows File > Options > Copilot.
Google Keep: Gemini list help on Pixel.
Samsung Notes: Note Assist.
NotePlan: OpenAI, disable via Command Bar.
Ulysses: Apple Writing Tools only.
No built-in generative AI: Bear, Obsidian, UpNote, Simplenote, Standard Notes; iA Writer "no chatbot built in and doesn't write for you" (ia.net/writer/support/basics/faq); Authorship feature.
Statements: Notesnook "we won't be adding anything that reads your notes" (notesnook.com/compare/evernote); Bear forum Sept 2025.

## Apple Notes export + alternatives research (agent, 1 Dec 2026)

Export iPhone (iOS 27 guide): open note, Share, "Export as Markdown" (View More if hidden). support.apple.com/guide/iphone/export-or-print-notes-iphdf551cfa2/ios ; iPad same (ipad50c393a8). iOS 26 guide step says "Export as Markup" (typo).
Mac macOS 26: File > Export as > Markdown (support.apple.com/guide/notes/not201900c07/4.13/mac/26). macOS 27: File > Export To > PDF or Markdown; Edit > Copy as Markdown (Mac only) (support.apple.com/guide/notes/not201900c07/mac).
One note at a time; no multi-note/folder export documented.
Import: macOS 26 / iOS 26+; Markdown converted to rich text; Mac File > Import Markdown, pick .md files, "Imported Notes" folder; iPhone: Files > touch and hold > Share > Notes (support.apple.com/en-us/102223, 2 Apr 2026); macOS 27 folder import with "Preserve folder structure on import".
Apple does not document export handling of images/checklists/tables/links/locked notes. Six Colors 26 Oct 2026: export makes folder with .md + Attachments folder of images.
Obsidian Importer: Mac only; reads NoteStore.sqlite after you pick Notes folder; skips locked notes, Smart Folders, attachments not downloaded; keeps tables, images, drawings, scans, checklists, links, folders, dates; free (obsidian.md/help/import/apple-notes).
Bear: macOS 26 export from Notes as Markdown then File > Import From > Markdown Folder; task lists become bullets, PDFs dropped (bear.app/faq/migrate-from-apple-notes/).
Exporter by Chintan Ghate: Mac, free, 5.0.1 20 Nov 2026; Markdown or HTML, keeps folders, dates, attachments; IAPs $4.99 (apps.apple.com/us/app/exporter/id1099120373).
Features: note links >> or Add Link (iOS 17); iOS 27 Link to Section; no backlinks. #tags, Tag Browser, Smart Folders. Locked notes E2E with passphrase; can't lock notes with tags, attachments, shared. ADP makes all Notes E2E; ADP not for new UK users (support.apple.com/en-gb/122234). Apple Intelligence: Writing Tools, audio transcript (iPhone 12+), summaries (iPhone 15 Pro+). iOS 26 Screen Time > Content & Privacy Restrictions > Intelligence & Siri > Writing Tools. Platforms iPhone, iPad, Mac, iCloud.com; no Notes in iCloud for Windows.
Reasons: HN Jun 2025 closed format, no bulk export, slow with big library (news.ycombinator.com/item?id=44191558); HN no Windows/Android (item?id=45442101); MacRumors notes vanished iOS 26.2 Dec 2025; MacRumors Aug 2026 not a Markdown editor.
Apps: Standard Notes free plain text, $90/$120 yr, E2E, owned by Proton; UpNote free 50 notes, $1.99/mo or $39.99 lifetime, [[ ]] + backlinks, no E2E; Drafts free, Pro $1.99/$19.99, iCloud, Apple only; Simplenote iOS app not updated since Nov 2024.

