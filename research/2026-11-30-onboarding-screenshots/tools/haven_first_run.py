"""Draw a schematic of Haven's first run from the code (not a screenshot).

Usage: python3 -I haven_first_run.py <repo root> <out.jpg>
Reads the six onboarding pages from Haven/Views/Onboarding/OnboardingView.swift and
adds the two screens that follow (the paywall sheet and the note list), with the
strings taken from Haven/Views/Settings/SubscriptionView.swift and Haven/App/HavenApp.swift.
"""
import os, re, sys, textwrap
from PIL import Image, ImageDraw, ImageFont

root, out = sys.argv[1], sys.argv[2]
src = open(os.path.join(root, 'Haven/Views/Onboarding/OnboardingView.swift'), encoding='utf-8').read()
pages = re.findall(r'icon: "([^"]+)".*?title: "([^"]+)",\s*description: "([^"]+)"', src, re.S)

BG, INK, MUTED, ACCENT, CARD = (244, 236, 224), (58, 36, 24), (120, 100, 86), (156, 98, 52), (255, 251, 245)


def font(size, bold=False, serif=False):
    if serif:
        path = '/System/Library/Fonts/Supplemental/Georgia Bold.ttf' if bold else '/System/Library/Fonts/Supplemental/Georgia.ttf'
    else:
        path = '/System/Library/Fonts/Supplemental/Arial Bold.ttf' if bold else '/System/Library/Fonts/Supplemental/Arial.ttf'
    return ImageFont.truetype(path, size)


F_STEP, F_TITLE, F_BODY, F_SMALL, F_HEAD, F_BTN = font(18, True), font(21, True, True), font(15), font(13), font(28, True), font(16, True)
W, H, GAP, COLS = 250, 440, 18, 4

screens = []
for i, (icon, title, desc) in enumerate(pages, 1):
    button = 'Start Writing  →' if i == len(pages) else 'Continue  →'
    foot = 'Free to use · Pro unlocks sync' if i == len(pages) else 'Skip (top right) ends onboarding, no paywall'
    screens.append((f'{i}. Slide {i} of {len(pages)}', f'[SF Symbol: {icon}]', title.replace('\\n', ' '), desc, button, foot))
screens.append(('7. Paywall sheet (only after "Start Writing")', 'Haven Pro',
                'Unlock sync and support indie development',
                'Cloud sync across devices · End-to-end encrypted sync · Support indie development · Early access to new features. '
                'Yearly $19.99 ("Best value"), Monthly $1.99. No trial shown.',
                'Continue with Haven Free', 'Restore Purchases · Terms · Privacy'))
screens.append(('8. All Notes', 'Note list', 'Welcome to Haven',
                'A starter note: "This is your first note. Edit or delete it any time." Markdown basics, [[wiki links]], '
                '"Your notes stay on this device. Pro unlocks encrypted sync across devices."',
                'New Note (toolbar)', 'No permission prompt. No rating prompt anywhere in the code.'))

rows = (len(screens) + COLS - 1) // COLS
canvas = Image.new('RGB', (COLS * W + (COLS + 1) * GAP, 90 + rows * (H + GAP) + GAP), (236, 232, 226))
d = ImageDraw.Draw(canvas)
d.text((GAP, 14), "Haven's first run today, drawn from the code (schematic, not a screenshot)", fill=(30, 30, 30), font=F_HEAD)
d.text((GAP, 54), 'OnboardingView.swift, HavenApp.swift, SubscriptionView.swift on main (82597fa), read 29 Nov 2026', fill=(90, 90, 90), font=F_BODY)
for n, (step, top, title, body, button, foot) in enumerate(screens):
    r, c = divmod(n, COLS)
    x, y = GAP + c * (W + GAP), 90 + r * (H + GAP)
    d.rounded_rectangle([x, y, x + W, y + H], radius=22, fill=BG, outline=(210, 200, 188))
    d.text((x + 14, y + 12), textwrap.fill(step, 26), fill=ACCENT, font=F_STEP)
    d.text((x + 14, y + 62), top, fill=MUTED, font=F_SMALL)
    yy = y + 92
    for line in textwrap.wrap(title, 20):
        d.text((x + 14, yy), line, fill=INK, font=F_TITLE)
        yy += 27
    yy += 8
    for line in textwrap.wrap(body, 30):
        d.text((x + 14, yy), line, fill=MUTED, font=F_BODY)
        yy += 20
    d.rounded_rectangle([x + 14, y + H - 92, x + W - 14, y + H - 52], radius=10, fill=CARD if n < 5 else ACCENT,
                        outline=ACCENT)
    d.text((x + 26, y + H - 82), button, fill=ACCENT if n < 5 else (255, 255, 255), font=F_BTN)
    for k, line in enumerate(textwrap.wrap(foot, 34)):
        d.text((x + 14, y + H - 42 + k * 16), line, fill=MUTED, font=F_SMALL)
canvas.save(out, quality=80, optimize=True)
print(out, canvas.size, len(pages), 'pages parsed')
