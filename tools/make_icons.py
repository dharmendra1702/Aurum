#!/usr/bin/env python3
"""
Draws the Aurum icon and writes every Android launcher size.

Needs Pillow:  pip install pillow
Run from the project root:  python tools/make_icons.py

Writes:
  assets/icon/aurum_icon.png               1024px, used in the About card
  android_patch/res/mipmap-*/ic_launcher.png            legacy launcher icons
  android_patch/res/mipmap-*/ic_launcher_foreground.png adaptive foreground
  android_patch/res/mipmap-anydpi-v26/ic_launcher.xml   adaptive icon
  android_patch/res/values/ic_launcher_background.xml   background colour
tools/setup_android.py copies android_patch/res into the Android project.
"""
import pathlib

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = pathlib.Path(__file__).resolve().parent.parent
FONT = ROOT / "assets" / "fonts" / "PlayfairDisplay_600SemiBold.ttf"
INK = (10, 10, 14)
GOLD_LIGHT = (243, 226, 169)
GOLD = (212, 175, 55)
GOLD_DEEP = (143, 107, 16)
S = 1024


def lerp(a, b, t):
    return tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(3))


def gold_gradient(size):
    """Diagonal champagne -> gold -> deep gold, like the app's gold buttons."""
    w, h = size
    img = Image.new("RGB", size)
    px = img.load()
    for y in range(h):
        for x in range(w):
            t = (x + y) / (w + h - 2)
            px[x, y] = lerp(GOLD_LIGHT, GOLD, t / 0.5) if t < 0.5 else lerp(GOLD, GOLD_DEEP, (t - 0.5) / 0.5)
    return img


def mark(scale):
    """The gold 'A' with a hairline rule, on a transparent square of S*scale."""
    size = round(S * scale)
    layer = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    mask = Image.new("L", (size, size), 0)
    d = ImageDraw.Draw(mask)

    font = ImageFont.truetype(str(FONT), round(size * 0.62))
    bbox = d.textbbox((0, 0), "A", font=font)
    gw, gh = bbox[2] - bbox[0], bbox[3] - bbox[1]
    gx = (size - gw) // 2 - bbox[0]
    gy = round(size * 0.20) - bbox[1]
    d.text((gx, gy), "A", font=font, fill=255)

    rule_y = gy + bbox[1] + gh + round(size * 0.05)
    rule_w = round(size * 0.26)
    d.rounded_rectangle(
        [(size - rule_w) // 2, rule_y, (size + rule_w) // 2, rule_y + max(2, round(size * 0.012))],
        radius=4,
        fill=255,
    )
    gold = gold_gradient((size, size)).convert("RGBA")
    layer.paste(gold, (0, 0), mask)
    return layer


def background(size):
    """Ink black with a soft warm glow at the top."""
    img = Image.new("RGB", (size, size), INK)
    glow = Image.new("RGB", (size, size), INK)
    gd = ImageDraw.Draw(glow)
    r = round(size * 0.55)
    gd.ellipse([size // 2 - r, -r // 2, size // 2 + r, r + r // 2], fill=(44, 36, 14))
    glow = glow.filter(ImageFilter.GaussianBlur(size * 0.12))
    return Image.blend(img, glow, 0.9)


def save(img, path, px=None):
    path.parent.mkdir(parents=True, exist_ok=True)
    if px:
        img = img.resize((px, px), Image.LANCZOS)
    img.save(path, optimize=True)


def main():
    if not FONT.exists():
        raise SystemExit("Missing " + str(FONT))

    # Full-bleed icon (About card, store listing).
    full = background(S).convert("RGBA")
    full.alpha_composite(mark(1.0))
    save(full, ROOT / "assets" / "icon" / "aurum_icon.png")

    res = ROOT / "android_patch" / "res"
    legacy = {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}
    fore = {"mdpi": 108, "hdpi": 162, "xhdpi": 216, "xxhdpi": 324, "xxxhdpi": 432}

    # Legacy icon: rounded square so old launchers look right.
    rounded = full.copy()
    m = Image.new("L", (S, S), 0)
    ImageDraw.Draw(m).rounded_rectangle([0, 0, S - 1, S - 1], radius=round(S * 0.22), fill=255)
    rounded.putalpha(m)
    for k, px in legacy.items():
        save(rounded, res / f"mipmap-{k}" / "ic_launcher.png", px)

    # Adaptive foreground: the mark sits inside the central 66% safe zone.
    canvas = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    inner = mark(0.62)
    off = (S - inner.width) // 2
    canvas.alpha_composite(inner, (off, off))
    for k, px in fore.items():
        save(canvas, res / f"mipmap-{k}" / "ic_launcher_foreground.png", px)

    (res / "mipmap-anydpi-v26").mkdir(parents=True, exist_ok=True)
    (res / "mipmap-anydpi-v26" / "ic_launcher.xml").write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
        '    <background android:drawable="@color/ic_launcher_background"/>\n'
        '    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>\n'
        "</adaptive-icon>\n",
        encoding="utf-8",
    )
    (res / "values").mkdir(parents=True, exist_ok=True)
    (res / "values" / "ic_launcher_background.xml").write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n'
        "<resources>\n"
        '    <color name="ic_launcher_background">#0A0A0E</color>\n'
        "</resources>\n",
        encoding="utf-8",
    )
    print("Icons written.")


if __name__ == "__main__":
    main()
