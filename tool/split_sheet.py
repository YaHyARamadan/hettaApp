"""Splits a Gemini product sheet (3 columns x 2 rows on white) into cut-out PNGs.

Usage: python tool/split_sheet.py SHEET.jpg name1 name2 name3 name4 name5 name6
Names fill the grid left to right, top to bottom. Output goes to
assets/images/products/<name>.png (white background removed, max 512 px).
"""

import sys
from collections import deque

from PIL import Image


def cutout(cell: Image.Image) -> Image.Image:
    w, h = cell.size
    px = cell.load()
    seen = bytearray(w * h)
    queue = deque((x, y) for x in range(w) for y in (0, h - 1))
    queue.extend((x, y) for y in range(h) for x in (0, w - 1))
    while queue:
        x, y = queue.popleft()
        if x < 0 or y < 0 or x >= w or y >= h or seen[y * w + x]:
            continue
        seen[y * w + x] = 1
        p = px[x, y]
        if not (p[0] > 232 and p[1] > 232 and p[2] > 232):
            continue
        px[x, y] = (255, 255, 255, 0)
        queue.extend([(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)])
    cell = cell.crop(cell.split()[3].getbbox())
    cell.thumbnail((512, 512))
    return cell


def main() -> None:
    sheet, *names = sys.argv[1:]
    assert len(names) == 6, "give six names"
    im = Image.open(sheet).convert("RGBA")
    width, height = im.size
    for index, name in enumerate(names):
        row, col = divmod(index, 3)
        cell = im.crop(
            (
                col * width // 3,
                row * height // 2,
                (col + 1) * width // 3,
                (row + 1) * height // 2,
            )
        )
        out = cutout(cell)
        out.save(f"assets/images/products/{name}.png", optimize=True)
        print(name, out.size)


if __name__ == "__main__":
    main()
