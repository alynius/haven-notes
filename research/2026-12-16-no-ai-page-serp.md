# /no-ai-notes-app/: search results study, 16 Dec 2026

The monthly search-results routine (`~/.claude/skills/seo-build/competitor-pages.md`), run on Haven's
page with the most impressions near page one.

## Baseline (Search Console, measure again on 16 Mar 2027)

- 16 Sep to 15 Dec 2026 (90 days): 236 impressions, 4 clicks, average position 7.6.
- 17 Nov to 15 Dec 2026 (28 days), by query: "notes app without ai" 4 at 8.0, "how to turn off goodnotes ai"
  4 at 10.0 and "how to turn off ai in goodnotes" 2 at 9.0, "note taking apps no ai" 3 at 8.7,
  "note taking apps without ai" 2 at 8.5, "no ai note taking app" 1 at 9.0, "ai notes: off" 3 at 35.7,
  "how to use notion without ai" 1 at 48. No clicks.
- Google Ads volume (DataForSEO, US): about 10 a month each for "notes app without ai", "no ai note
  taking app", "note taking app without ai" and "how to turn off goodnotes ai"; 20 for "how to turn off
  ai in notion". Small: the page's value is being the one complete answer, not traffic volume.

## Who ranks (DataForSEO, US, 16 Dec 2026)

- "notes app without ai": the.hosting (5 Android privacy note apps), otio.ai and screenapp.io (AI note
  tools), alternativeto.net, notecargo.huedaya.com (an app's own alternatives page), Reddit, Tumblr.
- "no ai note taking app": mostly lists of AI note takers (focusbox, blaze.today, hitpaw, revoyant).
- "how to turn off goodnotes ai": no Goodnotes page in the top 10; Gmail, Google Docs and Gboard
  articles, plus a Reddit thread.
- "how to turn off ai in notion": Chinese-language pages, a Chrome extension, a YouTube video and a
  Reddit thread. No Notion help page.

Many results came back behind Google's bot check and show only a domain.

## REA (inspect-web-page) against ours

| Page | Headings | Tables | Images |
|---|---|---|---|
| the.hosting Android list | H1 + 5 app H2s + bottom line | 0 | 24 |
| notecargo alternatives | H1 + 2 H2s (an app picker) | 0 | 13 |
| fastcompany.com best-no-ai-apps | blocks scripts, empty outline | | |
| havennotes.app (before) | H1, 7 app H3s, 7 switch-off H3s, 3 questions | 0 | 0 |

Our page was already the most complete. Gaps: no at-a-glance table, "notes apps" where searchers type
"note-taking apps", no Android answer (the #2 result is all Android), and weak answers to the two
switch-off questions that bring impressions (Goodnotes, Notion).

## What changed (PR on branch seo/no-ai-page-serp)

- Title, H1 and description say "note-taking apps"; the description names Android and Goodnotes.
- A table of the seven apps: runs on, price, encryption (from `docs/src/data/apps.ts`), and one line on
  which run on Android.
- Notion, re-checked on notion.com/help/notion-ai-faqs: the old line said only Enterprise owners could
  turn Notion AI off completely, which that page no longer says. Now: owners on any plan can turn off
  web search and skills and limit models and usage in Settings, then Notion AI; no single off switch
  and no member setting is named.
- Goodnotes, checked on goodnotes.com/pricing and Goodnotes' Enterprise license-key help page: no switch
  found for personal accounts; Enterprise IT can turn off cloud AI (AdvancedAI) and on-device tools
  (OnDeviceAI) separately through managed app configuration. Goodnotes' support centre and its
  Education AI FAQ answered 403, so they weren't read.
- Two questions: how to turn off Goodnotes AI, how to turn off Notion AI.
- dateModified and the sitemap lastmod 2026-12-16; CHECKED in apps.ts unchanged (other apps' facts were
  not re-checked).
