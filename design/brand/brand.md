# Haven brand kit

> The final kit, from the owner's pick on 30 November 2026 among the options in [options.html](options.html): **icon A** (the H, tightened), **palette P2** (paper and espresso), **type T1** (New York and SF Pro). It replaces the kit documented on 29 November, which recorded the March 2026 build. Grounded in the March brand brief (/Volumes/SSD/haven-notes/branding/: calm, a sanctuary, quiet quality, no mascot) and the onboarding and screenshot research of 30 November (`research/2026-11-30-onboarding-screenshots.md`). The visual version is [brand.html](brand.html).

## Name and line

- **Name:** Haven. Store name "Haven Notes"; domain havennotes.app.
- **Tagline:** No AI. No bloat. Just notes.
- **Three words:** Fast. Private. Solid.

## Icon

| File | What it is |
|---|---|
| [assets/icon-light.svg](assets/icon-light.svg) | The H, tightened: two rounded stems (96 wide, radius 48) and a lighter crossbar (60 high) in warm white `#FAF7F3`, on a brown gradient `#9A7E55` to `#6E5530`. |
| [assets/icon-dark.svg](assets/icon-dark.svg) | iOS dark icon: the same H in lamplight amber `#D9A866` on espresso `#221A13`. |
| [assets/icon-tinted.svg](assets/icon-tinted.svg) | iOS tinted icon: a white H on black; iOS applies the tint. |
| [assets/favicon.png](assets/favicon.png) | The site favicon (32 px) and `apple-touch-icon.png` (180 px), from the light icon. |

The app's icon set (`Haven/Assets.xcassets/AppIcon.appiconset`), the Mac icon (`Haven/AppIcon.icns`) and the widget's gradient use the same files and values. No separate wordmark: "Haven" in New York, bold.

## Colors: paper and espresso

The app follows the system's light or dark setting; the site does too (`prefers-color-scheme`).

| Token (app: `Color+Haven.swift`; site: `--c-*` in `global.css`) | Light | Dark | Used for |
|---|---|---|---|
| `havenBackground` / `--c-bg` | `#F4ECE0` cream | `#221A13` espresso | Screens, pages |
| `havenSurface` / `--c-surface` | `#FBF6EE` | `#2E241B` | Cards, sheets, grouped lists |
| (site) `--c-elevated` | `#FFFFFF` | `#3A2E23` | Raised panels on the site |
| `havenTextPrimary` / `--c-text-primary` | `#2B2118` espresso ink | `#F4ECE0` | Body text |
| `havenTextSecondary` / `--c-text-secondary` | `#5B4A3C` | `#C9B9A6` | Captions, metadata |
| `havenPrimary` / `--c-accent` | `#7A5C33` brown | `#D9A866` lamplight amber | Buttons, selection, headings, site links |
| (site) `--c-accent-hover` | `#5E4626` | `#E6BC82` | Hovered links and buttons |
| `havenAccent` | `#3F6B5E` deep celadon | `#8FBFB2` | Links in notes, sidebar icons, the cursor |
| `havenOnPrimary`, `havenOnAccent` | `#FFFFFF` | `#221A13` | Text on a brown, amber or celadon fill |
| `havenBorder` / `--c-border` | `#D9CCB8` | `#4A3C2E` | Dividers, outlines |
| (site) `--c-border-strong` | `#C4B49C` | `#5C4B3A` | Stronger outlines |

The editor's own text and link colors (`MarkdownHighlighter.swift`) use the same ink, cream and celadon values.

### Contrast (WCAG 2.2, checked 30 November 2026)

| Pair | Light | Dark |
|---|---|---|
| Text primary on background / surface | 13.4 / 14.6 | 14.6 / 13.0 |
| Text secondary on background / surface | 7.2 / 7.8 | 9.0 / 7.9 |
| Brown or amber on background / surface | 5.3 / 5.7 | 8.0 / 7.0 |
| Celadon on background / surface | 5.2 / 5.6 | 8.4 / 7.4 |
| On-color text on brown, amber, celadon | 6.2 (white on brown), 6.0 (white on celadon) | 8.0 (espresso on amber), 8.4 (espresso on celadon) |

Every text pair is 4.5:1 or better. Borders are decorative (1.4:1 light, 1.6:1 dark) and never carry meaning alone. Lighthouse accessibility on the site, light and dark, 30 Nov 2026: 100 on /, /pricing/, /compare/ and /support/.

## Type

| Role | App (iOS, macOS) | Site |
|---|---|---|
| Interface | SF Pro, Dynamic Type text styles | `-apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, system-ui` |
| Notes, headings, the name | New York (`design: .serif`) | Georgia, "Times New Roman", serif (New York via the system on Apple devices) |
| Code | SF Mono | none |

No font files to license or bundle; the app keeps zero dependencies.

## Voice

Calm, honest, focused, plain. Says only what is true.

| Do | Don't |
|---|---|
| "Your notes live on your device." | "AI-powered", "revolutionary", "game-changing" |
| "Works offline." "Built for focus." | "Seamless", "enterprise-grade" |
| Say what Haven leaves out, and why. | Hype, exclamation marks, hidden limits |

## Where it's applied

- App: `Haven/Extensions/Color+Haven.swift`, `Haven/Services/Editor/MarkdownHighlighter.swift`, the app icon set and `AppIcon.icns`, the widget gradient (`HavenWidget/HavenWidget.swift`). Ships with the next app update.
- Site: `docs/tailwind.config.mjs` and `docs/src/styles/global.css` (light and dark), `docs/public/favicon.png` and `apple-touch-icon.png`, `theme-color` for both modes in `BaseLayout.astro`.
- Store: the 1.2 screenshots use the same cream and espresso; their in-app screens were captured before this change, so re-capture them once it's merged (`Haven/screenshots/seed_demo.py`, `compose_v12.py`).
