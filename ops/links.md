# Haven Notes: links

A written plan for earning links that fits the project. Referring domains recorded monthly. No bought links, swaps or spam. Shipyard step: Links.

Written 30 Nov 2026. Claude drafts entries and pull requests. The owner creates accounts, submits listings and sends any email.

## Baseline (29 to 30 Nov 2026)

| Measure | Value | How |
|---|---|---|
| Referring domains, full count | **Not counted** | The connected Ahrefs account is on the Free plan ("Free, billed monthly", read 29 Nov 2026). `site-explorer-referring-domains`, `site-explorer-backlinks-stats`, `site-explorer-domain-rating` and `batch-analysis` each returned "Insufficient plan". |
| Referring domains, known | 1: apps.apple.com | The App Store listing links to havennotes.app/terms and /privacy. A web search for "havennotes.app" (30 Nov 2026) found no other site linking to it. This is a floor, not a count. |
| Domain Rating (Ahrefs, 0 to 100) | **0** | Ahrefs free DR endpoint, 29 Nov 2026 |

Small competitors, same day and same free DR endpoint:

| Site | Domain Rating |
|---|---|
| standardnotes.com | 72 |
| notesnook.com | 58 |
| getupnote.com | 54 |

Their referring-domain lists could not be pulled on the Free plan. The targets below come from web searches for pages that list them (30 Nov 2026) instead.

### How to get a real count from next month

Pick one, both free. Both need the owner, because they mean signing up or granting access:

1. **Ahrefs Webmaster Tools** (free for sites you verify): verify havennotes.app with a DNS record or an HTML file. It then shows referring domains and backlinks for the site, and the existing API key may be able to read them.
2. **Search Console › Links › Top linking sites.** The property exists but the audit account can't read it. Either give that account read access, or read the number each month and write it below.

Bing Webmaster Tools also shows backlinks once it is set up (not set up yet).

## The plan, by kind

Haven belongs on a list only if it meets the list's own rules. Every entry tells the truth about what Haven doesn't do.

### 1. Directories and best-of lists Haven honestly belongs on

Do these the week of 4 Jan 2027, once 1.2 is live. Full table with free or paid in `ops/launch-kit.md`.

| Target | URL | Why it fits | Who |
|---|---|---|---|
| AlternativeTo, Haven's own page | https://alternativeto.net/ | Haven replaces Bear, Obsidian, Apple Notes and Notesnook for some people. Notesnook's page lists 432 alternatives (read 30 Nov 2026) | Owner creates the account, Claude drafts |
| AlternativeTo "No AI" feature | https://alternativeto.net/feature/no-ai/ | Haven has no AI | Same entry |
| AlternativeTo "Encrypted notes" feature | https://alternativeto.net/feature/encrypted-notes/ | Pro encrypts before sync | Same entry |
| MacUpdate | https://www.macupdate.com/help/submit-app | Mac app, free listing | Owner |
| Indie App Catalog | https://indieappcatalog.com/ | Indie Apple app | Owner |
| MacBase | https://macbase.app/ | Mac app, free listing | Owner |
| MacNative | https://macnative.io/ | Native SwiftUI app | Owner |
| Toolfinder, best Markdown note-taking apps | https://toolfinder.co/best/markdown-notetaking-apps | Lists Bear and other Markdown apps (2026). Submission route not checked | Claude checks, owner submits |
| SourceForge, Markdown editors for iPhone | https://sourceforge.net/software/markdown-editors/iphone/ | Comparison list (October 2026). Vendor listing terms not checked | Claude checks first |
| Product Hunt | https://www.producthunt.com/ | Launch, 26 Jan 2027 | Owner |

