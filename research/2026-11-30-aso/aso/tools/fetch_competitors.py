"""Name, subtitle, ratings, price for named competitors (US).
Name and ratings come from the iTunes Search API. The subtitle is not in the API,
so it is read from the apps.apple.com product page (the <p class="subtitle"> element). Run: python3 -I fetch_competitors.py ../competitors.csv"""
import csv, json, re, sys, time, urllib.parse, urllib.request

QUERIES = ["Bear", "Obsidian", "Notion", "UpNote", "Craft", "Standard Notes", "Simplenote",
           "Joplin", "NotePlan", "Drafts", "Notesnook", "Logseq", "Evernote", "Microsoft OneNote",
           "Google Keep", "Ulysses", "Agenda", "Day One", "Reflect", "Anytype", "Capacities",
           "iA Writer", "Noteshelf", "Apple Notes"]
HDR = {"User-Agent": "haven-aso-research/1.0"}

def get(url):
    for a in range(4):
        try:
            return urllib.request.urlopen(urllib.request.Request(url, headers=HDR), timeout=30).read().decode("utf-8", "replace")
        except Exception as e:
            sys.stderr.write(f"retry {url[:80]}: {e}\n"); time.sleep(5 * (a + 1))
    return ""

rows = []
for q in QUERIES:
    raw = get("https://itunes.apple.com/search?" + urllib.parse.urlencode({"term": q, "country": "us", "entity": "software", "limit": 5}))
    time.sleep(1.0)
    try:
        res = json.loads(raw)["results"]
    except Exception:
        rows.append([q, "", "", "", "", "", ""]); continue
    # pick first result whose name starts with the query word, else first
    pick = next((r for r in res if r["trackName"].lower().startswith(q.lower())), res[0] if res else None)
    if not pick:
        rows.append([q, "", "", "", "", "", ""]); continue
    page = get(pick["trackViewUrl"].split("?")[0])
    time.sleep(1.0)
    m2 = re.search(r'<p class="subtitle[^>]*>([^<]*)</p>', page)
    sub = m2.group(1) if m2 else ""
    rows.append([q, pick["trackId"], pick["trackName"], sub, pick.get("userRatingCount", 0), pick.get("price", ""), pick.get("primaryGenreName", "")])
    print(rows[-1], flush=True)
with open(sys.argv[1], "w", newline="") as f:
    w = csv.writer(f)
    w.writerow(["query", "track_id", "store_name", "subtitle", "ratings_count", "price", "genre"])
    w.writerows(rows)
