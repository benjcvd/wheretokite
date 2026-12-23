#!/usr/bin/env python3
"""App Store screenshots with a caption on top (WHE-561).

Takes the raw simulator shots of StoreScreenshotsTests/testStoreSet (one folder per app
language, files named like 01-results.png) and writes the captioned set for each store
language into docs/store/6.9/<lang>/ (1320 x 2868) and docs/store/6.3/<lang>/ (1206 x 2622).

    python3 tools/store_captions.py --raw /tmp/whe561/raw --out docs/store

Captions live below, one row per image, in store order. Keep them short: two lines at most.
"""
import argparse
import os

from PIL import Image, ImageDraw, ImageFilter, ImageFont

# Store language -> folder of raw shots (the app has pt-BR only; the Portugal store uses it).
LANGS = {"en": "en", "es": "es", "fr": "fr", "pt": "pt-BR"}

# (raw shot, {store language: caption}), in the order the store shows them.
SET = [
    ("01-results", {
        "en": "Where to kite, ranked in seconds",
        "es": "Dónde hacer kite, en segundos",
        "fr": "Où kiter, en quelques secondes",
        "pt": "Onde fazer kite, em segundos",
    }),
    ("02-spot", {
        "en": "Matched to your kites",
        "es": "Según tus cometas",
        "fr": "Selon tes ailes",
        "pt": "À medida dos teus kites",
    }),
    ("03-hours", {
        "en": "The wind you'll get, hour by hour",
        "es": "El viento que tendrás, hora a hora",
        "fr": "Le vent que tu auras, heure par heure",
        "pt": "O vento que vais ter, hora a hora",
    }),
    ("08-favorites", {
        "en": "Your favourite spots at a glance",
        "es": "Tus spots favoritos, de un vistazo",
        "fr": "Tes spots favoris en un coup d'œil",
        "pt": "Os teus spots favoritos, num relance",
    }),
    ("06-profile", {
        "en": "Set your weight, level and kites",
        "es": "Tu peso, tu nivel, tus cometas",
        "fr": "Ton poids, ton niveau, tes ailes",
        "pt": "O teu peso, o teu nível, os teus kites",
    }),
    ("05-score", {
        "en": "Every score explained",
        "es": "Cada nota, explicada",
        "fr": "Chaque score expliqué",
        "pt": "Cada nota, explicada",
    }),
]

W, H = 1320, 2868
SMALL = (1206, 2622)
TOP, BOTTOM = (16, 160, 140), (8, 110, 200)   # the app's Go hero: teal to blue
FONT = "/System/Library/Fonts/SFNSRounded.ttf"


def font(size):
    f = ImageFont.truetype(FONT, size)
    f.set_variation_by_name("Bold")
    return f


def wrap(draw, text, f, width):
    """Greedy wrap into lines that fit `width`."""
    lines, line = [], ""
    for word in text.split():
        trial = f"{line} {word}".strip()
        if draw.textlength(trial, font=f) <= width or not line:
            line = trial
        else:
            lines.append(line)
            line = word
    lines.append(line)
    return lines


def balanced(draw, text, f, width):
    """Two lines of similar length rather than one long and one orphan word."""
    lines = wrap(draw, text, f, width)
    if len(lines) != 2:
        return lines
    words = text.split()
    best = min(range(1, len(words)), key=lambda i: abs(
        draw.textlength(" ".join(words[:i]), font=f) - draw.textlength(" ".join(words[i:]), font=f)))
    a, b = " ".join(words[:best]), " ".join(words[best:])
    if max(draw.textlength(a, font=f), draw.textlength(b, font=f)) <= width:
        return [a, b]
    return lines


def compose(shot_path, caption):
    canvas = Image.new("RGB", (W, H))
    grad = ImageDraw.Draw(canvas)
    for y in range(H):
        t = y / (H - 1)
        grad.line([(0, y), (W, y)], fill=tuple(round(a + (b - a) * t) for a, b in zip(TOP, BOTTOM)))

    # Caption: as big as fits in two lines.
    draw = ImageDraw.Draw(canvas)
    size = 104
    while True:
        f = font(size)
        lines = balanced(draw, caption, f, W - 160)
        if len(lines) <= 2 or size <= 64:
            break
        size -= 4
    line_h = round(size * 1.16)
    caption_top = 150
    for i, line in enumerate(lines):
        draw.text((W / 2, caption_top + i * line_h), line, font=f, fill="white", anchor="mt")
    shot_top = caption_top + 2 * line_h + 90

    # The screen, scaled to fit below the caption, rounded like the phone, with a soft shadow.
    shot = Image.open(shot_path).convert("RGB")
    scale = (H - shot_top - 70) / shot.height
    sw, sh = round(shot.width * scale), round(shot.height * scale)
    shot = shot.resize((sw, sh), Image.LANCZOS)
    radius = round(110 * scale)
    mask = Image.new("L", (sw, sh), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, sw - 1, sh - 1], radius=radius, fill=255)
    x = (W - sw) // 2
    shadow = Image.new("L", (W, H), 0)
    ImageDraw.Draw(shadow).rounded_rectangle([x, shot_top + 24, x + sw, shot_top + sh + 24], radius=radius, fill=110)
    shadow = shadow.filter(ImageFilter.GaussianBlur(36))
    canvas.paste(Image.new("RGB", (W, H), (0, 40, 70)), (0, 0), shadow)
    canvas.paste(shot, (x, shot_top), mask)
    return canvas


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--raw", required=True, help="folder with one sub-folder of raw shots per app language")
    ap.add_argument("--out", default="docs/store")
    args = ap.parse_args()
    for store_lang, raw_lang in LANGS.items():
        for n, (shot, captions) in enumerate(SET, 1):
            src = os.path.join(args.raw, raw_lang, shot + ".png")
            name = f"{n:02d}-{shot.split('-', 1)[1]}.png"
            big = compose(src, captions[store_lang])
            for folder, img in (("6.9", big), ("6.3", big.resize(SMALL, Image.LANCZOS))):
                d = os.path.join(args.out, folder, store_lang)
                os.makedirs(d, exist_ok=True)
                img.save(os.path.join(d, name), optimize=True)   # PNG, RGB, no alpha: ASC refused our JPEGs
        print(store_lang, "done")


if __name__ == "__main__":
    main()
