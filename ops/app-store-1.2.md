# App Store text for Haven 1.2

Ready to paste into App Store Connect when 1.2 is submitted (owner). Name, subtitle and keywords come from `research/2026-11-30-aso.md` (the research PR); the rest follows what 1.2 actually changes. Nothing here has been entered in App Store Connect.

## What's New (1.2)

```
Take your notes anywhere, and get help faster.

• A simpler start: one welcome screen, then a short welcome note to try bold, headings, a task and a link.
• Export: Settings › Library › Export All Notes saves every note as a Markdown file in a ZIP, with its folder, tags and tasks.
• Help, feedback and rating links in Settings.
• Sync (Pro) is more reliable: tasks sync, notes no longer upload twice, a note in a folder another device doesn't have no longer stops sync, and sync picks up again after a restart.
• Encryption (Pro): every device with the same password now reads the same notes, and task text is encrypted too.
• Security: the Face ID lock can't be skipped when Face ID is unavailable, notes are hidden in the app switcher, and the Mac's Settings window waits behind the lock.
• Links in notes open only web and mail addresses.
• A new look: paper and espresso colors, a new icon, and no white flash when Haven starts.
• Notes always open in full: long headings no longer hide the last lines.
• The graph opens fitted to your screen, with names you can read.
• Haven Pro subscribers get Sync and Encryption straight away, without opening the Haven Pro screen first.
• Larger text: note titles wrap and folder names stay whole at the biggest sizes.
```

## Description: lines to correct

| Now (live, read 29 Nov 2026) | Change to |
|---|---|
| `• Monthly: $2.99/month` | `• Monthly: $1.99/month` (what the App Store charges) |
| `Haven Pro unlocks cloud sync and end-to-end encryption.` | `Haven Pro unlocks sync through a server you run yourself, with end-to-end encryption.` |
| `• End-to-end encrypted sync across devices (Pro)` | `• Sync through your own server, end-to-end encrypted (Pro)` |
| `• Folders with colors, drag to reorder, and bulk move` | `• Folders with colors and drag to reorder` (multi-select bulk move was removed in 1.1.1) |
| (missing) | add `• Export every note as Markdown` to FEATURES |

## Name, subtitle and keywords (the ASO proposal; your call)

- Name: `Haven Notes: Markdown Wiki`
- Subtitle: `Private Offline Second Brain`
- Keywords: `knowledge,graph,backlinks,zettelkasten,encrypted,tags,local,secure,daily,folders,linked,lock`

## Screenshots

The new 9-frame set (owner's choices of 30 Nov 2026: "No AI. No bloat. Just notes." first, no Pro, style A) is in /Volumes/SSD/haven-notes/app-store-screenshots-1.2/ with its README. Upload it with 1.2.


Two live frames show things the app doesn't have: frame 1 an encryption screen that never existed, frame 4 the microphone button removed in 1.1.1 (`research/2026-11-30-onboarding-screenshots.md`). Replace them with the new set before or with 1.2; App Review expects screenshots to show the app as it is.

## Before submitting

Follow `ops/release.md`. Turn on phased release. Add `/changelog/` on the site the same day (the 1.2 entry).
