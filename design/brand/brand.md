# Haven brand kit

> Documented 29 November 2026 from what is live: the iOS and macOS app (Haven/Extensions/Color+Haven.swift, Font+Haven.swift, Assets.xcassets/AppIcon.appiconset) and the site (docs/tailwind.config.mjs, docs/public). The direction behind it was chosen in March 2026: "Contemporary Warm Refined" (/Volumes/SSD/haven-notes/branding/visual/visual-identity.md, BRAND-BRIEF.md). Where the build departs from that plan, this file records the build. The visual version is [brand.html](brand.html).

## Name and line

- **Name:** Haven. Store name "Haven Notes"; domain havennotes.app.
- **Tagline:** No AI. No bloat. Just notes.
- **Three words:** Fast. Private. Solid.
- **Positioning:** a personal knowledge sanctuary: your notes on your device, nobody else reading them.

## Logo and icon

| File | What it is |
|---|---|
| [assets/icon-light.svg](assets/icon-light.svg) | App icon: a geometric "H" (two rounded bars and a crossbar) in warm white on a brown gradient, `#A08558` to `#785E35`. |
| [assets/icon-dark.svg](assets/icon-dark.svg) | iOS dark icon: the same "H" in brown on a transparent ground. |
| [assets/icon-tinted.svg](assets/icon-tinted.svg) | iOS tinted icon: the "H" in greyscale for the system tint. |
| [assets/favicon.png](assets/favicon.png) | Site favicon (from docs/public). |
| [assets/og-image-600.png](assets/og-image-600.png) | The site's social card, resized from docs/public/og-image.png. |

There is no separate wordmark. "Haven" is set in the system serif (New York on Apple devices, Georgia on the site), bold.

The March plan's icon ("Layered Thought", three overlapping cards) was not built. The "H" replaced it.

## Colors

The app has light and dark mode and follows the system setting. The site is dark only.

| Token (app) | Light | Dark | Used for |
|---|---|---|---|
| `havenPrimary` | `#8B6F47` | `#A0855E` | Brand brown: buttons, selected states, headings (50 uses) |
| `havenAccent` | `#6B9B8E` | `#7BAFA2` | Celadon: links, sidebar icons, tints, the text cursor (52 uses) |
| `havenSecondary` | `#C9B59A` | `#D4C2AA` | Taupe: defined, not used in the app today |
| `havenBackground` | `#FEFDFB` | `#161512` | Screen background |
| `havenSurface` | `#FAF7F3` | `#252018` | Cards, sheets, the editor surround |
| `havenTextPrimary` | `#1A1815` | `#FAF7F3` | Body text |
| `havenTextSecondary` | `#6B6560` | `#A89E94` | Captions, metadata |
| `havenBorder` | `#E8E2DA` | `#3D3730` | Dividers, outlines |

Site (docs/tailwind.config.mjs): background `#161512`, surface `#1E1B17`, elevated `#252018`, text `#FAF7F3` and `#A89E94`, accent `#A0855E` (hover `#B8996A`), borders `hsl(30, 8%, 20%)` and `hsl(30, 10%, 28%)`, and soft brown glows (`rgba(160,133,94,0.12–0.18)`).

### Contrast (WCAG 2.2, checked 29 November 2026)

| Pair | Ratio | Small text (4.5) | Icons and large text (3.0) |
|---|---|---|---|
| Text primary on background, light | 17.4 | pass | pass |
| Text secondary on background, light | 5.7 | pass | pass |
| Brand brown on background, light | 4.6 | pass | pass |
| White on brand brown (buttons) | 4.7 | pass | pass |
| **Celadon on background, light** | **3.1** | **fail** | pass |
| Taupe on background, light | 2.0 | fail | fail |
| Text primary on background, dark | 17.1 | pass | pass |
| Text secondary on background, dark | 6.9 | pass | pass |
| Brown `#A0855E` on background, dark (app and site) | 5.2 | pass | pass |
| Celadon on background, dark | 7.4 | pass | pass |

## Type

| Role | App (iOS, macOS) | Site |
|---|---|---|
| Interface: navigation, buttons, labels, lists | SF Pro (the system font), Dynamic Type styles | System sans: `-apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, system-ui` |
| Note content and headings, the "Haven" name | New York (`design: .serif`): `havenContentTitle` title semibold, `havenContentBody` body, `havenContentH2` title3 semibold | Georgia, "Times New Roman", serif |
| Code | SF Mono | (none on the site) |

The March plan named Sohne and Crimson Text. The build uses the system serif and sans instead: no font files to license or bundle, Dynamic Type for free, and the app keeps zero dependencies. Site sizes: hero `clamp(36px, 5vw, 64px)`, display `clamp(32px, 4vw, 56px)`, body 17 px, reading width 640 px.

## Shape and motion

- Corner radius: 6–8 pt on controls, 12 pt on cards.
- Motion: ease-out, 200–250 ms; the site uses `cubic-bezier(0.16, 1, 0.3, 1)` and turns smooth scrolling off under reduced motion.
- Shadows on the site are warm and soft (`warm-sm` to `warm-lg`); the app stays flat.

## Voice

Calm, honest, focused, plain. Like a quiet, competent librarian: says only what is true.

| Do | Don't |
|---|---|
| "Your notes live on your device." | "AI-powered", "revolutionary", "game-changing" |
| "Works offline." "Built for focus." | "Seamless", "enterprise-grade" |
| Say what Haven leaves out, and why. | Claim features it doesn't have, or hide limits. |
| Short sentences. Facts with dates. | Exclamation marks, hype, em dashes (removed site-wide in November 2026). |

Samples in use: headline "No AI. No bloat. Just notes."; button "Upgrade to Pro"; store close "Your notes. Nobody else's."

## Suggestions

Each one is separate and needs the owner's yes. Nothing here has been changed.

1. **Darken the light-mode celadon for text.** `#6B9B8E` on the light background is 3.1:1, below the 4.5:1 small text needs. The sidebar labels and wiki-link suggestions use it as text. `#4A7A6D` keeps the hue and reaches 4.8:1 on the background and 4.6:1 on the surface. Dark mode is fine.
2. **Drop or use taupe.** `havenSecondary` is defined and unused. Either delete it or give it one job (for example a divider tint), never text: it is 2.0:1.
3. **Give the site a light mode** that matches the app's light palette, or say in this kit that the site is dark only on purpose. Today a visitor in light mode lands on a dark page next to a light App Store listing.
4. **Make "HAVEN NOTES" the wordmark** in the serif, so the store name, the site and any future filing match (see research/2026-11-29-trademark-check.md).
