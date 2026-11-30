# User data & backups

Last updated 29 November 2026. Shipyard step: User data & backups (`userdata`).

## Where the data is

- **Notes, tasks, folders, tags and links** live in one SQLite file, `haven.sqlite`, in the app's Documents folder on the device (`Haven/Services/Database/DatabaseManager.swift`). Nothing leaves the device unless the person turns on Pro sync to their own server.
- **No account.** Haven has no sign-up, so Apple's in-app account deletion rule doesn't apply. Deleting the app deletes the data on that device.
- **Sync (Pro, optional):** a copy goes to the server the person runs. Haven, the company, receives nothing. Deleting it there is done on that server (the open-source server's `user:remove` command).

## Backups

- **iCloud device backup and Finder/iTunes backups include the database.** The Documents folder is backed up by default, and the app doesn't exclude the file (no `isExcludedFromBackup` anywhere in the code, checked 29 Nov 2026). Restoring a backup to a phone brings the notes back.
- **Not tested yet:** a real restore. To do once, on a spare device or after erasing a test phone: write three notes, back up to iCloud, erase, restore, open Haven and check the three notes, their folders and tags are there. Write the date and the result here.

## Export (built 29 November 2026)

Settings, Library, **Export All Notes** (iPhone, iPad; and Settings, General on the Mac).

- What it makes: `Haven Notes YYYY-MM-DD.zip`, one `.md` file per note, in a folder per Haven folder. Notes without a folder are at the top level.
- Each file starts with YAML front matter: `title`, `created`, `updated`, `tags` and `pinned`. The body is the note's Markdown exactly as stored, so `[[wiki links]]` keep working in Obsidian and similar apps. A note's tasks follow as a `## Tasks` list with `- [ ]` and `- [x]`.
- Names: characters that some file systems refuse (`/ \ : * ? " < > |`) become `-`; empty titles become `Untitled`; two notes with the same title in one folder get `Title 2`. Links to a renamed title won't match the file name.
- Deleted notes (in the trash) are left out.
- The ZIP comes from the system (`NSFileCoordinator` with `.forUploading`), so the app keeps zero dependencies. The save sheet is SwiftUI's `fileExporter`: Save to Files on iOS, a save panel on macOS.
- Code: `Haven/Services/Export/NoteExporter.swift` (`NoteExportBuilder` is the pure part), `Haven/Views/Settings/ExportAndHelpViews.swift`. Tests: `HavenTests/Services/NoteExportBuilderTests.swift`.

## How to check it works

1. In the app, Settings, Export All Notes, save the ZIP to Files.
2. Open the ZIP in Files: the folders and `.md` files are there. Open one: front matter, then the note.
3. Unzip it into an Obsidian vault: links between notes resolve.

## What's left for Done

- The export shipped in an App Store build, and tried on a real iPhone (above).
- One backup restore tested and dated (above).
