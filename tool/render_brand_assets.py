"""Renders the app icon pictures from the one logo file,
assets/branding/hetta_mark.png (the mark in ink on transparent).

After changing the logo, run from the project folder:

    python tool/render_brand_assets.py
    dart run flutter_launcher_icons
"""
from pathlib import Path

from PIL import Image

BRAND = Path("assets/images/brand")
INK = (22, 24, 29, 255)
WHITE = (255, 255, 255, 255)


def mark(size: int, color: tuple) -> Image.Image:
    """The mark at [size] px, filled with [color]."""
    alpha = Image.open("assets/branding/hetta_mark.png").convert("RGBA").split()[3]
    alpha = alpha.resize((size, size), Image.LANCZOS)
    tile = Image.new("RGBA", (size, size), color)
    tile.putalpha(alpha)
    return tile


def gradient(size: int) -> Image.Image:
    """The brand yellow, a little lighter at the top (#FFCD28 to #FFB000)."""
    top, bottom = (255, 205, 40), (255, 176, 0)
    image = Image.new("RGBA", (size, size))
    for y in range(size):
        t = y / (size - 1)
        row = tuple(round(a + (b - a) * t) for a, b in zip(top, bottom)) + (255,)
        image.paste(row, (0, y, size, y + 1))
    return image


def centered(canvas: Image.Image, picture: Image.Image) -> Image.Image:
    x = (canvas.width - picture.width) // 2
    y = (canvas.height - picture.height) // 2
    canvas.alpha_composite(picture, (x, y))
    return canvas


# Full icon (iOS and old Android): yellow with the mark.
centered(gradient(1024), mark(600, INK)).convert("RGB").save(BRAND / "icon_master.png")
# Adaptive icon: the mark inside the 66% safe zone.
centered(Image.new("RGBA", (1152, 1152)), mark(520, INK)).save(BRAND / "icon_foreground.png")
centered(Image.new("RGBA", (1152, 1152)), mark(520, WHITE)).save(BRAND / "icon_monochrome.png")
print("icons rendered")
