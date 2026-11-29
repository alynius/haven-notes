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

## What's left

- **A security review of the app:** encryption, the sync client's token storage and transport, and the Notion importer's ZIP handling (untrusted input).
- **Owner:** two-factor sign-in on GitHub, Vercel, the registrar (Hostinger) and App Store Connect.
- **Sync server:** if it's published (`ops/keep-or-kill.md`, the Pro story), review it before anyone runs it.
