#!/usr/bin/env python3
"""Draws buddi's logo and writes every icon and brand file from it.

    scripts/make-icons.py            needs Pillow (pip install pillow)

Run only when the design changes; the results are committed. The geometry below is the
single source: the SVG files and the pixel icons come from the same numbers.

The mark: one rounded stroke, tall on the left like the "b" of buddi, curving round to
hold a single dot. It shares blankr.'s round-ended line and full stop.
"""
import json
import math
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parent.parent
CANVAS = 1024
GRAPHITE = (29, 29, 31)
PAPER = (250, 250, 248)
TILE_TOP, TILE_BOTTOM = (52, 52, 56), (14, 14, 16)
# The macOS icon grid, as blankr. uses it.
TILE = (100, 100, 924, 924)
TILE_RADIUS = 186

# The mark, on the 1024 canvas.
LEFT, RIGHT = 360, 672
LEFT_TOP, RIGHT_TOP = 330, 496
BEND = 532
BOWL = (RIGHT - LEFT) / 2
DOT = ((LEFT + RIGHT) / 2, 496)


class Weight:
    def __init__(self, stroke, dot, scale):
        self.stroke, self.dot, self.scale = stroke, dot, scale


REGULAR = Weight(62, 68, 1.0)
# For 32 pixels and below, where a fine line would fade.
SMALL = Weight(80, 82, 1.08)


def stroke_points(steps=240):
    """The stroke as a list of points, from the top of the left arm."""
    middle = (LEFT + RIGHT) / 2
    bowl = [
        (middle + BOWL * math.cos(math.radians(180 - 180 * i / steps)),
         BEND + BOWL * math.sin(math.radians(180 - 180 * i / steps)))
        for i in range(steps + 1)
    ]
    return [(LEFT, LEFT_TOP), *bowl, (RIGHT, RIGHT_TOP)]


def draw_mark(image, color, weight, ss):
    draw = ImageDraw.Draw(image)

    def place(x, y):
        return (512 + (x - 512) * weight.scale) * ss, (512 + (y - 512) * weight.scale) * ss

    def disc(x, y, radius):
        cx, cy = place(x, y)
        r = radius * weight.scale * ss
        draw.ellipse([cx - r, cy - r, cx + r, cy + r], fill=color)

    points = stroke_points()
    for (x0, y0), (x1, y1) in zip(points, points[1:]):
        count = max(1, int(math.hypot(x1 - x0, y1 - y0) * ss / 2))
        for i in range(count + 1):
            disc(x0 + (x1 - x0) * i / count, y0 + (y1 - y0) * i / count, weight.stroke / 2)
    disc(*DOT, weight.dot)


