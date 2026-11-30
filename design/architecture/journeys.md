# Haven: screens, pages and journeys

> Documented 29 November 2026 from the code on main (82597fa): `Haven/App/AppState.swift` (the `Route` enum), `HavenApp.swift`, `Haven/Views/**`, `Haven/Mac/**`, `HavenWidget/`, `DeepLinkHandler.swift`, and the site in `docs/src/pages`. The map is [sitemap.html](sitemap.html).

## App screens (iOS and iPadOS; macOS shares them in one window)

| Screen | File | Reached from |
|---|---|---|
| Lock screen | `HavenApp.swift` (`LockScreenView`) | Launch, when Face ID / Touch ID lock is on |
| Welcome screen (one) | `Views/Onboarding/OnboardingView.swift` | First launch only; "Start writing" opens the welcome note |
| Note list (home) | `Views/NoteList/NoteListView.swift` | After onboarding or unlock; filter by All, folder or tag |
| Sidebar: Today's Note, All Notes, Folders, Tags | `Views/Sidebar/SidebarView.swift` | Note list's "Folders & Tags" button (iPhone); always shown on iPad and Mac |
| Note editor | `Views/NoteEditor/NoteEditorView.swift` (+ toolbar, tag picker, tasks, `[[` autocomplete) | Note list, sidebar's Today's Note, search, graph, wiki links, widget, `haven://` links |
| Search | `Views/Search/SearchView.swift` | Note list toolbar |
| Knowledge graph | `Views/Graph/GraphView.swift` | Note list toolbar |
| Settings | `Views/Settings/SettingsView.swift`: Library, Security, Appearance, Import, Sync, Subscription, About | Note list toolbar |
| Sync settings | `SyncSettingsView.swift` | Settings › Sync (Pro) |
| Encryption | `EncryptionSettingsView.swift` | Settings › Sync (Pro) |
| Haven Pro | `SubscriptionView.swift` | Settings › Subscription; "Upgrade to Pro" in Sync and Encryption |
| Notion import | `Views/Import/NotionImportView.swift` | Settings › Import |
| Widgets: Quick Note, Daily Note | `HavenWidget/` | Home screen; open `haven://new-note` and `haven://daily-note` |
| Mac only: Quick Note panel, menu commands, Settings window | `Mac/QuickNotePanel.swift`, `MacMenuCommands.swift`, `MacSettingsView.swift` | Global hotkey, menu bar, ⌘, |

## Site pages (havennotes.app)

| Page | Links out to |
|---|---|
| `/` home | `/#features`, `/story/`, `/compare/`, `/pricing/`, App Store |
| `/story/` | home, App Store |
| `/compare/` (Haven vs Notion, Bear, Apple Notes, Obsidian) | `/pricing/`, App Store |
| `/pricing/` | App Store |
| `/changelog/` | |
| `/support/` (contact: support@havennotes.app) | `/privacy/` |
| `/privacy/`, `/terms/` | |
| `404` | home |

Every page carries the same header (Story, Compare, Pricing) and footer (Changelog, Support, Privacy, Terms).

## Journeys

### 1. First run (since 30 Nov 2026)
1. App Store page → install → launch.
2. One welcome screen: "No AI. No bloat. Just notes.", no account, notes stay on the device, nothing collected. "Start writing".
3. The welcome note opens in the editor: try bold and a heading, tick its task, follow [[How links work]], which links back.
4. Haven Pro is offered only at Settings › Sync, Encryption and Haven Pro, never in the first run.

### 2. Capture a thought fast
1. Home-screen Quick Note widget (or the Mac hotkey) → `haven://new-note`.
2. Note editor opens on a new note; autosave after 1 second.
3. Back → note list.

### 3. Daily note
1. Sidebar › Today's Note, or the Daily Note widget (`haven://daily-note`).
2. Today's note opens from its template (tasks, notes, reflection).

### 4. Link and find ideas
1. In a note, type `[[` → autocomplete → pick a note → a wiki link.
2. Tap a link → that note's editor.
3. Note list › Graph → tap a node → its note. Or Note list › Search → a result → its note.

### 5. Move in from Notion
1. Settings › Import › Notion import → pick the Notion export ZIP or folder.
2. Notes, folders and links arrive → note list.

### 6. Go Pro and sync
1. Settings › Subscription › Haven Pro (or "Upgrade to Pro" in Sync or Encryption) → buy.
2. Settings › Sync › Sync settings → the user's own server address and sign-in.
3. Settings › Sync › Encryption → set a passphrase → notes sync encrypted.

### 7. Get help (site)
1. Home → footer › Support → support@havennotes.app.

## Suggestions

Each one is separate and needs the owner's yes. The first three are also open Shipyard steps (User data, Support & feedback).

1. **Export notes** (Settings › Library › Export as Markdown, a ZIP of `.md` files in their folders). There is no way to take notes out of the app today.
2. **Help and feedback in the app** (Settings › About: Help and FAQ → havennotes.app/support/, Send feedback → mail to support@ with the app version, Rate Haven → the App Store review page). Today nothing in the app leads to support.
3. **Ask for a rating once**, after real use (for example the 10th note or the 5th day with a note), never during onboarding.
4. ~~Move the paywall out of the first run.~~ Done 30 Nov 2026 on the owner's yes, with one welcome screen and a hands-on welcome note.
5. **Privacy and terms in Settings › About**, linking to the site.
