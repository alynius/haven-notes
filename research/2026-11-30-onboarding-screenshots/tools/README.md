# Scripts used for this study

Python 3 with Pillow, plus one Swift file. Run Python with `python3 -I` from a scratch folder, and keep downloaded pages outside the repo.

1. `collect.py <raw dir> <assets dir> <notes dir>` fetches each app's Lookup result and App Store page (US) into `<raw dir>`, saves the iPhone frames in page order at 600 px wide, the iPad frames at 500 px, the first three frames of each search neighbour, and writes `notes/listings.json`. Edit `APPS` and `NEIGHBORS` at the top for other apps. It backs off when Apple rate-limits (HTTP 429).
2. `compare_lookup.py <assets dir> [--prune]` compares Lookup frames that aren't in the page set with the page frames (a difference hash) and, with `--prune`, deletes the ones that are the same picture. The output for this study is `notes/lookup-vs-page.txt`; the remaining 5.5-inch frames were deleted by hand afterwards.
3. `ocr.swift`: build with `swiftc -O ocr.swift -o <scratch>/ocr`, then `<scratch>/ocr assets/*/[0-9][0-9].jpg assets/search-neighbors/*.jpg > notes/ocr.jsonl`. Apple's Vision OCR, one JSON line per frame. It reads "AI" as "Al".
4. `make_sheets.py <assets dir> <listings.json>` builds `assets/<app>-set.jpg` per app, `assets/haven-repo-set.jpg` from `assets/haven/repo/`, and `assets/ipad-first-frames.jpg`.
5. `search_row.py <listings.json> <assets dir> <icon cache> "<keyword>" <out.jpg> <slug,...,haven>` mocks the search-results view: icon, name, subtitle, rating and the first three frames, with Haven outlined last. Get the slugs in rank order from `https://itunes.apple.com/search?term=<keyword>&country=us&entity=software&limit=25`. To check a new Haven set, replace `assets/haven/01.jpg` to `03.jpg` (keep the live ones elsewhere) and rerun.
6. `haven_first_run.py <repo root> <out.jpg>` draws the first-run schematic from `OnboardingView.swift`; the paywall and welcome-note strings in it are copied from `SubscriptionView.swift` and `HavenApp.swift`, so update them if those files change.
