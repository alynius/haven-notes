#!/usr/bin/env python3
"""
Haven 1.2 App Store screenshot composer, style A (research/2026-11-30-onboarding-screenshots.md §7.1).

Cream ground #F4ECE0, espresso ink #2B2118 (13.4:1 on the cream), captions in New York
(Georgia if it's missing), sentence case, a headline and one line per frame, one simple
phone frame filling about 80% of the width. Light screens except frame 4 (the graph).

Input: real simulator captures of the current build, one folder per size:
    <captures>/iphone-6.9/01-editor.png ... (1320x2868, iPhone 18 Pro Max)
    <captures>/iphone-6.3/01-editor.png ... (1206x2622, iPhone 17)
    <captures>/ipad-13/01-editor.png ...    (2064x2752, iPad Pro 13-inch (M5))
    <captures>/iphone-6.9/home-widget.png   (the Home Screen with the real Quick Capture widget)
Output: <out>/<size>/01-no-ai.png ... 09-notion-import.png, flattened RGB PNGs at the exact
App Store Connect sizes, plus <out>/contact-sheet.jpg.

    python3 -I Haven/screenshots/compose_v12.py --captures <dir> --out <dir>
"""

import argparse
import os

from PIL import Image, ImageDraw, ImageFilter, ImageFont

BG = (0xF4, 0xEC, 0xE0)
INK = (0x2B, 0x21, 0x18)        # 13.4:1 on BG
SUB = (0x5B, 0x4A, 0x3C)        # 7.2:1 on BG
TILE = (0xE8, 0xDC, 0xC9)       # chip fill; INK on it is 11.6:1
BEZEL = (0x1D, 0x19, 0x16)
BEZEL_EDGE = (0x4A, 0x40, 0x38)

SERIF = "/System/Library/Fonts/NewYork.ttf"
FALLBACK = "/System/Library/Fonts/Supplemental/Georgia.ttf"
FALLBACK_BOLD = "/System/Library/Fonts/Supplemental/Georgia Bold.ttf"

FRAMES = [
    dict(n=1, slug="no-ai", shot="01-editor",
         head="No AI. No bloat. Just notes.",
         line="Private Markdown notes. No account. Nothing collected."),
    dict(n=2, slug="markdown", shot="02-typing",
         head="Type Markdown. See it formatted.",
         line="Headings, bold, lists and checkboxes render as you type."),
    dict(n=3, slug="wiki-links", shot="03-links",
         head="Link notes with [[wiki links]].",
         line="Backlinks show every note that points here."),
    dict(n=4, slug="graph", shot="04-graph",
         head="See how your ideas connect.",
         line="Your graph grows from your links."),
    dict(n=5, slug="private", shot="05-lock",
         head="Private by default.",
         chips=["No account", "No AI", "Data Not Collected", "Works offline"]),
    dict(n=6, slug="search", shot="06-search",
         head="Find any note in a second.",
         line="Full-text search highlights every match."),
    dict(n=7, slug="folders-tags", shot="07-folders",
         head="Folders, colors and #tags.",
         line="Organize your way, or not at all."),
    dict(n=8, slug="todays-note", shot="08-daily",
         head="Today’s Note, one tap away.",
         line="A Quick Capture widget for your Home Screen.",
         widget=True),
    dict(n=9, slug="notion-import", shot="09-import",
         head="Bring your notes from Notion.",
         chips=["iPhone, iPad and Mac", "Free, unlimited notes", "Face ID lock",
                "Dark mode", "Under 3 MB", "Made by one person"], chip_scale=0.80),
]

