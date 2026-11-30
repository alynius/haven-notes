# Release process

Last updated 29 November 2026. Shipyard step: Release process (`release`).

## Today

- Releases so far were archived and uploaded by hand from Xcode (`CLAUDE.md`, Archive and Upload). Builds on App Store Connect: iOS 1.0 (3, 4), 1.1 (3, 4), 1.1.1 (5); macOS 1.1 (4), 1.1.1 (5) (API, 29 Nov 2026).
- The version is set in `project.yml` and both Info.plists (1.1.1, build 5). No git tags yet.
- No CI. Xcode Cloud isn't connected (the App Store Connect API answers 404 for its product, 29 Nov 2026).

## CI: Xcode Cloud (owner connects it, about 10 minutes)

25 compute hours a month come with the developer membership; a Haven build and test takes a few minutes.

1. In Xcode, open `Haven.xcodeproj` from a clone of `alynius/haven-notes`. The schemes `Haven` and `HavenMac` are already shared (`Haven.xcodeproj/xcshareddata/xcschemes`), which Xcode Cloud needs.
2. Product › Xcode Cloud › Create Workflow, and let Xcode Cloud access the GitHub repo (this grants Apple access to GitHub, so it is the owner's step).
3. Workflow **Pull request**: start condition "Pull request changes" into `main`; action **Test**, scheme `Haven`, iOS Simulator iPhone 17 (latest iOS), test plan or scheme tests `HavenTests` only (the UI tests take long; run them before a release instead).
4. Workflow **Release**: start condition "Branch changes" on `main`; action **Archive**, scheme `Haven`, iOS, deployment preparation "TestFlight (Internal Testing Only)"; post-action **TestFlight internal testing** to a group "Owner". Add a second Archive action for `HavenMac` (macOS) when the Mac app is released together.
5. App Store Connect › Haven Notes › Xcode Cloud › Settings › Build Number: start at **6** (the last upload was 5). Xcode Cloud raises it on every archive; nobody edits `CFBundleVersion` by hand again.

No `ci_scripts` are needed: the `.xcodeproj` is committed, so Xcode Cloud doesn't have to run XcodeGen. After editing `project.yml`, run `xcodegen generate` and commit the project with the change.

## The checklist, for every update

1. `main` is green: Xcode Cloud's Pull request workflow passed, and locally `xcodebuild test … -only-testing:HavenTests -collect-test-diagnostics never` and the UI tests (`HavenUITests`) pass.
2. Version raised in `project.yml` (`CFBundleShortVersionString`, all three targets), `xcodegen generate`, committed.
3. Tried on a real iPhone from TestFlight: open, write a note, link one, search, export, lock and unlock.
4. Tried on the oldest supported iOS (17, simulator) and the smallest iPhone (iPhone SE, simulator) with the largest text size (Settings › Accessibility › Larger Text).
5. What's New written (English), and the site's `/changelog/` entry added (`docs/src/pages/changelog.astro`, newest first) for the same day.
6. Submitted with **phased release on** (App Store Connect › the version › Phased Release for Automatic Updates).
7. Day 3 of the phased release: Xcode › Organizer › Crashes, Hangs and Launch Time for the new version. Pause the phased release if crash-free users drop below 99.5%.
8. Tagged in git: `git tag v1.2.0 && git push origin v1.2.0`.

## Release log

| Version | Built with | Version created | Phased release | Organizer read | Tag |
|---|---|---|---|---|---|
| 1.0 (iOS) | not recorded | 30 Mar 2026 | not recorded | not recorded | none |
| 1.1 (iOS, macOS) | not recorded | 6 May 2026 | not recorded | not recorded | none |
| 1.1.1 (iOS, macOS) | not recorded | 18 May 2026 | not recorded | not recorded | none |
| 1.2 (next) | Xcode 27.1 | | | | |

## What's left for Done

- CI connected (above), so every pull request runs the tests and `main` reaches TestFlight on its own.
- One update (1.2) shipped through the checklist, with the day-3 Organizer read written in the log.
