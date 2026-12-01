# iOS 27: yearly update check

Shipyard step: Yearly iOS update (`iosyear`). Checked 29 November 2026 with Xcode 27.1 (27A9275) and the iOS 27.1 SDK.

## What was tested

- **Unit tests:** all 49 in `HavenTests` pass on the iOS 27.0 simulator (iPhone 17), including the new export, rating-prompt and link tests.
- **The app on iOS 27.0 (simulator):** launch, the note list, Settings, and Export All Notes through to a saved ZIP. The toolbar takes iOS 27's glass style on its own and reads well in light mode.
- **The Mac app** builds with the macOS 27 SDK.

Nothing broke that needed a fix.

## Second check (1 December 2026, iOS 27.0 simulator, iPhone 17)

- **UI tests:** the whole `HavenUITests` suite (47 tests) ran on iOS 27 for the first time. 11 failed; none of the failures was iOS 27 breaking the app:
  - 7 tests opened Sync Settings or Encryption expecting the Pro screens, but ran as a free user and got "Haven Pro Required". The tests and the Pro gate date from the same commit (May 2026), so these never passed. Pro-screen tests now launch with `--uitesting-pro`, a debug-only flag that starts the app as a subscriber (`SubscriptionManager.checkEntitlement`; release builds don't have it).
  - Adding a task tapped the keyboard's Return key by name, which iOS 27's keyboard can't scroll to. The test types a newline instead.
  - 3 accessibility audits: see `ops/a11y-app.md` (second pass).

  Running as a subscriber then showed two more stale tests, which had been skipping their steps as a free user: enabling encryption also needs the "I understand my password cannot be recovered" switch (the test now turns it on, tapping the switch itself), and in a new note the tag field sits behind the formatting bar while the keyboard is up (the test hides the keyboard first). **After the fixes: 46 of 47 pass**; the one left is the note list's open audit flag.
- **Found through those tests, and fixed: subscribers started every launch on the free tier.** The subscription manager was created the first time the Sync or Encryption screen asked for it, read nothing at launch (`Transaction.updates` reports only new transactions), and nothing redrew those screens when the entitlement arrived. A paying subscriber saw "Haven Pro Required" on Sync and Encryption on every launch until they opened the Haven Pro screen. The container now makes the manager at launch, the manager reads the current subscription first, and the container passes its changes to the screens (`SubscriptionLaunchTests`, with the app's StoreKit configuration).
- **Dark mode:** the accessibility audit passes in dark mode on the same four screens as in light; the note list's one open flag is the same in both.
- **The largest text size:** note list, editor and Settings checked by eye at the largest accessibility size. Fixed: note rows (title and folder chip) and the formatting bar. Body text, headings, Settings rows, headers and footers all scale.
- **Unit tests:** 99 run, 98 pass, 1 skipped (the live sync server test). The new Keychain tests need a signed test host: `xcodebuild test ... CODE_SIGN_IDENTITY=- CODE_SIGNING_REQUIRED=NO` ("Sign to Run Locally"); unsigned, they skip.
- **The Mac app** builds.

## Not tested yet

- A real device.

## Minimum iOS

Haven supports iOS 17 and macOS 14. Keep it until Organizer (or App Store Connect's analytics) shows what share of Haven's users are on 17 and 18; raising it is the owner's call.

## Apple's deadline

The live 1.1.1 was built in May 2026, before Xcode 27. From spring 2027 Apple expects uploads built with the iOS 27 SDK, so the next release (1.2) must be built with Xcode 27. It already builds cleanly with Xcode 27.1.

## Worth weighing for the next update

- A Control Center and Lock Screen control for "New note" (iOS 18+ controls), next to the existing widgets.
- The App Group entitlement, so the home-screen widget's note count updates (`ops/security.md`).
