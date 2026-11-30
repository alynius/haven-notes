# IndexNow

Built 29 November 2026 for the Shipyard step IndexNow, on the pattern of Roof & Septic's (`roof-septic-calc/scripts/indexnow.mjs`).

IndexNow tells Bing and the engines that share its list (Yandex, Seznam, Naver and others) that a page changed, so they recrawl it within days instead of weeks. Google doesn't use it; the sitemap covers Google.

## What runs

- **The key:** `docs/public/<32 hex characters>.txt`, served at `https://havennotes.app/<key>.txt`. Its name is the key. It is public by design.
- **The script:** `docs/scripts/indexnow.mjs`. It reads the live sitemap, fingerprints what a reader sees on each page (title, description, the words inside `<main>`), compares that with the last run and sends only new, changed and removed pages. With no earlier run it sends every page once. The rules are in `docs/scripts/lib/indexnow.mjs`, with 17 tests (`node --test scripts/lib/indexnow.test.mjs`, from `docs/`).
- **The schedule:** `.github/workflows/indexnow.yml`, once a day at 06:17 UTC and on demand (GitHub, Actions, IndexNow, Run workflow). The site is deployed from the CLI, so there is no deploy event to wait for; a day with no change sends nothing. The last run's fingerprints are kept in the Actions cache.
- **The key has to be live first.** Until a deploy puts the key file on havennotes.app, the script waits two minutes for it and then fails the run. The first deploy after this change fixes that.

## How to check it's working

1. After the next deploy: `curl -s https://havennotes.app/<key>.txt` prints the key.
2. Run the workflow by hand. Its log lists the pages sent and IndexNow's answer (200 or 202 means accepted).
3. A week later, Bing Webmaster Tools, IndexNow shows the URLs received (needs the Bing step: the site imported into Bing Webmaster Tools).

## Run it yourself

From `docs/`: `node scripts/indexnow.mjs --dry-run` lists what would be sent and sends nothing.
