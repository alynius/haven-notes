# Support & feedback

Last updated 29 November 2026. Shipyard step: Support & feedback (`support`).

## Channels

| What | Where |
|---|---|
| Support address | support@havennotes.app (forwards to the owner's inbox; set up 22 Oct 2026) |
| Help and FAQ | https://havennotes.app/support/ (sync, servers, encryption, offline, import) |
| In the app (built 29 Nov 2026) | Settings, Help: **Help & FAQ** (the support page), **Send Feedback** (a mail to support@ with the Haven version, build and iOS or macOS version filled in), **Rate Haven** (the App Store's write-a-review page), **Privacy Policy**. Same section in the Mac Settings window, General tab |
| Rating prompt (built 29 Nov 2026) | StoreKit's `requestReview`, after the person has finished 5 notes (closed a note after typing in it) and at least 3 days after first launch; at most once per app version; never during onboarding or UI tests. Apple shows it at most 3 times a year whatever the app asks |
| App Store reviews | App Store Connect, Ratings and Reviews. None written yet (API, 29 Nov 2026). Claude can draft replies; the owner posts them |

Code: `Haven/Services/Feedback/Feedback.swift` (`HavenLinks`, `ReviewPromptPolicy`, `ReviewPrompter`), `Haven/Views/Settings/ExportAndHelpViews.swift` (`HelpLinksSection`), the trigger in `NoteEditorView`'s `onDisappear`. Tests: `HavenTests/Services/ReviewPromptPolicyTests.swift`.

## How to check it works

- Settings, Help, Send Feedback opens Mail with the subject "Haven feedback" and a line like "Haven 1.2 (9), iOS 27.0.0".
- The rating prompt in a debug build: the counts are in UserDefaults (`reviewPrompt.firstLaunch`, `reviewPrompt.editedNotes`, `reviewPrompt.lastAskedVersion`). In debug and TestFlight builds the system shows the prompt every time it's asked; on the App Store it may not show at all, by design.

## What's left for Done

- The build with the feedback link and the prompt released.
- Reviews answered once they come (owner posts; Claude drafts).
