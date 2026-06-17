#!/usr/bin/env python3
from __future__ import annotations

from pathlib import Path

from PIL import Image, ImageDraw, ImageFont


ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "store-assets" / "in-app-purchases"
WIDTH = 640
HEIGHT = 920


def font(size: int, bold: bool = False) -> ImageFont.FreeTypeFont:
    candidates = [
        "/System/Library/Fonts/SFNS.ttf",
        "/System/Library/Fonts/SFNSRounded.ttf",
        "/System/Library/Fonts/Supplemental/Arial Bold.ttf" if bold else "/System/Library/Fonts/Supplemental/Arial.ttf",
    ]
    for path in candidates:
        try:
            return ImageFont.truetype(path, size)
        except Exception:
            pass
    return ImageFont.load_default()


def rounded(draw: ImageDraw.ImageDraw, box: tuple[int, int, int, int], radius: int, fill, outline=None, width: int = 1) -> None:
    draw.rounded_rectangle(box, radius=radius, fill=fill, outline=outline, width=width)


def make(plan: str, product_id: str, highlight: str, accent: tuple[int, int, int], filename: str) -> None:
    img = Image.new("RGB", (WIDTH, HEIGHT), (245, 247, 250))
    d = ImageDraw.Draw(img)

    # Status bar and app chrome.
    d.text((34, 28), "22kydwn", fill=(16, 22, 33), font=font(26, True))
    d.text((34, 62), "AI Membership", fill=(102, 114, 130), font=font(19))
    rounded(d, (468, 28, 604, 72), 22, (231, 236, 243), None)
    d.text((493, 41), "StoreKit", fill=(71, 86, 107), font=font(15, True))

    # Hero panel.
    rounded(d, (30, 112, 610, 274), 30, (255, 255, 255), (224, 230, 238), 2)
    d.text((62, 146), "Choose your AI plan", fill=(11, 18, 32), font=font(34, True))
    d.text((62, 195), "Native App Store subscriptions for", fill=(99, 112, 131), font=font(21))
    d.text((62, 225), "creator and studio workflows.", fill=(99, 112, 131), font=font(21))

    # Product cards.
    y = 314
    for is_active, title, subtitle, pid in [
        (plan == "Creator Monthly", "Creator Monthly", "Personal AI prompts, notes, and tasks", "com.skydown.ai.creator"),
        (plan == "AI Studio Monthly", "AI Studio Monthly", "Studio AI workflows and advanced tools", "com.skydown.ai.studio"),
    ]:
        border = accent if is_active else (221, 227, 235)
        fill = (255, 255, 255) if not is_active else (252, 254, 255)
        rounded(d, (30, y, 610, y + 154), 26, fill, border, 4 if is_active else 2)
        d.text((62, y + 28), title, fill=(13, 19, 33), font=font(28, True))
        d.text((62, y + 68), subtitle, fill=(102, 114, 130), font=font(18))
        d.text((62, y + 100), pid, fill=(128, 140, 156), font=font(15))
        if is_active:
            rounded(d, (430, y + 45, 570, y + 102), 20, accent, None)
            d.text((457, y + 62), "Selected", fill=(255, 255, 255), font=font(17, True))
        y += 180

    # Purchase and restore controls.
    rounded(d, (30, 704, 610, 768), 24, accent, None)
    d.text((205, 725), f"Continue with {plan}", fill=(255, 255, 255), font=font(20, True))
    rounded(d, (30, 790, 610, 844), 22, (236, 240, 246), (219, 226, 235), 2)
    d.text((243, 807), "Restore purchases", fill=(51, 65, 85), font=font(18, True))

    d.text((54, 872), "Product ID:", fill=(121, 133, 150), font=font(14))
    d.text((136, 872), product_id, fill=(81, 94, 112), font=font(14, True))

    img.save(OUT / filename, "PNG", optimize=True)
    print(OUT / filename)


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    make(
        "Creator Monthly",
        "com.skydown.ai.creator",
        "Personal",
        (86, 113, 145),
        "creator-monthly-review-screenshot-640x920.png",
    )
    make(
        "AI Studio Monthly",
        "com.skydown.ai.studio",
        "Studio",
        (88, 181, 171),
        "ai-studio-monthly-review-screenshot-640x920.png",
    )


if __name__ == "__main__":
    main()
