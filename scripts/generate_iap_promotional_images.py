#!/usr/bin/env python3
from __future__ import annotations

import math
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter


ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "store-assets" / "in-app-purchases"
SIZE = 1024
SCALE = 3


def lerp(a: int, b: int, t: float) -> int:
    return round(a + (b - a) * t)


def gradient(size: int, stops: tuple[tuple[int, int, int], tuple[int, int, int], tuple[int, int, int]]) -> Image.Image:
    img = Image.new("RGB", (size, size))
    px = img.load()
    c0, c1, c2 = stops
    for y in range(size):
        for x in range(size):
            nx = x / (size - 1)
            ny = y / (size - 1)
            t = (0.58 * nx + 0.42 * ny)
            if t < 0.52:
                u = t / 0.52
                color = tuple(lerp(c0[i], c1[i], u) for i in range(3))
            else:
                u = (t - 0.52) / 0.48
                color = tuple(lerp(c1[i], c2[i], u) for i in range(3))
            px[x, y] = color
    return img


def glow(layer: Image.Image, bbox: tuple[int, int, int, int], color: tuple[int, int, int], blur: int) -> None:
    g = Image.new("RGBA", layer.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(g)
    d.ellipse(bbox, fill=(*color, 120))
    layer.alpha_composite(g.filter(ImageFilter.GaussianBlur(blur)))


def star_points(cx: float, cy: float, r1: float, r2: float, points: int = 4) -> list[tuple[float, float]]:
    coords: list[tuple[float, float]] = []
    for i in range(points * 2):
        r = r1 if i % 2 == 0 else r2
        a = -math.pi / 2 + i * math.pi / points
        coords.append((cx + math.cos(a) * r, cy + math.sin(a) * r))
    return coords


def downsample(img: Image.Image) -> Image.Image:
    return img.resize((SIZE, SIZE), Image.Resampling.LANCZOS).convert("RGB")


def creator() -> Image.Image:
    size = SIZE * SCALE
    img = gradient(size, ((18, 19, 29), (38, 60, 67), (228, 178, 94))).convert("RGBA")
    layer = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(layer)

    glow(layer, (330, 220, 2460, 2350), (246, 190, 102), 210)
    glow(layer, (-450, 1320, 1030, 3030), (61, 166, 154), 150)

    draw.rounded_rectangle((375, 365, 2255, 2305), radius=84, fill=(255, 255, 255, 23), outline=(255, 255, 255, 54), width=4)
    draw.rounded_rectangle((520, 620, 1710, 2025), radius=64, fill=(17, 20, 29, 205), outline=(255, 255, 255, 72), width=4)

    for i in range(5):
        y = 760 + i * 230
        draw.rounded_rectangle((670, y, 1510 - i * 50, y + 58), radius=28, fill=(255, 255, 255, 42 + i * 10))

    pen = [(1785, 640), (2045, 900), (1180, 1765), (920, 1505)]
    draw.polygon(pen, fill=(247, 198, 98, 236))
    draw.line([(1785, 640), (2045, 900), (1180, 1765), (920, 1505), (1785, 640)], fill=(255, 250, 219, 148), width=8)
    draw.polygon([(920, 1505), (1042, 1628), (832, 1715)], fill=(34, 39, 48, 236))

    for cx, cy, r in [(1915, 520, 92), (2135, 1220, 58), (720, 510, 54), (1790, 1860, 46)]:
        draw.polygon(star_points(cx, cy, r, r * 0.38), fill=(255, 245, 189, 220))

    for cx, cy in [(780, 2080), (2020, 1980), (580, 1880)]:
        draw.ellipse((cx - 18, cy - 18, cx + 18, cy + 18), fill=(101, 219, 205, 180))

    return downsample(Image.alpha_composite(img, layer))


def studio() -> Image.Image:
    size = SIZE * SCALE
    img = gradient(size, ((13, 18, 30), (60, 46, 98), (83, 181, 171))).convert("RGBA")
    layer = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(layer)

    glow(layer, (260, 130, 2600, 2300), (120, 221, 207), 220)
    glow(layer, (-260, 1450, 1420, 3100), (188, 115, 242), 160)

    panel = (430, 430, 2440, 2250)
    draw.rounded_rectangle(panel, radius=92, fill=(8, 14, 24, 214), outline=(255, 255, 255, 54), width=5)

    # Mixing rails.
    for i, x in enumerate([690, 1000, 1310, 1620, 1930, 2240]):
        draw.rounded_rectangle((x, 720, x + 34, 1910), radius=17, fill=(255, 255, 255, 48))
        knob_y = 1020 + ((i * 177) % 620)
        draw.ellipse((x - 78, knob_y - 78, x + 112, knob_y + 112), fill=(94, 226, 213, 215), outline=(255, 255, 255, 120), width=6)

    # Node network.
    nodes = [(780, 520), (1200, 660), (1660, 535), (2080, 705), (1880, 1110), (1440, 1015)]
    for a, b in zip(nodes, nodes[1:]):
        draw.line([a, b], fill=(255, 255, 255, 95), width=9)
    draw.line([nodes[-1], nodes[1]], fill=(255, 255, 255, 72), width=7)
    for cx, cy in nodes:
        draw.ellipse((cx - 52, cy - 52, cx + 52, cy + 52), fill=(229, 180, 92, 230), outline=(255, 248, 208, 150), width=5)

    # Layered output cards.
    for i, (x, y, w) in enumerate([(710, 1970, 980), (910, 2125, 1220), (1190, 1800, 760)]):
        draw.rounded_rectangle((x, y, x + w, y + 82), radius=40, fill=(255, 255, 255, 54 + i * 18))

    for cx, cy, r in [(560, 640, 58), (2310, 430, 72), (2300, 1880, 46)]:
        draw.polygon(star_points(cx, cy, r, r * 0.34), fill=(255, 245, 189, 205))

    return downsample(Image.alpha_composite(img, layer))


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    outputs = {
        "creator-monthly-promotional-1024.png": creator(),
        "ai-studio-monthly-promotional-1024.png": studio(),
    }
    for name, image in outputs.items():
        image.save(OUT / name, format="PNG", dpi=(72, 72), optimize=True)
        print(OUT / name)


if __name__ == "__main__":
    main()
