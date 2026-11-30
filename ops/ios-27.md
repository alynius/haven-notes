# iOS 27: yearly update check

Shipyard step: Yearly iOS update (`iosyear`). Checked 29 November 2026 with Xcode 27.1 (27A9275) and the iOS 27.1 SDK.

## What was tested

- **Unit tests:** all 49 in `HavenTests` pass on the iOS 27.0 simulator (iPhone 17), including the new export, rating-prompt and link tests.
- **The app on iOS 27.0 (simulator):** launch, the note list, Settings, and Export All Notes through to a saved ZIP. The toolbar takes iOS 27's glass style on its own and reads well in light mode.
- **The Mac app** builds with the macOS 27 SDK.

Nothing broke that needed a fix.

## Not tested yet

- The UI test suite (`HavenUITests`) on iOS 27.
- Dark mode and the largest text size on iOS 27.
- A real device.

## Minimum iOS

Haven supports iOS 17 and macOS 14. Keep it until Organizer (or App Store Connect's analytics) shows what share of Haven's users are on 17 and 18; raising it is the owner's call.

## Apple's deadline

The live 1.1.1 was built in May 2026, before Xcode 27. From spring 2027 Apple expects uploads built with the iOS 27 SDK, so the next release (1.2) must be built with Xcode 27. It already builds cleanly with Xcode 27.1.

## Worth weighing for the next update

- A Control Center and Lock Screen control for "New note" (iOS 18+ controls), next to the existing widgets.
- The App Group entitlement, so the home-screen widget's note count updates (`ops/security.md`).