# Pixel geometry per output size. Island boxes are in the capture's own pixels
# (the simulator's screenshots leave the Dynamic Island out, so it's drawn back in).
SIZES = {
    "iphone-6.9": dict(W=1320, H=2868, kind="phone", frames=range(1, 10),
                       head_px=100, line_px=50, chip_px=44, text_w=0.86,
                       phone_w=0.80, bezel=0.030, screen_r=0.125, bottom=96, widget_y=0.650),
    "iphone-6.3": dict(W=1206, H=2622, kind="phone", frames=range(1, 10),
                       head_px=92, line_px=46, chip_px=40, text_w=0.86,
                       phone_w=0.80, bezel=0.030, screen_r=0.125, bottom=88, widget_y=0.592),
    "ipad-13":    dict(W=2064, H=2752, kind="ipad", frames=(1, 3, 4, 5, 9),
                       head_px=124, line_px=60, chip_px=52, text_w=0.80,
                       phone_w=0.80, bezel=0.026, screen_r=0.026, bottom=96),
}
ISLAND = {  # capture size -> (x0, y0, x1, y1) in capture pixels
    (1320, 2868): (518, 42, 802, 152),   # iPhone 18 Pro Max
    (1206, 2622): (415, 42, 791, 152),   # iPhone 17
}
# A size that has no clean capture of its own borrows the same screen from another size.
FALLBACK_SHOT = {("iphone-6.9", "05-lock"): "iphone-6.3"}


def serif(px, weight=400, opsz=None):
    try:
        f = ImageFont.truetype(SERIF, px)
        f.set_variation_by_axes([min(256, opsz or px / 2), weight, 0])
        return f
    except (OSError, ValueError):
        return ImageFont.truetype(FALLBACK_BOLD if weight >= 600 else FALLBACK, px)


def text_w(draw, s, font):
    b = draw.textbbox((0, 0), s, font=font)
    return b[2] - b[0]


def wrap(draw, text, font, max_w):
    """Fewest lines; among those, the most even split."""
    words = text.split()
    if text_w(draw, text, font) <= max_w:
        return [text]
    best = None
    for i in range(1, len(words)):
        a, b = " ".join(words[:i]), " ".join(words[i:])
        wa, wb = text_w(draw, a, font), text_w(draw, b, font)
        # Prefer breaking after a full stop or comma, then the most even split.
        score = max(wa, wb) + (0 if a[-1] in ".,:" else 0.12 * max_w)
        if max(wa, wb) <= max_w and (best is None or score < best[0]):
            best = (score, [a, b])
    if best:
        return best[1]
    lines, cur = [], ""
    for w in words:
        t = (cur + " " + w).strip()
        if text_w(draw, t, font) <= max_w or not cur:
            cur = t
        else:
            lines.append(cur)
            cur = w
    return lines + [cur]


def layout_text(draw, spec, frame):
    """Returns a list of draw ops and the block height."""
    W = spec["W"]
    max_w = int(W * spec["text_w"])
    ops, y = [], 0
    hp = spec["head_px"]
    for size in range(hp, int(hp * 0.8), -2):
        hf = serif(size, 640, opsz=64)
        lines = wrap(draw, frame["head"], hf, max_w)
        if len(lines) <= 2:
            break
    lh = int(size * 1.12)
    for ln in lines:
        ops.append(("text", ln, hf, INK, y))
        y += lh
    if "line" in frame:
        y += int(size * 0.30)
        lf = serif(spec["line_px"], 430, opsz=20)
        for ln in wrap(draw, frame["line"], lf, int(W * min(0.84, spec["text_w"]))):
            ops.append(("text", ln, lf, SUB, y))
            y += int(spec["line_px"] * 1.32)
    if "chips" in frame:
        y += int(size * 0.34)
        cp = int(spec["chip_px"] * frame.get("chip_scale", 1))
        cf = serif(cp, 520, opsz=20)
        pad_x, pad_y, gap = int(cp * 0.62), int(cp * 0.36), int(cp * 0.36)
        row, rows, row_w = [], [], 0
        for c in frame["chips"]:
            cw = text_w(draw, c, cf) + 2 * pad_x
            if row and row_w + gap + cw > max_w:
                rows.append((row, row_w))
                row, row_w = [], 0
            row_w = row_w + (gap if row else 0) + cw
            row.append((c, cw))
        rows.append((row, row_w))
        ch = int(cp * 1.18) + 2 * pad_y
        for row, rw in rows:
            ops.append(("chips", row, cf, rw, y, ch, pad_x, gap))
            y += ch + gap
        y -= gap
    return ops, y


