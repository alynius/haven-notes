"""One contact sheet per app: its iPhone frames in App Store order, numbered.

Usage: python3 -I make_sheets.py <assets dir> <listings.json>
Writes assets/<slug>-set.jpg (JPEG quality 80, frames 260 px wide, 5 per row),
with the app name, rating and fetch date as a title line, and
assets/ipad-first-frames.jpg with each app's first iPad frame.
"""
import glob, json, os, sys
from PIL import Image, ImageDraw, ImageFont

assets, listings = sys.argv[1], json.load(open(sys.argv[2]))
FRAME_W, GAP, LABEL_H, TITLE_H, PER_ROW = 260, 14, 30, 64, 5


def font(size, bold=False):
    for f in (['/System/Library/Fonts/Supplemental/Arial Bold.ttf'] if bold else []) + \
             ['/System/Library/Fonts/Supplemental/Arial.ttf', '/System/Library/Fonts/Helvetica.ttc']:
        if os.path.exists(f):
            return ImageFont.truetype(f, size)
    return ImageFont.load_default()


F_NUM, F_TITLE, F_SUB = font(20, True), font(24, True), font(17)


def title_for(slug):
    r = listings.get(slug, {})
    name = r.get('trackName', slug)
    n = r.get('userRatingCount') or 0
    rating = f"{r['averageUserRating']:.1f} stars, {n:,} ratings" if n else 'no ratings'
    return name, f"{rating} · subtitle: {r.get('subtitle') or ''} · US App Store, fetched 29-30 Nov 2026"


def sheet(files, out, name, sub, frame_w=FRAME_W):
    frames = [Image.open(f).convert('RGB') for f in files]
    frames = [im.resize((frame_w, round(frame_w * im.height / im.width)), Image.LANCZOS) for im in frames]
    fh = max(im.height for im in frames)
    cols = min(PER_ROW, len(frames))
    rows = (len(frames) + PER_ROW - 1) // PER_ROW
    W = max(cols * frame_w + (cols + 1) * GAP, 700)
    H = TITLE_H + rows * (fh + LABEL_H) + (rows + 1) * GAP
    canvas = Image.new('RGB', (W, H), (244, 242, 238))
    d = ImageDraw.Draw(canvas)
    d.text((GAP, 10), name, fill=(25, 25, 25), font=F_TITLE)
    d.text((GAP, 40), sub[:110], fill=(100, 100, 100), font=F_SUB)
    for i, im in enumerate(frames):
        r, c = divmod(i, PER_ROW)
        x = GAP + c * (frame_w + GAP)
        y = TITLE_H + GAP + r * (fh + LABEL_H + GAP)
        d.text((x, y + 4), str(i + 1), fill=(30, 30, 30), font=F_NUM)
        canvas.paste(im, (x, y + LABEL_H))
        d.rectangle([x - 1, y + LABEL_H - 1, x + im.width, y + LABEL_H + im.height], outline=(200, 196, 190))
    canvas.save(out, quality=80, optimize=True)
    print(out, canvas.size)


firsts = []
for folder in sorted(glob.glob(os.path.join(assets, '*'))):
    slug = os.path.basename(folder)
    if not os.path.isdir(folder) or slug in ('search-neighbors', 'onboarding', 'search'):
        continue
    files = sorted(glob.glob(os.path.join(folder, '[0-9][0-9].jpg')))
    if files:
        name, sub = title_for(slug)
        sheet(files, os.path.join(assets, f'{slug}-set.jpg'), name, sub)
    repo = sorted(glob.glob(os.path.join(folder, 'repo', '[0-9][0-9].jpg')))
    if repo:  # Haven's own files in the repo's Screenshots/ folder
        sheet(repo, os.path.join(assets, f'{slug}-repo-set.jpg'), f'{slug}: files in the repo (Screenshots/)',
              '1284x2778 PNGs, downsized; compare with the live set')
    pad = sorted(glob.glob(os.path.join(folder, 'ipad', '01.jpg')))
    if pad:
        firsts.append((slug, pad[0]))

# iPad: first frame of each app on one sheet
if firsts:
    ims = []
    for slug, f in firsts:
        im = Image.open(f).convert('RGB')
        h = 260
        ims.append((slug, im.resize((round(h * im.width / im.height), h), Image.LANCZOS)))
    per_row = 5
    cw = max(im.width for _, im in ims)
    rows = (len(ims) + per_row - 1) // per_row
    canvas = Image.new('RGB', (per_row * cw + (per_row + 1) * GAP, TITLE_H + rows * (260 + LABEL_H + GAP) + GAP),
                       (244, 242, 238))
    d = ImageDraw.Draw(canvas)
    d.text((GAP, 10), 'First iPad frame of each app', fill=(25, 25, 25), font=F_TITLE)
    d.text((GAP, 40), 'US App Store page order, fetched 29-30 Nov 2026', fill=(100, 100, 100), font=F_SUB)
    for i, (slug, im) in enumerate(ims):
        r, c = divmod(i, per_row)
        x = GAP + c * (cw + GAP)
        y = TITLE_H + GAP + r * (260 + LABEL_H + GAP)
        d.text((x, y + 4), slug, fill=(30, 30, 30), font=F_NUM)
        canvas.paste(im, (x, y + LABEL_H))
    out = os.path.join(assets, 'ipad-first-frames.jpg')
    canvas.save(out, quality=80, optimize=True)
    print(out, canvas.size)
