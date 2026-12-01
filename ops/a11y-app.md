# Accessibility: the app

Shipyard step: Accessibility (`a11y`), app part. The website part is in the board's evidence (Lighthouse 98, keyboard pass, 29 Nov 2026).

## Automated audit (30 November 2026)

`HavenUITests/AccessibilityAuditUITests.swift` runs Apple's `performAccessibilityAudit()` (contrast, Dynamic Type, clipped text, element descriptions, hit areas, traits) on five screens, on the iOS 27.0 simulator (iPhone 17, light mode). Each issue is printed with its element (`AUDIT …` lines in the test log).

| Screen | First run | After fixes |
|---|---|---|
| Note list | 2 Dynamic Type, 2 clipped text (one run only; the next two passed) | passes |
| Settings | 7 "contrast nearly passed" (section headers and footers in the system's translucent grey on Haven's warm background), 2 Dynamic Type | 2 Dynamic Type ("Help" header, the Export footer) |
| New note (editor) | 4 "element has no description" (the note text view), 2 contrast failed ("Tags", "Tasks" headings) | 2 contrast failed ("Tags", "Tasks") |
| Search | passes | passes |
| Graph | passes | passes |

Fixed:
- The note editor's text view is now named "Note text" for VoiceOver (`RichTextCoordinator.swift`).
- Settings section headers and footers use the app's secondary text color (5.4:1 or better) instead of the system grey.

Open:
- "Tags" and "Tasks" in the editor: their color is `havenTextSecondary` (5.4:1 on the background), so the audit probably caught them while they fade in. Check with Accessibility Inspector on a device; if real, drop the fade.
- "Help" header and the Export footer: "Dynamic Type partially unsupported". Both use system text styles; look at the largest accessibility size on a device.
- Pre-existing, not accessibility: opening a new note and leaving it empty saves an "Untitled" note (the audit runs left three).

## After the brand change (1 December 2026)

The audit ran again with the paper-and-espresso colors (iOS 27.0, light): search and graph pass; the same "Tags"/"Tasks" contrast flags and Dynamic Type warnings as before, so the new colors added no contrast issue. New this run: three buttons without a description in the editor, most likely the iOS 27 keyboard's own buttons (the keyboard was up during this run); check with Accessibility Inspector before treating them as Haven's.

## Still needs a person

- A VoiceOver run of the main journeys on a real iPhone (owner): open a note, write, link with `[[`, search, export.
- The largest text size (Settings, Accessibility, Display & Text Size, Larger Text) on the note list, editor and Settings.
- Dark mode (the audit ran in light mode).

Run it: `xcodebuild test -project Haven.xcodeproj -scheme Haven -destination "platform=iOS Simulator,name=iPhone 17" -only-testing:HavenUITests/AccessibilityAuditUITests -collect-test-diagnostics never`
