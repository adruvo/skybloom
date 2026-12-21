"""Puts screenshots into one contact sheet for looking at.

Usage: python tools/contact_sheet.py OUT.png COLUMNS WIDTH IMAGE...
Needs: pip install pillow
"""

import os
import sys

from PIL import Image, ImageDraw


def main() -> None:
    out, columns, width = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
    pictures = [(os.path.basename(path), Image.open(path).convert("RGB")) for path in sys.argv[4:]]
    height = round(width * pictures[0][1].height / pictures[0][1].width)
    rows = (len(pictures) + columns - 1) // columns
    sheet = Image.new("RGB", (columns * width, rows * height))
    draw = ImageDraw.Draw(sheet)
    for index, (name, picture) in enumerate(pictures):
        place = (index % columns * width, index // columns * height)
        sheet.paste(picture.resize((width, height), Image.LANCZOS), place)
        draw.text((place[0] + 6, place[1] + 4), name, fill=(255, 255, 255))
    sheet.save(out)


if __name__ == "__main__":
    main()
