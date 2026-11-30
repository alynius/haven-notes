#!/usr/bin/env node
/**
 * Tells IndexNow (Bing, and the engines that share its list: Yandex, Seznam, Naver and others) which
 * pages changed, after a production deploy. .github/workflows/indexnow.yml runs it once a day and on demand, from docs/.
 *
 * It reads the live sitemap, fingerprints what a reader sees on each page, and compares that with the
 * last run's fingerprints, kept in a small file between runs (the workflow caches it). Only new,
 * changed and removed pages are sent, as IndexNow asks: never the whole site on every deploy. With no
 * earlier file (the first run, or once the cache has expired) every page is sent once.
 *
 * The key is the name of the one 32-character .txt file in public/. It is public by design: the file
 * at the site's root is how IndexNow knows the sender owns the site.
 *
 * Usage: node scripts/indexnow.mjs [--dry-run [--record]] [--site URL] [--state FILE]
 *   --dry-run  lists what would be sent and sends nothing. --record still saves the fingerprints.
 *   --site     the site to read, https://havennotes.app unless given.
 *   --state    where the fingerprints are kept, .indexnow/state.json unless given.
 *
 * The rules (what counts as changed, what an answer means) are in scripts/lib/indexnow.mjs, with tests.
 */
import { mkdir, readdir, readFile, writeFile } from "node:fs/promises";
import { dirname } from "node:path";
import { answerMeans, changes, fingerprint, keyFrom, requestBody, sitemapUrls } from "./lib/indexnow.mjs";

const args = process.argv.slice(2);
const option = (name, fallback) => {
  const i = args.indexOf(name);
  return i >= 0 && args[i + 1] ? args[i + 1] : fallback;
};
const SITE = option("--site", "https://havennotes.app").replace(/\/$/, "");
const STATE = option("--state", ".indexnow/state.json");
const DRY_RUN = args.includes("--dry-run");
const RECORD = !DRY_RUN || args.includes("--record");
const ENDPOINT = "https://api.indexnow.org/indexnow";

const KEY = keyFrom(await readdir("public"));
const KEY_LOCATION = `${SITE}/${KEY}.txt`;

const sleep = (ms) => new Promise((resolve) => setTimeout(resolve, ms));

/** A page's text, or null when it is not there. Tries again on a failure that might pass. */
async function fetchText(url, tries = 4) {
  for (let attempt = 1; ; attempt++) {
    try {
      const res = await fetch(url, { headers: { "user-agent": "havennotes-indexnow" } });
      if (res.ok) return await res.text();
      if (res.status === 404) return null;
      throw new Error(`HTTP ${res.status}`);
    } catch (error) {
      if (attempt >= tries) throw new Error(`${url}: ${error.message}`);
      await sleep(1500 * attempt);
    }
  }
}

// IndexNow checks the key file on the site itself, so it has to be live before anything is sent.
for (let attempt = 1; ; attempt++) {
  const live = await fetchText(KEY_LOCATION);
  if (live?.trim() === KEY) break;
  if (DRY_RUN) {
    console.log(`(The key file is not live at ${KEY_LOCATION} yet. A real run would wait for it.)`);
    break;
  }
  if (attempt >= 12) throw new Error(`${KEY_LOCATION} does not hold the key yet. Is the deployment live?`);
  await sleep(10_000);
}

const sitemap = await fetchText(`${SITE}/sitemap.xml`);
if (!sitemap) throw new Error("No sitemap.");
const urls = sitemapUrls(sitemap);
if (urls.length === 0) throw new Error("The sitemap lists no pages.");

const current = {};
for (const url of urls) {
  const html = await fetchText(url);
  if (html) current[url] = fingerprint(html);
}

let previous = null;
try {
  previous = JSON.parse(await readFile(STATE, "utf8")).pages ?? null;
} catch {
  previous = null;
}
const { changed, removed } = changes(previous, current);
const toSend = [...changed, ...removed];

console.log(
  `${urls.length} pages in the sitemap: ` +
    (previous ? `${changed.length} new or changed, ${removed.length} removed.` : "no earlier run, so every page is sent."),
);
for (const url of toSend) console.log(`  ${url}`);

let wait = false;
if (toSend.length && !DRY_RUN) {
  const res = await fetch(ENDPOINT, {
    method: "POST",
    headers: { "content-type": "application/json; charset=utf-8" },
    body: JSON.stringify(requestBody(SITE, KEY, toSend)),
  });
  const body = await res.text();
  const meaning = answerMeans(res.status, body);
  if (meaning === "sent") {
    console.log(`IndexNow: ${res.status} for ${toSend.length} pages.`);
  } else if (meaning === "wait") {
    // Not a fault here. The old fingerprints are kept, so the same pages go again on the next run.
    wait = true;
    console.log(`::warning::IndexNow asked us to wait (${res.status}): ${body}.`);
    console.log("These pages go again on the next run.");
  } else {
    throw new Error(`IndexNow answered ${res.status}: ${body}`);
  }
}

if (RECORD && !wait) {
  await mkdir(dirname(STATE), { recursive: true });
  await writeFile(STATE, JSON.stringify({ site: SITE, checked: new Date().toISOString(), pages: current }, null, 2));
}
