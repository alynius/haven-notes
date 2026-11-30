"""Rank Haven in iTunes Search API results for each term (US storefront).
Run: python3 -I fetch_search.py terms.txt ../keyword-competition.csv
About 1 request per second. Standard library only."""
import csv, json, sys, time, urllib.parse, urllib.request, datetime

HAVEN = 6761369750
terms = [t.strip() for t in open(sys.argv[1]) if t.strip()]
out = sys.argv[2]
rows = []
for t in terms:
    url = ("https://itunes.apple.com/search?" + urllib.parse.urlencode(
        {"term": t, "country": "us", "entity": "software", "limit": 200}))
    data = None
    for attempt in range(4):
        try:
            req = urllib.request.Request(url, headers={"User-Agent": "haven-aso-research/1.0"})
            data = json.load(urllib.request.urlopen(req, timeout=30))
            break
        except Exception as e:
            sys.stderr.write(f"retry {t}: {e}\n")
            time.sleep(5 * (attempt + 1))
    if data is None:
        rows.append([t, "ERROR", "", "", "", "", ""]); continue
    res = data.get("results", [])
    rank = next((i + 1 for i, r in enumerate(res) if r.get("trackId") == HAVEN), None)
    counts = [r.get("userRatingCount", 0) or 0 for r in res[:10]]
    counts_s = sorted(counts)
    median = counts_s[len(counts_s) // 2] if counts_s else ""
    top10 = " | ".join(f"{r.get('trackName','?')} ({r.get('userRatingCount',0) or 0})" for r in res[:10])
    rows.append([t, rank if rank else ">200", len(res), median, min(counts) if counts else "", max(counts) if counts else "", top10])
    print(t, rows[-1][1], len(res), flush=True)
    time.sleep(1.0)
with open(out, "w", newline="") as f:
    w = csv.writer(f)
    w.writerow(["term", "haven_rank", "n_results", "top10_median_ratings", "top10_min_ratings", "top10_max_ratings", "top10_apps_with_ratings"])
    w.writerows(rows)
print("fetched", datetime.datetime.now(datetime.timezone.utc).isoformat())
