"""Collect App Store listing facts and screenshots for the apps studied.

Usage: python3 -I collect.py <raw dir for pages> <assets dir> <notes dir>

For each app it saves:
  - the iTunes Lookup result (US) and the App Store web page (US) into <raw dir>
  - the iPhone frames in page order at 600 px wide: assets/<slug>/NN.jpg
  - the iPad frames in page order at 500 px wide: assets/<slug>/ipad/NN.jpg
  - Lookup frames that are not in the page set: assets/<slug>/lookup-only/NN.jpg
  - one record per app in notes/listings.json
Search neighbours get only their first three iPhone frames, in assets/search-neighbors/.
"""
import json, os, re, sys, time, urllib.error, urllib.request

RAW, ASSETS, NOTES = sys.argv[1], sys.argv[2], sys.argv[3]
UA = ("Mozilla/5.0 (Macintosh; Intel Mac OS X 14_0) AppleWebKit/605.1.15 "
      "(KHTML, like Gecko) Version/17.0 Safari/605.1.15")

APPS = {  # slug: (id, group)
    'haven': ('6761369750', 'haven'),
    'apple-notes': ('1110145109', 'competitor'),
    'obsidian': ('1557175442', 'competitor'),
    'bear': ('1016366447', 'competitor'),
    'standard-notes': ('1285392450', 'competitor'),
    'notesnook': ('1544027013', 'competitor'),
    'simplenote': ('289429962', 'competitor'),
    'upnote': ('1389634515', 'competitor'),
    'joplin': ('1315599797', 'competitor'),
    'noteplan': ('1505432629', 'competitor'),
    'craft': ('1487937127', 'competitor'),
    'drafts': ('1236254471', 'competitor'),
    'things': ('904237743', 'best-in-class'),
    'day-one': ('1044867788', 'best-in-class'),
    'flighty': ('1358823008', 'best-in-class'),
}
NEIGHBORS = {  # first three frames only, for the search rows
    'notedown': '6785522355', 'notelane': '6761887912', 'notion': '1232780281',
    'zennotes': '6791751575', 'ember': '6761983097', 'minimal': '1442727443',
    'secure-notepad': '711178888', 'blinkink': '6771880110', 'locked-notes': '1596300698',
    'diary-with-password': '1252208166', 'n-otes': '596895960', 'plainsight': '6762402258',
}


def get(url, binary=False):
    req = urllib.request.Request(url, headers={'User-Agent': UA})
    for attempt in range(6):
        try:
            with urllib.request.urlopen(req, timeout=60) as r:
                data = r.read()
            break
        except urllib.error.HTTPError as e:
            if e.code != 429 or attempt == 5:
                raise
            time.sleep(20 * (attempt + 1))  # rate limited: back off
    time.sleep(0.3 if binary else 3)
    return data if binary else data.decode('utf-8')


def save_image(url, path):
    if os.path.exists(path) and os.path.getsize(path) > 0:
        return
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, 'wb') as f:
        f.write(get(url, binary=True))


def sized(template, w, h, width):
    height = round(width * h / w)
    return (template.replace('{w}', str(width)).replace('{h}', str(height))
            .replace('{c}', 'bb').replace('{f}', 'jpg'))


def stem(url):
    """Image path without the size suffix, to compare Lookup and page URLs."""
    return url.split('/{w}')[0] if '{w}' in url else url.rsplit('/', 1)[0]


def page_data(app_id):
    path = os.path.join(RAW, f'page_{app_id}.html')
    if not os.path.exists(path):
        html = get(f'https://apps.apple.com/us/app/id{app_id}')
        open(path, 'w', encoding='utf-8').write(html)
    html = open(path, encoding='utf-8').read()
    m = re.search(r'<script type="application/json" id="serialized-server-data">(.*?)</script>', html, re.S)
    return json.loads(m.group(1))['data'][0]['data'] if m else None


def lookup(app_id):
    path = os.path.join(RAW, f'lookup_{app_id}.json')
    if not os.path.exists(path):
        open(path, 'w').write(get(f'https://itunes.apple.com/lookup?id={app_id}&country=us'))
    res = json.load(open(path))['results']
    return res[0] if res else None


def media(shelf):
    out = []
    for it in (shelf or {}).get('items', []):
        if it.get('screenshot'):
            s = it['screenshot']
            out.append({'type': 'screenshot', 'template': s['template'], 'w': s['width'], 'h': s['height']})
        if it.get('video'):
            v = it['video']
            p = v.get('preview') or {}
            out.append({'type': 'video', 'poster': p.get('template'), 'w': p.get('width'), 'h': p.get('height')})
    return out


def info_block(sm):
    info = {}
    for it in (sm.get('information') or {}).get('items', []):
        texts = []
        for sub in it.get('items', []):
            k = sub.get('$kind')
            if k == 'linkableText':
                texts.append(sub['linkableText']['styledText']['rawText'])
            elif k == 'textPair':
                texts.append(f"{sub.get('leadingText')} = {sub.get('trailingText')}")
            elif k == 'textEncapsulation':
                texts.append(sub.get('text'))
        info[it.get('title')] = {'summary': it.get('summary'), 'items': texts}
    return info


