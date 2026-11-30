"""App Store search suggestions (MZSearchHints) for each term, US storefront.
Proxy for demand: a term that Apple autocompletes is searched often. Position in the
list is Apple's ordering. No volume numbers exist here.
Run: python3 -I fetch_hints.py terms.txt ../search-hints.csv"""
import csv, sys, time, urllib.parse, urllib.request, plistlib

terms = [t.strip() for t in open(sys.argv[1]) if t.strip()]
rows = []
for t in terms:
    url = ("https://search.itunes.apple.com/WebObjects/MZSearchHints.woa/wa/hints?"
           + urllib.parse.urlencode({"clientApplication": "Software", "term": t}))
    req = urllib.request.Request(url, headers={"User-Agent": "AppStore/3.0 iOS/17.0",
                                               "X-Apple-Store-Front": "143441-1,29"})
    try:
        raw = urllib.request.urlopen(req, timeout=30).read()
        d = plistlib.loads(raw)
        hints = [h.get("term", "") for h in d.get("hints", [])]
    except Exception as e:
        hints = []
        sys.stderr.write(f"{t}: {e}\n")
    rows.append([t, len(hints), " | ".join(hints)])
    print(t, len(hints), flush=True)
    time.sleep(1.0)
with open(sys.argv[2], "w", newline="") as f:
    w = csv.writer(f)
    w.writerow(["term", "n_suggestions", "suggestions_in_order"])
    w.writerows(rows)