Skipped on purpose: Mac App Index and NativeShelf (their free tiers want a badge and a followed link back, which is a swap), Setapp (not a fit), Privacy Guides (its minimum criteria say "Clients must be open source", https://www.privacyguides.org/en/notebooks/, read 30 Nov 2026).

### 2. Resource pages (curated lists on GitHub)

| Target | URL | Rule that matters | When |
|---|---|---|---|
| Awesome Mac | https://github.com/jaywcjlove/awesome-mac | Pull request; large backlog | January 2027, Claude drafts the PR, owner opens it |
| awesome-markdown-editors | https://github.com/mundimark/awesome-markdown-editors | Closed-source apps go on COMMERCIAL.md; new entries first to UPCOMING.md | January 2027 |
| awesome-privacy | https://github.com/Lissy93/awesome-privacy | Source "should" be open; closed source needs a reason and goes under Notable Mentions; repo and first stable release older than 4 months; disclose affiliation | The sync server, 4 months after it is public. The app itself is a weak fit |
| awesome-selfhosted | https://github.com/awesome-selfhosted/awesome-selfhosted | Rules not checked yet | After the sync server is public |

### 3. Something others would cite

Pages worth linking to because they save someone work. Each has a method, a date and sources, and goes on the refresh schedule in the site's `ops/refresh.json`.

1. **"Which notes apps have AI built in", a dated table.** Notion, Evernote, Bear, Obsidian, Apple Notes, Craft, UpNote, Standard Notes, Notesnook, Joplin: what AI each has, on by default or not, and the source for each cell. The ASO research already found that Notion, Evernote and Noteshelf put "AI" in their store name or subtitle (`research/2026-11-30-aso.md`, 29 Nov 2026). It extends `/compare/`, re-checked monthly. Writers covering AI-free software can cite it: Fast Company's "best no-AI apps" (https://www.fastcompany.com/91532506/best-no-ai-apps, could not be read, 403 on 30 Nov 2026) and TechRadar's writer list of AI-free tools (https://techradar.com/computing/websites-apps/im-a-writer-who-wont-use-generative-ai-here-are-7-ai-free-tools-that-actually-support-real-writing) show the topic gets coverage.
2. **"Leaving Notion: what survives a Markdown export".** A tested guide with a sample workspace: what comes out as Markdown, what breaks (databases, embeds), and how to bring it into Haven, Bear or Obsidian. Useful even to people who don't pick Haven.
3. **The sync server repository and its setup guide**, once public. Self-hosting lists and forums link to repos, not to app pages.

Claude writes 1 and 2 in February 2027, after 1.2 and the launch. Both are high priority in the keyword page map (`research/2026-11-30-keywords/keyword-page-map.csv`, 30 Nov 2026): 1 is `/no-ai-notes-app/` ("notes app without ai"), 2 is `/guides/notion-to-markdown/` ("export notion to markdown").

### 4. Communities

Answer questions where Haven is a real answer, say you made it, and don't paste the same link everywhere. A helpful answer earns more than a link drop.

| Place | Fit | Rule status |
|---|---|---|
| r/apple (Sunday developer posts), r/iosapps, r/macapps | Launch posts, then answers | Secondhand, see `ops/launch-kit.md`. Owner reads the sidebar first |
| Hacker News | Show HN once; later only real answers | https://news.ycombinator.com/showhn.html |
| Mac Power Users forum | Mac and iOS power users | It has a thread on advertising software (https://talk.macpowerusers.com/t/advertising-software-in-the-mpu-forum/44348). Owner reads it first |
| Zettelkasten forum (https://forum.zettelkasten.de/) | Linked-notes crowd | Rules not checked |
| r/selfhosted | Only about the server, once public | Thread Otter: no clear position, which is not permission (October 2026) |

### 5. Press (optional, owner decides)

One short, personal email each, only with something new to say (1.2 export, the AI table, the open-source server). Targets that covered the topic in 2026: Six Colors on Apple Notes and Markdown (https://sixcolors.com/post/2026/10/why-notes-will-never-let-us-edit-markdown/, October 2026), the two AI-free lists above. Claude drafts, the owner sends.

## What we never do

- Buy links, sponsored posts or "featured" spots that come with a link.
- Swap links, including badge-for-listing deals.
- Comment spam, forum signature links, or posting the same text in many places.
- Write guest posts just to get a link.
- Ask anyone to upvote.

## Monthly log

Recorded on the monthly review day (`ops/improve.md`). "Referring domains" uses one source every month so the numbers compare; note the source.

| Date | Referring domains | Source | DR (Ahrefs free) | New links this month | Lost | Notes |
|---|---|---|---|---|---|---|
| 29 Nov 2026 | Not counted (1 known: apps.apple.com) | Ahrefs Free plan refused; web search | 0 | None | None | Baseline. Competitor DR: Standard Notes 72, Notesnook 58, UpNote 54 |
| 4 Jan 2027 | | | | | | |
| 1 Feb 2027 | | | | | | After directories and launch |
| 1 Mar 2027 | | | | | | |
| 5 Apr 2027 | | | | | | Feeds the 10 Apr keep-or-kill review |

## Sources

- Ahrefs API (subscription info, free DR), 29 Nov 2026.
- Web searches run 30 Nov 2026 for "havennotes.app", encrypted and Markdown notes app lists, and directory guides.
- saascity.io, "Best directories for Mac apps 2026", 14 Nov 2026: https://saascity.io/blog/best-directories-mac-apps-2026
- Privacy Guides notebooks criteria, read 30 Nov 2026: https://www.privacyguides.org/en/notebooks/
- awesome-privacy CONTRIBUTING, read 30 Nov 2026: https://github.com/Lissy93/awesome-privacy/blob/main/.github/CONTRIBUTING.md
- awesome-markdown-editors README, read 30 Nov 2026.
- AlternativeTo, Notesnook page, read 30 Nov 2026: https://alternativeto.net/software/notesnook/about/
