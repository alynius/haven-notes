# Haven Notes keyword research, 2026-11-30

## Short version

The SEO data tool was connected but refused every keyword call ("Insufficient plan"). So this universe has **no search volumes and no difficulty scores**. Those columns are blank on purpose. Nothing was invented.

What we have: 369 real phrases from Google autocomplete, grouped into 20 clusters, plus a page map based on fit and judgement. Rank and volume checks need the SEO tool on a paid plan, or Search Console data after the new pages go live.

## Method

1. Checked the SEO tool plan. Tried overview, matching terms, search suggestions, volume by country and SERP overview. All returned "Insufficient plan". Usage stayed at 0 units.
2. Checked Search Console. havennotes.app is not a property there, so there is no own-site query data.
3. Pulled Google autocomplete (US, English) for about 155 seed phrases, each with a to z suffixes. That gave about 8,200 raw suggestions.
4. Filtered by topic words, removed off-topic and spammy ones (SEO backlink phrases, Minecraft crafting, and so on), sorted into clusters by rules, dropped near duplicates, and capped each cluster so no single theme floods the list.
5. Set intent by rule from the wording. Some intents are rough.
6. Wrote markets.md from App Store rating counts, because volume by country was not available.

Google blocked autocomplete after the first run (rate limit). Non-US autocomplete was not collected. I did not try to get around the block.

## Sources and dates (all fetched 2026-11-30)

- Google autocomplete, suggestqueries.google.com, US English.
- iTunes Search API, 20 storefronts, for competitor rating counts.
- Existing Haven market and business research (March 2026).
- SEO tool: no usable data.

## Clusters (phrase counts; volume not available)

| Cluster | Phrases |
|---|---|
| vs-comparisons | 42 |
| encrypted-private-notes | 34 |
| notion-import-export | 27 |
| alt-other-notes-apps | 24 |
| self-hosted-sync | 24 |
| markdown-notes-app | 21 |
| alt-obsidian | 19 |
| apple-notes-markdown-howto | 18 |
| best-notes-app-general | 17 |
| offline-notes-app | 17 |
| daily-notes-journal | 16 |
| wiki-links-backlinks | 15 |
| zettelkasten-second-brain | 15 |
| no-ai-notes | 14 |
| no-subscription-pricing | 14 |
| alt-apple-notes | 12 |
| knowledge-graph-notes | 11 |
| alt-notion | 9 |
| alt-bear | 8 |
| voice-dictation (not offered) | 6 |
| widget-lock-screen | 6 |

Voice and dictation phrases are kept only as a record. Haven removed voice dictation in 1.1.1, so no page targets them.

## Weak demand signal

Without volumes, one rough signal is how many suggestions Google offered for a seed. "notion alternative" gave 205, "obsidian alternative" 180, "notion to obsidian" 178, "simple notes app" 105, "daily notes app" 97, "encrypted notes app" 54, and "notes app without ai" 15. This shows breadth of interest, not volume. Treat it as a hint only.

## Top 10 opportunities (ranked by fit and likely competition, not by volume)

1. **Notion import guide**: export Notion to markdown. Haven has Notion import, and people searching this are mid-switch. Low brand competition, high intent.
2. **Obsidian alternative for iPhone**: broad interest, and Haven's pitch (simple, no plugins, own-server sync) is honest here.
3. **Notion alternative that works offline**: Notion offline is a known pain point in the earlier research.
4. **Notes app without AI**: matches the positioning exactly. Small phrase set, few good answers.
5. **Apple Notes alternative for iPhone**: large audience, and Apple Notes has no real wiki links or graph.
6. **Apple Notes to markdown**: many how-to phrases. Haven can show a real export path.
7. **Self-hosted notes sync**: small but a perfect fit for Haven Pro.
8. **Private markdown notes app for iPhone** (home page): the money phrase, mostly a title and copy job.
9. **Wikilinks and backlinks on iPhone**: informational, a feature few mobile apps do well.
10. **Bear notes alternative**: smaller than the others, but buyers are close to paying.

Competition is probably high for 2, 3 and 5 (large sites with review lists). Check difficulty before writing.

## What the page map changes

- Keeps all 8 existing pages. Home gets a clearer primary phrase. /compare/ becomes the hub for new alternative pages.
- Proposes 13 new pages: 4 alternative pages, a Notion import guide, an Apple Notes export guide, a no-AI page, and 6 short guides (encryption, self-hosted sync, wiki links, Zettelkasten, daily notes, knowledge graph). Daily notes and knowledge graph are the lowest priority.
- Does not propose "x vs y" pages for pairs that do not include Haven (for example Obsidian vs Notion). Haven cannot answer those honestly. The 42 vs phrases are used as language for /compare/ only.
- Does not propose Android or Windows pages. Haven is iOS and macOS only.

## Gaps and next steps

- No volume, difficulty or country data. Re-run the volume and difficulty pull when the SEO plan allows it, then rank the proposed pages.
- Only US English autocomplete.
- Intents and clusters are rule-based; spot check before publishing.
- Page priorities are judgement and should be revised once volumes exist.
