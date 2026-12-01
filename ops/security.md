# Security

What protects havennotes.app and the Haven app. Shipyard step `security`. Written 29 Nov 2026.

## The site (docs/, Astro 7 on Vercel)

| Piece | State |
|---|---|
| HSTS, CSP, nosniff, X-Frame-Options DENY, Referrer-Policy, Permissions-Policy | On every response (`docs/vercel.json`), checked live 27 Nov 2026 and by seo-ops C28 on 29 Nov |
| Dependencies | Astro 7.4.13 and Vite 8 since 27 Nov 2026 (PR #6): `npm audit` 0, GitHub's alert list 0 |
| Dependabot | Alerts on since 26 Nov 2026; version updates from `.github/dependabot.yml` (added 29 Nov 2026): `docs/` npm weekly with minor and patch grouped, GitHub Actions monthly |
| Forms | None on the site, so there's nothing to rate-limit |
| Scripts | The site's own `site.js` and Umami (analytics.blhole.com) only |

Deploys are by CLI (`vercel deploy --prod` from `docs/`), with the owner's yes each time. Astro 7 needs Node 22.23.4 or newer wherever it's built.

## The app

- No third-party SDKs and no package dependencies. StoreKit 2 talks only to Apple.
- Notes are stored on the device. Encryption (a Pro feature) is in `Haven/Views/Settings/EncryptionSettingsView.swift` and its service.
- Sync goes only to a server the user configures (address and token in Settings › Sync). It must be HTTPS. The token is the user's own.
- No keys in the app (`ops/secrets.md`).

## App security review (29 November 2026)

The security-review checklist was run over the whole app at main 82597fa (encryption, sync client, Notion importer, rendering, the app lock, deep links and the widget, StoreKit, logging, entitlements). Fine as it was: PBKDF2-SHA256 with 600,000 iterations and a 32-byte salt, AES-GCM with random nonces, the key in the Keychain as `WhenUnlockedThisDeviceOnly`; no web view or HTML rendering; HTTPS required for sync and no ATS exceptions; no logging at all; SQL always bound; StoreKit rejects unverified transactions; the Notion importer never unzips (no zip-slip).

| Severity | Finding | State |
|---|---|---|
| High | The app lock switched itself off whenever Face ID or Touch ID couldn't be checked (locked out after failed tries, permission denied, a closed MacBook lid), so the notes showed | **Fixed** (this PR): the lock follows the setting and falls back to the passcode; it is off only on a device with no passcode (`BiometricService.isEnabled`) |
| High | On the Mac, the Settings window opened while Haven was locked; from it the lock, encryption or the sync server could be changed | **Fixed**: the Settings window shows the lock screen while locked; turning the lock off needs Face ID, Touch ID or the passcode, on iOS and Mac |
| Medium | The app switcher showed the open note while the lock was on | **Fixed**: a cover hides the notes whenever Haven isn't active (iOS) |
| Medium | Links in notes opened any URL scheme (`file:`, `smb:`, `shortcuts:`), behind harmless link text that can arrive by sync, import or paste | **Fixed**: only http, https and mailto become links or open (`Haven/Utilities/SafeLink.swift`, tests in `HavenTests/Services/SafeLinkTests.swift`) |
| Low | A pasted URL's fetched page title went into the note unescaped, so a crafted title could plant a second link | **Fixed**: brackets, parentheses and line breaks are removed from the title. The fetch itself stays (it is how pasted links get their title); the site sees the request |
| Low | The Mac locked only when hidden or minimised | **Fixed**: it also locks when the screen sleeps or locks, the Mac sleeps or the user switches accounts |
| Medium | Turning encryption on left earlier plain-text copies on the sync server; turning it off went back to plain text without a warning | **Fixed** (this PR): turning encryption on re-uploads every note and task as ciphertext; turning it off asks first and says later syncs are unencrypted |
| Medium | One note that failed to decrypt or save stopped all sync | **Fixed**: each pulled item is applied on its own; failures are counted (Sync Settings shows them) and sync carries on |
| Low | PBKDF2 and SecRandom return codes unchecked (could leave an all-zero salt or key) | **Fixed**: failures now throw |
| Low | Encrypted fields aren't bound to their note id (the server could swap them) | Open: needs a versioned format; documented in the sync server's SECURITY.md |
| Low | The sync token is `AfterFirstUnlock` (moves with backups); on macOS the Keychain accessibility class needs `kSecUseDataProtectionKeychain` | **iOS fixed** (1 Dec 2026): saved `AfterFirstUnlockThisDeviceOnly`, and a token saved the old way is re-saved on the next launch (`SyncTokenKeychainTests`; they need a signed test host). A phone restored from a backup asks to connect to the server again. **Mac open:** the data-protection keychain needs checking in a signed Mac build |
| Low | `haven.sqlite` uses the default file protection, and deleted notes are never purged from the database or the search index | Open: `NSFileProtectionComplete` would block any future background work; purging needs a retention rule (owner) |
| Info | The App Group entitlement is missing from the app and the widget, so the widget's note count never updates; the widget has no privacy manifest; `C617.1` (file timestamps) is declared but unused | Open: adding the App Group needs the owner's Xcode signing (Signing & Capabilities) |

## Sync fixes (30 November 2026, this PR)

The five sync bugs found while preparing the open-source server (`haven-sync-server-oss/PUBLISHING.md`, section 6) are fixed, with 26 new tests (`SyncManagerTests`, `EncryptionServiceTests`, a fake server in `HavenTests/Support/`) and one live check against a local copy of the open-source server, which stored only ciphertext and, on a second round, uploaded nothing:

- **Encryption salt:** the account's salt now lives on the sync server in a reserved note (`haven-e2e-params-v1`: the salt and an encrypted check value), so every device with the same password derives the same key; a wrong password is refused and changes nothing (`Haven/Services/Sync/E2EParams.swift`).
- **Pulled tasks** are applied (and deleted), with the remote time, without being queued again.
- **Pulled notes** keep the server's time and are no longer uploaded again (encrypted notes used to echo forever).
- **Folders:** a note in a folder this device doesn't have lands in no folder instead of stopping sync. Folders themselves still don't sync.
- **Task text** is encrypted when encryption is on.
- **Sync survives a restart:** the server address and the on/off setting are restored at launch (they weren't, so sync stopped after every restart).

Owner decisions left (also on the board): what "Disable encryption" should do to the copies already on the server; no way to change the encryption password once the salt is on the server; folders don't sync.

## What's left

- **Owner:** two-factor sign-in on GitHub, Vercel, the registrar (Hostinger) and App Store Connect.
- **Ship the fixes** in the next App Store build (1.2), then mark the review's findings fixed in the release notes.
- **The open Low and Info rows above.**
- **Sync server:** if it's published (`ops/keep-or-kill.md`, the Pro story), review it before anyone runs it.
