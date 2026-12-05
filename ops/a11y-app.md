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

Open at the time (all settled on 1 December 2026, below):
- "Tags" and "Tasks" in the editor: contrast failed.
- "Help" header and the Export footer: "Dynamic Type partially unsupported".
- Pre-existing, not accessibility: opening a new note and leaving it empty saves an "Untitled" note (the audit runs left three).

## After the brand change (1 December 2026)

The audit ran again with the paper-and-espresso colors (iOS 27.0, light): search and graph pass; the same "Tags"/"Tasks" contrast flags and Dynamic Type warnings as before, so the new colors added no contrast issue. New this run: three buttons without a description in the editor, most likely the iOS 27 keyboard's own buttons (the keyboard was up during this run); check with Accessibility Inspector before treating them as Haven's.

## Second pass (1 December 2026, iOS 27.0, light and dark)

The audit ran on the five screens in light and in dark mode, with the demo library on the simulator (37 notes in six folders), and the app was checked by eye at the largest accessibility text size (Settings, Accessibility, Larger Text, the last step). Each test now waits for its screen to settle first: audited mid-animation, steady text was reported as clipped, low-contrast or uncovered, and the results changed from run to run.

| Screen | Light | Dark |
|---|---|---|
| Note list | 1 "text may be clipped" (fixed 5 Dec, below) | the same |
| Settings | passes (2 accepted, below) | passes (2 accepted) |
| New note (editor) | passes | passes |
| Search | passes | passes |
| Graph | passes | passes |

Fixed:
- **Folder chips in the note list** were caption text at 85% of `havenPrimary` on an 8% tint, about 3.6:1 ("contrast nearly passed" three times). Full strength is about 4.8:1 by day and 7:1 at night.
- **Note rows at the accessibility text sizes:** the title shrank to "Lisbo…" and the chip broke mid-word ("Trav / el"). The chip now goes on its own line under the title, and the title may wrap to three lines.
- **The editor's formatting bar** at the accessibility sizes: its icons spilled out of their 44 pt buttons. The bar stops growing at the largest standard size, like the system's bars, and a long press on a button shows it large (Large Content Viewer).
- **The graph's "37 notes · 76 links" badge** failed contrast on its see-through material once it was back on screen (it sat below the screen until 1 Dec). It now sits on the solid surface color in full ink; so does Reset zoom.
- **Graph labels** were "potentially inaccessible text": drawn on the canvas, outside every element. Each note's element now covers its dot and its label, so VoiceOver's frame takes in the name and a tap on the name opens the note.
- **"Tags" and "Tasks"** were never low-contrast on the page (`havenTextSecondary`, 7.2:1). In a new note they sit behind the keyboard, and the audit measured them against its translucent background. The editor is now audited with the keyboard down, which also leaves out the system keyboard's own buttons.

Accepted (in the test, with the reason): Settings' "Help" header and Export footer, "Dynamic Type partially unsupported". Both grow with the text size; checked at the largest accessibility size. They're List header and footer views the audit can't resize in place.

Open at the time (fixed 5 December 2026, below): one "Text of this element may be clipped at larger Dynamic Type sizes" on the note list, with no element.

Not covered: graph labels stay 12 pt at every text size (they're drawn to a fixed screen size); VoiceOver reads each note's title and link count instead.

## The note list's clipped text (5 December 2026, iOS 27.0, iPhone 17 Pro, light)

With the demo library on the simulator, the note list showed four "Text clipped" flags, none with an element (the row is one combined accessibility element, so the audit can't name the text inside it). Bisecting by hiding one part of the row at a time found the source. With the rows blanked out, the flags went away. With the date or the folder chip hidden, all four stayed. With the preview hidden, the audit passed.

It was the **note preview**. The preview was the note's whole text with a two-line limit, so every preview was cut off mid-text. The audit reports cut-off text as clipped. Blank lines weren't the trigger: collapsing them left all four flags. A preview short enough to fit passed. Lifting the line limit (the check on 1 December) only moved the cut to the screen edge, where the full notes ran off the page, so the flag stayed. VoiceOver also read each row's whole note.

Fixed: the preview now shows the longest cut of the note that fits in two lines, ending on a whole word and "…" (`NoteRowView.swift`, `ViewThatFits` with a two-line height measured from the same font, so it follows the text size). At the default size the list looks the same, except that previews end on a whole word and lose the empty second line some had. At the largest accessibility size the preview fills two lines ("Now / Four Thousand…") instead of being cut mid-word. VoiceOver reads the shown excerpt.

The audit now passes on all five screens, at the default text size and at the largest accessibility size. The test never accepted this flag: its handler only accepts Settings' two Dynamic Type issues, so a clipped text fails it.

Search results use the same pattern (the note text, cut at three lines). The search audit runs with no query, so it doesn't see them. They're worth the same treatment.

## Still needs a person

- A VoiceOver run of the main journeys on a real iPhone (owner): open a note, write, link with `[[`, search, export.
- The largest text size and dark mode on a real iPhone (both checked on the simulator, 1 December 2026).

Run it: `xcodebuild test -project Haven.xcodeproj -scheme Haven -destination "platform=iOS Simulator,name=iPhone 17" -only-testing:HavenUITests/AccessibilityAuditUITests -collect-test-diagnostics never`