def privacy(sm):
    out = []
    for it in (sm.get('privacyTypes') or {}).get('items', []):
        out.append({'title': it.get('title'), 'categories': [c.get('title') for c in it.get('categories', [])]})
    return out


def find_keys(o, pat, acc, path=''):
    if isinstance(o, dict):
        for k, v in o.items():
            if re.search(pat, k, re.I):
                acc.append(path + '/' + k)
            find_keys(v, pat, acc, path + '/' + k)
    elif isinstance(o, list):
        for i, v in enumerate(o[:50]):
            find_keys(v, pat, acc, path + f'[{i}]')
    return acc


listings = {}
for slug, (app_id, group) in {**APPS, **{k: (v, 'neighbor') for k, v in NEIGHBORS.items()}}.items():
    lk = lookup(app_id)
    data = page_data(app_id)
    sm = (data or {}).get('shelfMapping', {})
    phone = media(sm.get('product_media_phone_'))
    pad = media(sm.get('product_media_pad_'))
    mac = media(sm.get('product_media_mac_'))
    rec = {
        'slug': slug, 'id': app_id, 'group': group,
        'subtitle': ((data or {}).get('lockup') or {}).get('subtitle'),
        'privacy': privacy(sm), 'information': info_block(sm),
        'editors_choice': bool(sm.get('editorsChoiceProductReviews')),
        'featured_in': [i.get('title') for i in (sm.get('featuredIn') or {}).get('items', [])],
        'phone_media_count': {'screenshots': sum(m['type'] == 'screenshot' for m in phone),
                              'videos': sum(m['type'] == 'video' for m in phone)},
        'pad_count': sum(m['type'] == 'screenshot' for m in pad),
        'mac_count': sum(m['type'] == 'screenshot' for m in mac),
        'phone_dims': sorted({f"{m['w']}x{m['h']}" for m in phone if m['type'] == 'screenshot'}),
        'header_like_keys': sorted(set(k.split('/')[-1] for k in find_keys(sm, r'header|creative|uber|hero', []))),
    }
    if lk:
        for k in ['trackName', 'sellerName', 'averageUserRating', 'userRatingCount', 'releaseDate',
                  'currentVersionReleaseDate', 'version', 'formattedPrice', 'primaryGenreName', 'trackViewUrl',
                  'screenshotUrls', 'ipadScreenshotUrls', 'artworkUrl100', 'description', 'releaseNotes']:
            rec[k] = lk.get(k)
    page_stems = [stem(m['template']) for m in phone if m['type'] == 'screenshot']
    lookup_stems = [stem(u) for u in (lk or {}).get('screenshotUrls', [])]
    rec['lookup_matches_page'] = page_stems == lookup_stems
    rec['lookup_only_frames'] = [i + 1 for i, s in enumerate(lookup_stems) if s not in page_stems]

    shots = [m for m in phone if m['type'] == 'screenshot']
    if group == 'neighbor':
        for i, m in enumerate(shots[:3]):
            save_image(sized(m['template'], m['w'], m['h'], 600),
                       os.path.join(ASSETS, 'search-neighbors', f'{slug}-{i + 1:02d}.jpg'))
    else:
        for i, m in enumerate(shots):
            save_image(sized(m['template'], m['w'], m['h'], 600), os.path.join(ASSETS, slug, f'{i + 1:02d}.jpg'))
        for j, v in enumerate(m for m in phone if m['type'] == 'video'):
            if v.get('poster'):
                save_image(sized(v['poster'], v['w'], v['h'], 600),
                           os.path.join(ASSETS, slug, f'video-poster-{j + 1}.jpg'))
        for i, m in enumerate(m for m in pad if m['type'] == 'screenshot'):
            save_image(sized(m['template'], m['w'], m['h'], 500), os.path.join(ASSETS, slug, 'ipad', f'{i + 1:02d}.jpg'))
        for n in rec['lookup_only_frames']:
            url = lk['screenshotUrls'][n - 1]
            # Lookup URLs end in /<w>x<h>bb.<ext>; ask for 600 px wide JPEG
            m2 = re.search(r'/(\d+)x(\d+)bb\.\w+$', url)
            w, h = (int(m2.group(1)), int(m2.group(2))) if m2 else (392, 696)
            save_image(stem(url) + f'/600x{round(600 * h / w)}bb.jpg',
                       os.path.join(ASSETS, slug, 'lookup-only', f'{n:02d}.jpg'))
    listings[slug] = rec
    print(f"{slug:20s} {rec.get('trackName', '')[:34]:34s} phone {rec['phone_media_count']} pad {rec['pad_count']} "
          f"mac {rec['mac_count']} lookup={len(lookup_stems)} match={rec['lookup_matches_page']} "
          f"lookup-only={rec['lookup_only_frames']} header={rec['header_like_keys']}")

json.dump(listings, open(os.path.join(NOTES, 'listings.json'), 'w'), indent=1, ensure_ascii=False)