def draw_text(img, ops, top):
    d = ImageDraw.Draw(img)
    W = img.width
    for op in ops:
        if op[0] == "text":
            _, s, f, col, y = op
            b = d.textbbox((0, 0), s, font=f)
            d.text(((W - (b[2] - b[0])) // 2 - b[0], top + y - b[1] + int(f.size * 0.06)), s, font=f, fill=col)
        else:
            _, row, f, rw, y, ch, pad_x, gap = op
            x = (W - rw) // 2
            for c, cw in row:
                d.rounded_rectangle([x, top + y, x + cw, top + y + ch], radius=ch // 2, fill=TILE)
                b = d.textbbox((0, 0), c, font=f)
                d.text((x + (cw - (b[2] - b[0])) // 2 - b[0], top + y + (ch - (b[3] - b[1])) // 2 - b[1]), c, font=f, fill=INK)
                x += cw + gap


def rounded_mask(size, r):
    m = Image.new("L", size, 0)
    ImageDraw.Draw(m).rounded_rectangle([0, 0, size[0] - 1, size[1] - 1], radius=r, fill=255)
    return m


def device(shot, spec):
    """The capture inside one simple frame: dark bezel, rounded screen, Dynamic Island on iPhones.

    The island drawn is this output size's own (ISLAND keyed by the size's native capture size),
    so a screen borrowed from another iPhone gets the right island; its own island, if the
    capture has one baked in (screen recordings do), is painted over with the status-bar ground."""
    W = spec["W"]
    dw = int(W * spec["phone_w"])
    b = int(dw * spec["bezel"])
    sw = dw - 2 * b
    scale = sw / shot.width
    sh = round(shot.height * scale)
    dh = sh + 2 * b
    sr = int(sw * spec["screen_r"])
    screen = shot.convert("RGB").resize((sw, sh), Image.LANCZOS)
    if spec["kind"] == "phone":
        sd = ImageDraw.Draw(screen)
        own = (spec["W"], spec["H"])
        if shot.size != own and shot.size in ISLAND:
            x0, y0, x1, y1 = [round(v * scale) for v in ISLAND[shot.size]]
            ground = screen.getpixel((x0 - 6, y1 + 4))
            sd.rounded_rectangle([x0 - 2, y0 - 2, x1 + 2, y1 + 2], radius=(y1 - y0) // 2, fill=ground)
        box = ISLAND.get(own)
        if box:
            k = sw / own[0]
            x0, y0, x1, y1 = [round(v * k) for v in box]
            sd.rounded_rectangle([x0, y0, x1, y1], radius=(y1 - y0) // 2, fill=(0, 0, 0))
    dev = Image.new("RGBA", (dw, dh), (0, 0, 0, 0))
    dd = ImageDraw.Draw(dev)
    dd.rounded_rectangle([0, 0, dw - 1, dh - 1], radius=sr + b, fill=BEZEL + (255,))
    edge = max(2, b // 9)
    dd.rounded_rectangle([0, 0, dw - 1, dh - 1], radius=sr + b, outline=BEZEL_EDGE + (255,), width=edge)
    dev.paste(screen, (b, b), rounded_mask((sw, sh), sr))
    return dev


def shadow(canvas, sil, x, y, blur, alpha, dy):
    s = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    a = sil.split()[-1].point(lambda v: v * alpha // 255)
    blk = Image.new("RGBA", sil.size, (40, 28, 18, 0))
    blk.putalpha(a)
    s.paste(blk, (x, y + dy), blk)
    canvas.alpha_composite(s.filter(ImageFilter.GaussianBlur(blur)))


def widget_card(captures, width):
    """The real Quick Capture widget, cropped with a margin of wallpaper from the Home Screen capture."""
    p = os.path.join(captures, "iphone-6.9", "home-widget.png")
    home = Image.open(p).convert("RGB")
    k = home.width / 1320
    crop = home.crop((int(36 * k), int(222 * k), int(1284 * k), int(900 * k)))
    h = round(crop.height * width / crop.width)
    crop = crop.resize((width, h), Image.LANCZOS)
    card = Image.new("RGBA", (width, h), (0, 0, 0, 0))
    card.paste(crop, (0, 0), rounded_mask((width, h), int(width * 0.06)))
    return card


def compose(captures, out_dir, size_key, frame):
    spec = SIZES[size_key]
    W, H = spec["W"], spec["H"]
    src_dir = FALLBACK_SHOT.get((size_key, frame["shot"]), size_key)
    shot = Image.open(os.path.join(captures, src_dir, frame["shot"] + ".png"))

    canvas = Image.new("RGBA", (W, H), BG + (255,))
    dev = device(shot, spec)
    dw, dh = dev.size

    d = ImageDraw.Draw(canvas)
    ops, block_h = layout_text(d, spec, frame)
    # Same phone size and position on every frame; a tall caption block pushes it down a little.
    phone_top = H - dh - spec["bottom"]
    top_pad = int(H * 0.040)
    gap = int(H * 0.028)
    band = phone_top - gap
    if top_pad + block_h > band:
        phone_top = top_pad + block_h + gap
        text_top = top_pad
    else:
        text_top = top_pad + (band - top_pad - block_h) // 2
    draw_text(canvas, ops, text_top)

    x = (W - dw) // 2
    shadow(canvas, dev, x, phone_top, blur=int(W * 0.03), alpha=70, dy=int(W * 0.018))
    canvas.alpha_composite(dev, (x, phone_top))

    if frame.get("widget") and spec["kind"] == "phone":
        card = widget_card(captures, int(W * 0.70))
        cx = (W - card.width) // 2
        cy = phone_top + int(dh * spec["widget_y"])  # over the empty space below the note
        shadow(canvas, card, cx, cy, blur=int(W * 0.025), alpha=90, dy=int(W * 0.012))
        canvas.alpha_composite(card, (cx, cy))

    out = os.path.join(out_dir, size_key, f"{frame['n']:02d}-{frame['slug']}.png")
    os.makedirs(os.path.dirname(out), exist_ok=True)
    rgb = canvas.convert("RGB")
    assert rgb.size == (W, H)
    rgb.save(out, "PNG", optimize=True)
    return out


def contact_sheet(out_dir, made):
    rows = [("iphone-6.9", "iPhone 6.9\" (1320x2868)"), ("iphone-6.3", "iPhone 6.3\" (1206x2622)"),
            ("ipad-13", "iPad 13\" (2064x2752)")]
    th = 760
    gap, label_h, pad = 24, 64, 40
    tiles = []
    for key, label in rows:
        ims = [Image.open(p).convert("RGB") for p in made[key]]
        ims = [im.resize((round(im.width * th / im.height), th), Image.LANCZOS) for im in ims]
        tiles.append((label, ims))
    width = max(sum(im.width for im in ims) + gap * (len(ims) - 1) for _, ims in tiles) + 2 * pad
    height = pad + sum(label_h + th + pad for _ in tiles)
    sheet = Image.new("RGB", (width, height), (0xE9, 0xE1, 0xD4))
    d = ImageDraw.Draw(sheet)
    lf = serif(36, 600, opsz=28)
    y = pad
    for label, ims in tiles:
        d.text((pad, y), label, font=lf, fill=INK)
        x = pad
        for im in ims:
            sheet.paste(im, (x, y + label_h))
            x += im.width + gap
        y += label_h + th + pad
    p = os.path.join(out_dir, "contact-sheet.jpg")
    sheet.save(p, "JPEG", quality=86, optimize=True)
    return p


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--captures", required=True)
    ap.add_argument("--out", required=True)
    ap.add_argument("--only", help="one size key, e.g. iphone-6.9")
    args = ap.parse_args()
    made = {}
    for key, spec in SIZES.items():
        if args.only and key != args.only:
            continue
        made[key] = []
        for f in FRAMES:
            if f["n"] in spec["frames"]:
                p = compose(args.captures, args.out, key, f)
                made[key].append(p)
                print("ok", p)
    if not args.only:
        print("ok", contact_sheet(args.out, made))


if __name__ == "__main__":
    main()
