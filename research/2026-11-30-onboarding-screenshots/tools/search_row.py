"""Mock the App Store search-results view for a keyword: icon, name, subtitle, rating, first three frames.

Usage: python3 -I search_row.py <listings.json> <assets dir> <icon cache dir> "<keyword>" <out.jpg> <slug,slug,...,haven>
Slugs in rank order (from https://itunes.apple.com/search?term=<keyword>&country=us&entity=software).
Studied apps use assets/<slug>/01-03.jpg, others assets/search-neighbors/<slug>-01..03.jpg.
"haven" is drawn last with a coloured outline and a note on where it ranks.
"""
import json, os, sys, urllib.request
from PIL import Image, ImageDraw, ImageFont

listings = json.load(open(sys.argv[1]))
assets, cache, keyword, out = sys.argv[2], sys.argv[3], sys.argv[4], sys.argv[5]
rows = sys.argv[6].split(',')
haven_note = sys.argv[7] if len(sys.argv) > 7 else 'not in the top 200 for this term'
os.makedirs(cache, exist_ok=True)


def font(size, bold=False):
    path = '/System/Library/Fonts/Supplemental/Arial Bold.ttf' if bold else '/System/Library/Fonts/Supplemental/Arial.ttf'
    return ImageFont.truetype(path, size)


F_T, F_S, F_K, F_R = font(22, True), font(17), font(30, True), font(26, True)
FW, GAP, HEAD = 190, 10, 92
HAVEN = (156, 98, 52)


def icon(slug):
    rec = listings[slug]
    p = os.path.join(cache, f"{rec['id']}.png")
    if not os.path.exists(p):
        req = urllib.request.Request(rec['artworkUrl100'], headers={'User-Agent': 'Mozilla/5.0'})
        with urllib.request.urlopen(req, timeout=60) as r, open(p, 'wb') as f:
            f.write(r.read())
    return Image.open(p).convert('RGB').resize((64, 64), Image.LANCZOS)


def frames(slug):
    if os.path.exists(os.path.join(assets, slug, '01.jpg')):
        return [os.path.join(assets, slug, f'{i:02d}.jpg') for i in (1, 2, 3)]
    return [os.path.join(assets, 'search-neighbors', f'{slug}-{i:02d}.jpg') for i in (1, 2, 3)]


blocks = []
for rank, slug in enumerate(rows, 1):
    files = [f for f in frames(slug) if os.path.exists(f)]
    ims = [Image.open(f).convert('RGB') for f in files]
    ims = [im.resize((FW, round(FW * im.height / im.width)), Image.LANCZOS) for im in ims]
    fh = max(im.height for im in ims)
    W = 3 * FW + 4 * GAP
    block = Image.new('RGB', (W, HEAD + fh + GAP), (255, 255, 255))
    d = ImageDraw.Draw(block)
    r = listings[slug]
    n = r.get('userRatingCount') or 0
    rating = f"{r['averageUserRating']:.1f} stars · {n:,} ratings" if n else 'no ratings yet'
    label = 'H' if slug == 'haven' else str(rank)
    if slug == 'haven':
        rating += ' · ' + haven_note
    block.paste(icon(slug), (GAP + 30, 14))
    d.text((GAP, 30), label if label != 'H' else '', fill=(120, 120, 120), font=F_R)
    d.text((GAP + 106, 12), r['trackName'][:30], fill=(20, 20, 20), font=F_T)
    d.text((GAP + 106, 40), (r.get('subtitle') or '')[:40], fill=(110, 110, 110), font=F_S)
    d.text((GAP + 106, 64), rating[:52], fill=(140, 140, 140), font=F_S)
    for i, im in enumerate(ims):
        block.paste(im, (GAP + i * (FW + GAP), HEAD))
    blocks.append((label, block))

cols = 3
bw = blocks[0][1].width
bh = max(b.height for _, b in blocks)
nrows = (len(blocks) + cols - 1) // cols
title_h = 84
canvas = Image.new('RGB', (cols * bw + (cols + 1) * 20, title_h + nrows * (bh + 20) + 20), (236, 236, 240))
d = ImageDraw.Draw(canvas)
d.text((20, 10), f'US App Store search: "{keyword}"', fill=(30, 30, 30), font=F_K)
d.text((20, 50), 'Top 8 in the order the iTunes Search API returned them on 29 Nov 2026, with each app\'s first three '
                 'iPhone frames. Haven (outlined) added last for comparison.', fill=(90, 90, 90), font=F_S)
for i, (label, b) in enumerate(blocks):
    rr, c = divmod(i, cols)
    x, y = 20 + c * (bw + 20), title_h + 20 + rr * (bh + 20)
    canvas.paste(b, (x, y))
    if label == 'H':
        d.rectangle([x - 5, y - 5, x + bw + 4, y + b.height + 4], outline=HAVEN, width=6)
canvas.save(out, quality=80, optimize=True)
print(out, canvas.size)
