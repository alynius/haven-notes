// Runs with Node's own test runner: node --test scripts/lib/ (no dependencies).
import { describe, it } from "node:test";
import assert from "node:assert/strict";

const expect = (actual) => ({
  toBe: (expected) => assert.equal(actual, expected),
  toEqual: (expected) => assert.deepEqual(actual, expected),
  toThrow: (pattern) => assert.throws(actual, pattern instanceof RegExp ? pattern : undefined),
  not: { toBe: (expected) => assert.notEqual(actual, expected) },
});
import { answerMeans, changes, fingerprint, keyFrom, requestBody, sitemapUrls } from "./indexnow.mjs";

const page = (main, { title = "Compare", description = "How Haven compares.", head = "", after = "" } = {}) =>
  `<!doctype html><html><head><title>${title}</title>` +
  `<meta name="description" content="${description}"/>${head}</head>` +
  `<body><header>Haven</header><main id="main">${main}</main><footer>2026</footer>${after}</body></html>`;

describe("reading the sitemap", () => {
  it("lists the pages", () => {
    const xml =
      "<urlset><url><loc>https://havennotes.app</loc></url>" +
      "<url><loc>\n  https://havennotes.app/compare\n</loc></url></urlset>";
    expect(sitemapUrls(xml)).toEqual(["https://havennotes.app", "https://havennotes.app/compare"]);
  });

  it("leaves out a picture listed with its page", () => {
    const xml =
      "<url><loc>https://havennotes.app/compare</loc>" +
      "<image:image><image:loc>https://havennotes.app/compare.png</image:loc></image:image></url>";
    expect(sitemapUrls(xml)).toEqual(["https://havennotes.app/compare"]);
  });
});

describe("a page's fingerprint", () => {
  const base = fingerprint(page("<h1>Compare</h1><p>Cut each rafter 14 ft 5 9/16 in long.</p>"));

  it("is the same for the same words", () => {
    expect(fingerprint(page("<h1>Compare</h1><p>Cut each rafter 14 ft 5 9/16 in long.</p>"))).toBe(base);
  });

  it("changes when a number in the page changes", () => {
    expect(fingerprint(page("<h1>Compare</h1><p>Cut each rafter 14 ft 6 in long.</p>"))).not.toBe(base);
  });

  it("changes when the title or the description changes", () => {
    const main = "<h1>Compare</h1><p>Cut each rafter 14 ft 5 9/16 in long.</p>";
    expect(fingerprint(page(main, { title: "Rafter calculator" }))).not.toBe(base);
    expect(fingerprint(page(main, { description: "A new line." }))).not.toBe(base);
  });

  // Every build renames its script files, and React leaves markers between pieces of text.
  // Neither is a change a reader sees.
  it("does not change with a new build of the same words", () => {
    const rebuilt = page(
      '<h1 class="x9">Compare</h1><p>Cut each rafter <!-- -->14 ft 5 9/16 in<!-- --> long.</p>' +
        '<script src="/_next/static/chunks/b7f1.js"></script><style>.x9{color:red}</style>',
      {
        head: '<script src="/_next/static/chunks/a1c2.js"></script>',
        after: '<script>self.__next_f.push([1,"other"])</script>',
      },
    );
    expect(fingerprint(rebuilt)).toBe(base);
  });

  it("does not change with what is outside the page's own part", () => {
    const html = page("<h1>Compare</h1><p>Cut each rafter 14 ft 5 9/16 in long.</p>").replace("2026", "2027");
    expect(fingerprint(html)).toBe(base);
  });
});

describe("which pages to send", () => {
  const before = { "https://x.test/a": "1", "https://x.test/b": "2", "https://x.test/c": "3" };

  it("sends nothing when nothing changed", () => {
    expect(changes(before, { ...before })).toEqual({ changed: [], removed: [] });
  });

  it("sends a changed page and a new page", () => {
    const now = { ...before, "https://x.test/b": "2b", "https://x.test/d": "4" };
    expect(changes(before, now)).toEqual({ changed: ["https://x.test/b", "https://x.test/d"], removed: [] });
  });

  it("sends a page that is gone, so engines drop it", () => {
    const now = { "https://x.test/a": "1", "https://x.test/c": "3" };
    expect(changes(before, now)).toEqual({ changed: [], removed: ["https://x.test/b"] });
  });

  it("sends every page when there is no earlier run", () => {
    expect(changes(null, { "https://x.test/a": "1", "https://x.test/b": "2" })).toEqual({
      changed: ["https://x.test/a", "https://x.test/b"],
      removed: [],
    });
  });
});

describe("the key", () => {
  const key = "0123456789abcdef0123456789abcdef";

  it("is the name of the one 32-character .txt file in public/", () => {
    expect(keyFrom(["icon-192.png", `${key}.txt`, "social-card.png"])).toBe(key);
  });

  it("is refused when there is none, or more than one", () => {
    expect(() => keyFrom(["icon-192.png", "robots.txt"])).toThrow(/No IndexNow key file/);
    expect(() => keyFrom([`${key}.txt`, "ffffffffffffffffffffffffffffffff.txt"])).toThrow(/More than one/);
  });
});

describe("what is sent", () => {
  it("names the host, the key, where the key file is and the pages", () => {
    expect(requestBody("https://havennotes.app", "abc", ["https://havennotes.app/help"])).toEqual({
      host: "havennotes.app",
      key: "abc",
      keyLocation: "https://havennotes.app/abc.txt",
      urlList: ["https://havennotes.app/help"],
    });
  });
});

describe("IndexNow's answer", () => {
  it("is taken as sent for 200 and 202", () => {
    expect(answerMeans(200, "")).toBe("sent");
    expect(answerMeans(202, "")).toBe("sent");
  });

  it("is taken as wait when it is still checking the key, or asks us to slow down", () => {
    expect(answerMeans(429, "")).toBe("wait");
    expect(answerMeans(403, '{"errorCode":"SiteVerificationNotCompleted"}')).toBe("wait");
  });

  it("is a failure for anything else", () => {
    expect(answerMeans(403, '{"errorCode":"UserForbiddedToAccessSite"}')).toBe("failed");
    expect(answerMeans(422, "")).toBe("failed");
    expect(answerMeans(400, "")).toBe("failed");
  });
});