def app_icon(weight=REGULAR, shadow=True, rim=22, ss=2):
    """The full icon: the mark in paper white on a graphite tile."""
    size = CANVAS * ss
    box = [v * ss for v in TILE]
    mask = Image.new("L", (size, size), 0)
    ImageDraw.Draw(mask).rounded_rectangle(box, radius=TILE_RADIUS * ss, fill=255)
    icon = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    if shadow:
        cast = Image.new("RGBA", icon.size, (0, 0, 0, 0))
        cast.paste((0, 0, 0, 255), (0, 12 * ss), mask.point(lambda v: v * 70 // 255))
        icon.alpha_composite(cast.filter(ImageFilter.GaussianBlur(14 * ss)))
    column = Image.new("RGBA", (1, size))
    for y in range(size):
        t = min(1.0, max(0.0, (y / ss - TILE[1]) / (TILE[3] - TILE[1])))
        column.putpixel((0, y), tuple(round(a + (b - a) * t) for a, b in zip(TILE_TOP, TILE_BOTTOM)) + (255,))
    icon.paste(column.resize((size, size)), (0, 0), mask)
    # A faint edge, so the tile keeps its shape on a dark Dock or taskbar.
    edge = Image.new("RGBA", icon.size, (0, 0, 0, 0))
    ImageDraw.Draw(edge).rounded_rectangle(box, radius=TILE_RADIUS * ss, outline=(255, 255, 255, rim), width=4 * ss)
    icon.alpha_composite(edge)
    draw_mark(icon, PAPER + (255,), weight, ss)
    return icon.resize((CANVAS, CANVAS), Image.LANCZOS)


def shrink(image, size):
    return image.resize((size, size), Image.LANCZOS)


def hexed(color):
    return "#{:02X}{:02X}{:02X}".format(*color)


def svg_mark(color, offset=""):
    return (
        f'<g{offset}><path d="M{LEFT} {LEFT_TOP}V{BEND}A{BOWL:g} {BOWL:g} 0 0 0 {RIGHT} {BEND}V{RIGHT_TOP}" '
        f'fill="none" stroke="{color}" stroke-width="{REGULAR.stroke}" stroke-linecap="round"/>'
        f'<circle cx="{DOT[0]:g}" cy="{DOT[1]:g}" r="{REGULAR.dot}" fill="{color}"/></g>'
    )


def svg_wordmark(color):
    """"buddi" drawn with the same round-ended line, so no font is needed."""
    paths = (
        "M0 100V400 M0 300a100 100 0 1 0 200 0a100 100 0 1 0 -200 0 "
        "M284 200V320a80 80 0 0 0 160 0 M444 200V400 "
        "M528 300a100 100 0 1 0 200 0a100 100 0 1 0 -200 0 M728 100V400 "
        "M816 300a100 100 0 1 0 200 0a100 100 0 1 0 -200 0 M1016 100V400 "
        "M1110 200V400"
    )
    return (
        f'<path d="{paths}" fill="none" stroke="{color}" stroke-width="44" '
        f'stroke-linecap="round" stroke-linejoin="round"/><circle cx="1110" cy="120" r="30" fill="{color}"/>'
    )


def svg(view_box, body):
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{view_box}">{body}</svg>\n'


def write_brand(folder):
    folder.mkdir(parents=True, exist_ok=True)
    x, y, right, bottom = TILE
    tile = (
        '<defs><linearGradient id="t" x1="0" y1="0" x2="0" y2="1">'
        f'<stop offset="0" stop-color="{hexed(TILE_TOP)}"/><stop offset="1" stop-color="{hexed(TILE_BOTTOM)}"/>'
        "</linearGradient></defs>"
        f'<rect x="{x}" y="{y}" width="{right - x}" height="{bottom - y}" rx="{TILE_RADIUS}" fill="url(#t)"/>'
        f'<rect x="{x + 2}" y="{y + 2}" width="{right - x - 4}" height="{bottom - y - 4}" rx="{TILE_RADIUS - 2}" '
        'fill="none" stroke="#FFFFFF" stroke-opacity="0.09" stroke-width="4"/>'
    )
    view = f"{x} {y} {right - x} {bottom - y}"
    (folder / "buddi-icon.svg").write_text(svg(view, tile + svg_mark(hexed(PAPER))))
    square = "296 289 440 440"
    (folder / "buddi-mark.svg").write_text(svg(square, svg_mark("currentColor")))
    (folder / "buddi-mark-graphite.svg").write_text(svg(square, svg_mark(hexed(GRAPHITE))))
    (folder / "buddi-mark-paper.svg").write_text(svg(square, svg_mark(hexed(PAPER))))
    for name, color in (("graphite", GRAPHITE), ("paper", PAPER)):
        (folder / f"buddi-wordmark-{name}.svg").write_text(svg("-40 60 1190 380", svg_wordmark(hexed(color))))
    # For a website: transparent around the tile, no shadow.
    flat = app_icon(shadow=False).crop(TILE)
    for size in (1024, 512, 192):
        shrink(flat, size).save(folder / f"buddi-icon-{size}.png", optimize=True)
    shrink(flat, 180).save(folder / "apple-touch-icon.png", optimize=True)
    small = app_icon(SMALL, shadow=False, rim=48).crop(TILE)
    shrink(small, 48).save(folder / "favicon.ico", sizes=[(16, 16), (32, 32), (48, 48)])


def write_macos(folder):
    icons = folder / "Assets.xcassets" / "AppIcon.appiconset"
    icons.mkdir(parents=True, exist_ok=True)
    info = {"author": "xcode", "version": 1}
    (folder / "Assets.xcassets" / "Contents.json").write_text(json.dumps({"info": info}, indent=2) + "\n")
    regular, small = app_icon(), app_icon(SMALL, rim=48)
    for size in (16, 32, 64, 128, 256, 512, 1024):
        shrink(small if size <= 32 else regular, size).save(icons / f"icon_{size}x{size}.png", optimize=True)
    images = [
        {"filename": f"icon_{p * s}x{p * s}.png", "idiom": "mac", "scale": f"{s}x", "size": f"{p}x{p}"}
        for p in (16, 32, 128, 256, 512)
        for s in (1, 2)
    ]
    (icons / "Contents.json").write_text(json.dumps({"images": images, "info": info}, indent=2) + "\n")


def write_windows(folder):
    folder.mkdir(parents=True, exist_ok=True)
    # Windows icons have a narrower margin than macOS ones.
    crop = (80, 80, 944, 944)
    regular = app_icon(shadow=False).crop(crop)
    small = app_icon(SMALL, shadow=False, rim=56).crop(crop)
    sizes = (16, 20, 24, 32, 40, 48, 64, 128, 256)
    frames = [shrink(small if size <= 32 else regular, size) for size in sizes]
    frames[-1].save(
        folder / "buddi.ico",
        sizes=[(size, size) for size in sizes],
        append_images=frames[:-1],
    )


if __name__ == "__main__":
    write_brand(ROOT / "assets" / "brand")
    write_macos(ROOT / "assets" / "macos")
    write_windows(ROOT / "assets" / "windows")
    print("icons written to assets/")
