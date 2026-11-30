// The rules behind scripts/indexnow.mjs, kept apart from the network so they can be tested: which
// addresses a sitemap lists, when a page counts as changed, and what IndexNow's answer means.
import { createHash } from "node:crypto";

/** The pages a sitemap lists. A picture listed with its page (<image:loc>) is not a page. */
export function sitemapUrls(xml) {
  return [...xml.matchAll(/<loc>\s*([^<\s]+)\s*<\/loc>/g)].map((m) => m[1]);
}

/**
 * A short fingerprint of what a reader sees: the title, the description and the words inside <main>.
 * A new build renames its script files and moves React's markers about; neither changes it.
 */
export function fingerprint(html) {
  const title = html.match(/<title>([\s\S]*?)<\/title>/)?.[1] ?? "";
  const description = html.match(/<meta name="description" content="([^"]*)"/)?.[1] ?? "";
  const main = html.match(/<main[\s\S]*<\/main>/)?.[0] ?? html;
  const words = main
    .replace(/<script[\s\S]*?<\/script>/g, " ")
    .replace(/<style[\s\S]*?<\/style>/g, " ")
    // Every tag, and React's <!-- --> markers with them, becomes a space.
    .replace(/<[^>]+>/g, " ")
    .replace(/\s+/g, " ")
    .trim();
  return createHash("sha256").update(`${title}\n${description}\n${words}`).digest("hex").slice(0, 20);
}

/**
 * The pages to send. `previous` and `current` map each address to its fingerprint; with no earlier
 * run (`previous` is null) every page is new. A page that is gone is sent too, so engines drop it.
 */
export function changes(previous, current) {
  const changed = Object.keys(current).filter((url) => previous?.[url] !== current[url]);
  const removed = previous ? Object.keys(previous).filter((url) => !(url in current)) : [];
  return { changed, removed };
}

/** The key: the name of the one 32-character .txt file in public/, which the site serves at its root. */
export function keyFrom(fileNames) {
  const found = fileNames.filter((name) => /^[0-9a-f]{32}\.txt$/.test(name));
  if (found.length === 0) throw new Error("No IndexNow key file (32 hex characters, .txt) in public/.");
  if (found.length > 1) throw new Error(`More than one IndexNow key file in public/: ${found.join(", ")}.`);
  return found[0].slice(0, -4);
}

/** What is posted to IndexNow. */
export function requestBody(site, key, urls) {
  return { host: new URL(site).host, key, keyLocation: `${site}/${key}.txt`, urlList: urls };
}

/**
 * What IndexNow's answer means. "sent": it has the pages (202 means it is still checking the key).
 * "wait": not our fault, send the same pages next time. "failed": something here is wrong.
 */
export function answerMeans(status, body) {
  if (status === 200 || status === 202) return "sent";
  if (status === 429 || (status === 403 && body.includes("SiteVerificationNotCompleted"))) return "wait";
  return "failed";
}
