"""Generate the original PravaGO launcher icon and launch logo.

The mark is drawn from primitives (no third-party artwork): a brand
indigo-to-violet rounded square with a white perspective road, green
centre dashes and an amber "go" light. Re-run after changing the mark:

    python3 tool/generate_icons.py
"""
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
RES = ROOT / "android" / "app" / "src" / "main" / "res"
S = 1024  # master size

PRIMARY = (79, 70, 229)
VIOLET = (124, 58, 237)
GREEN = (16, 185, 129)
AMBER = (245, 158, 11)
WHITE = (255, 255, 255)


def lerp(a, b, t):
    return tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(3))


def gradient(size):
    img = Image.new("RGB", (size, size))
    px = img.load()
    for y in range(size):
        for x in range(size):
            t = (x + y) / (2 * (size - 1))
            px[x, y] = lerp(PRIMARY, VIOLET, t)
    return img


def mark(size, with_background=True):
    scale = 4
    big = size * scale
    img = Image.new("RGBA", (big, big), (0, 0, 0, 0))
    if with_background:
        bg = gradient(256).resize((big, big), Image.BILINEAR).convert("RGBA")
        mask = Image.new("L", (big, big), 0)
        ImageDraw.Draw(mask).rounded_rectangle(
            (0, 0, big - 1, big - 1), radius=int(big * 0.23), fill=255
        )
        img.paste(bg, (0, 0), mask)
    d = ImageDraw.Draw(img)
    u = big / 100.0
    # Perspective road
    d.polygon([(22 * u, 86 * u), (78 * u, 86 * u), (57 * u, 30 * u), (43 * u, 30 * u)], fill=WHITE)
    # Centre dashes, growing toward the viewer
    for top, bottom, half in ((33, 41, 1.6), (46, 57, 2.2), (63, 78, 3.0)):
        d.polygon(
            [
                ((50 - half * 0.8) * u, top * u),
                ((50 + half * 0.8) * u, top * u),
                ((50 + half) * u, bottom * u),
                ((50 - half) * u, bottom * u),
            ],
            fill=GREEN,
        )
    # Amber "go" light above the horizon
    d.ellipse((44 * u, 11 * u, 56 * u, 23 * u), fill=AMBER)
    return img.resize((size, size), Image.LANCZOS)


def main():
    densities = {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}
    for name, f in densities.items():
        d = RES / f"mipmap-{name}"
        d.mkdir(parents=True, exist_ok=True)
        mark(round(48 * f)).save(d / "ic_launcher.png")
        ld = RES / f"drawable-{name}"
        ld.mkdir(parents=True, exist_ok=True)
        mark(round(96 * f)).save(ld / "launch_logo.png")
    # Flutter-side copy for the in-app splash/brand header.
    assets = ROOT / "assets" / "brand"
    assets.mkdir(parents=True, exist_ok=True)
    mark(512).save(assets / "pravago_mark.png")
    mark(1024).save(ROOT.parent / "docs" / "design" / "pravago-app-icon.png")


if __name__ == "__main__":
    main()
