"""Compare the iTunes Lookup frames with the App Store page frames for each app.

Usage: python3 -I compare_lookup.py <assets dir> [--prune]

The Lookup API often returns the set uploaded for another display size, so its
URLs differ from the page's even when the pictures are the same. This compares
each lookup-only frame with every page frame (difference hash on a 9x16 grey
thumbnail) and reports the closest match. With --prune, lookup-only frames that
match a page frame closely are deleted, so only genuinely different frames stay.
"""
import glob, os, sys
from PIL import Image

assets = sys.argv[1]
prune = '--prune' in sys.argv


def dhash(path):
    im = Image.open(path).convert('L').resize((10, 16), Image.LANCZOS)
    px = list(im.get_flattened_data()) if hasattr(im, "get_flattened_data") else list(im.getdata())
    bits = []
    for r in range(16):
        row = px[r * 10:(r + 1) * 10]
        bits += [row[c] > row[c + 1] for c in range(9)]
    return bits


def dist(a, b):
    return sum(x != y for x, y in zip(a, b))


for folder in sorted(glob.glob(os.path.join(assets, '*', 'lookup-only'))):
    app = os.path.basename(os.path.dirname(folder))
    page = sorted(glob.glob(os.path.join(os.path.dirname(folder), '[0-9][0-9].jpg')))
    ph = {os.path.basename(p): dhash(p) for p in page}
    for f in sorted(glob.glob(os.path.join(folder, '*.jpg'))):
        h = dhash(f)
        best = min(ph, key=lambda k: dist(h, ph[k])) if ph else None
        d = dist(h, ph[best]) if best else 999
        w, hgt = Image.open(f).size
        verdict = 'same picture' if d <= 20 else 'DIFFERENT'
        print(f'{app:15s} lookup {os.path.basename(f)} ({w}x{hgt}) closest page frame {best} distance {d:3d} -> {verdict}')
        if prune and d <= 20:
            os.remove(f)
    if prune and not os.listdir(folder):
        os.rmdir(folder)
