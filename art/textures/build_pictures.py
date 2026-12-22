"""Paints the surfaces that exist once and do not tile: the top of Ilse's bench, the slate
she worked on, and her papers. The model scripts lay them out with uv from 0 to 1.

Usage: python art/textures/build_pictures.py assets/textures [name ...]
Needs: pip install numpy pillow
"""

import math
import os
import sys

import numpy as np
from build_textures import hexa, mix, normal_map, save
from PIL import Image, ImageDraw, ImageFilter, ImageFont

FONTS = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "assets", "fonts")
HAND = os.path.join(FONTS, "Caveat-Variable.ttf")
INK = (38, 44, 66)
PENCIL = (92, 86, 80)


def noise(rng, wide, high, across, down, octaves=4, gain=0.55):
    """Smooth noise of any picture size, 0 to 1."""
    total, weight, amount = np.zeros((high, wide)), 0.0, 1.0
    for octave in range(octaves):
        cells = (min(max(int(across * 2**octave), 2), wide), min(max(int(down * 2**octave), 2), high))
        grid = Image.fromarray(rng.random((cells[1], cells[0])).astype(np.float32))
        total += np.clip(np.asarray(grid.resize((wide, high), Image.BICUBIC)), 0, 1) * amount
        weight += amount
        amount *= gain
    return total / weight


def mask(wide, high, paint, blur=0.0):
    """What `paint(draw)` leaves on an empty sheet, 0 to 1."""
    sheet = Image.new("L", (wide, high), 0)
    paint(ImageDraw.Draw(sheet))
    if blur > 0:
        sheet = sheet.filter(ImageFilter.GaussianBlur(blur))
    return np.asarray(sheet).astype(np.float32) / 255


def over(colour, tone, amount):
    amount = np.clip(amount, 0, 1)[..., None]
    return colour * (1 - amount) + np.array(tone) * amount


def benchtop(rng):
    """2.9 by 1.06 metres: four old boards with every shell of thirty years on them."""
    wide, high, boards = 3584, 1312, 4
    y = np.arange(high)[:, None] / high * boards
    board = np.minimum(y.astype(int), boards - 1)
    inside = y - board
    warp = noise(rng, wide, high, 3, 10, 4)
    shift, tone = rng.random(boards) * 40, rng.random(boards)
    phase = (y * 15.0 + warp * 7.5 + shift[board]) % 1.0
    rings = (1 - phase**3) * (np.clip(phase / 0.08, 0, 1) * 0.6 + 0.4)
    fibre = noise(rng, wide, high, 26, 640, 2)
    pores = np.clip((noise(rng, wide, high, 240, 900, 1) - 0.72) * 5, 0, 1)
    grain = rings * 0.45 + fibre * 0.6 - pores * 0.4
    colour = mix(hexa("33271f"), hexa("85705a"), np.clip(grain * 0.7 + tone[board] * 0.28 - 0.1, 0, 1))
    # Hands and boxes have polished the middle and greyed it.
    x = np.linspace(-1.45, 1.45, wide)[None, :]
    z = np.linspace(-0.53, 0.53, high)[:, None]
    worn = np.exp(-((x / 0.75) ** 2) - ((z + 0.1) / 0.4) ** 2) * noise(rng, wide, high, 14, 6, 5) * 1.7
    colour = over(colour, hexa("9a8a78"), worn * 0.42)
    height = grain * 0.16
    rough = 0.72 + 0.16 * grain - 0.24 * worn
    dirt = np.clip(noise(rng, wide, high, 9, 4, 6) * 2.3 - 1.15, 0, 1)
    colour = over(colour, hexa("1c1613"), dirt * 0.55)
    colour, height, rough = _scars(rng, colour, height, rough)
    gap = np.clip(np.minimum(inside, 1 - inside) * high / boards / 4.5, 0, 1) * np.ones((1, wide))
    colour *= (0.16 + 0.84 * gap)[..., None]
    return colour, height + gap * 0.7, rough, 4.0


def _scars(rng, colour, height, rough):
    high, wide = height.shape
    metre = wide / 2.9

    def at(x, z):
        return (x + 1.45) * metre, (z + 0.53) * metre

    def near():
        return at(rng.normal(0, 0.5), rng.normal(0.02, 0.24))

    def cuts(draw):
        for _ in range(330):
            x, y = near()
            a, long = rng.normal(0.4, 0.8), rng.uniform(10, 150)
            draw.line([(x, y), (x + math.cos(a) * long, y + math.sin(a) * long)], int(rng.uniform(60, 230)), 1)

    def burns(draw):
        for x, z, r in ((-0.31, 0.29, 0.03), (0.27, -0.4, 0.042), (0.2, 0.33, 0.017), (-0.57, -0.28, 0.024), (0.74, 0.12, 0.036)):
            for _ in range(14):
                px, py = at(x + rng.normal(0, r * 0.35), z + rng.normal(0, r * 0.35))
                k = r * metre * rng.uniform(0.3, 0.75)
                draw.ellipse([px - k, py - k, px + k, py + k], 255)

    def cups(draw):
        for x, z, r in ((-0.42, -0.36, 0.041), (-0.385, -0.33, 0.041), (0.55, 0.3, 0.038)):
            px, py = at(x, z)
            k = r * metre
            start = rng.uniform(0, 360)
            draw.arc([px - k, py - k, px + k, py + k], start, start + 300, 190, 5)

    def sums(draw):
        font = ImageFont.truetype(HAND, 74)
        for x, z, text in ((0.3, 0.36, "7 x 17 = 119"), (-0.7, 0.36, "240 : 2"), (0.86, -0.2, "4.6 s")):
            draw.text(at(x, z), text, 200, font)

    def notches(draw):
        for step in range(59):
            px, _ = at(-1.45 + step * 0.05, 0)
            long = 34 if step % 2 == 0 else 20
            draw.line([(px, high - long), (px, high)], 230, 4)

    colour = over(colour, hexa("0d0a09"), mask(wide, high, burns, 15) * 0.72)
    colour = over(colour, hexa("5a3a24"), mask(wide, high, burns, 40) * 0.6)
    lines = mask(wide, high, cuts, 0.6)
    colour = over(colour, hexa("bba88f"), lines * 0.42)
    colour = over(colour, hexa("2a1b12"), mask(wide, high, cups, 2.2) * 0.75)
    colour = over(colour, hexa("0f0c0a"), mask(wide, high, notches, 0.8) * 0.8)
    chalk = mask(wide, high, sums, 0.8) * np.clip(noise(rng, wide, high, 500, 190, 2) * 2.2 - 0.5, 0, 1)
    colour = over(colour, hexa("d8d6cc"), chalk * 0.62)
    # Thirty years of coloured powder.
    for powder, count in (("7d2a24", 520), ("2c5a86", 520), ("4d7a3c", 340), ("8b7a2e", 380), ("5a4180", 300), ("a9adb0", 620)):

        def dust(draw, count=count):
            cx, cy = rng.normal(0, 0.42), rng.normal(0.02, 0.2)
            for index in range(count):
                x, y = at(cx + rng.normal(0, 0.09), cy + rng.normal(0, 0.05)) if index % 3 else near()
                k = abs(rng.normal(0, 1.5)) + 0.5
                draw.ellipse([x - k, y - k, x + k, y + k], int(rng.uniform(90, 255)))

        colour = over(colour, hexa(powder), mask(wide, high, dust, 0.5) * 0.85)
        colour = over(colour, hexa(powder), mask(wide, high, dust, 26) * 0.8)
    return colour, height - lines * 0.5, rough


def slate(rng):
    """0.68 metres square. Pale rings of old chalk show where the bowl has always stood."""
    side = 1536
    y, x = np.mgrid[0:side, 0:side] / side * 2 - 1
    r = np.hypot(x, y)
    cloud, fine = noise(rng, side, side, 4, 4, 6), noise(rng, side, side, 300, 300, 2)
    layers = noise(rng, side, side, 3, 40, 4)
    colour = mix(hexa("1c262d"), hexa("33444e"), np.clip(cloud * 0.7 + fine * 0.35 - 0.05, 0, 1))
    wiped = np.clip(noise(rng, side, side, 3, 5, 5) * 2.0 - 0.75, 0, 1) * np.clip(1.25 - r, 0, 1)
    colour = over(colour, hexa("8d9a9d"), wiped * 0.2)

    def rings(draw):
        middle = side / 2
        for away, light in ((0.47, 70), (0.72, 120), (0.735, 60)):
            k = away * middle
            draw.ellipse([middle - k, middle - k, middle + k, middle + k], outline=light, width=4)
        for tick in range(48):
            a = math.tau * tick / 48
            long = 0.05 if tick % 4 == 0 else 0.025
            draw.line([(middle + math.cos(a) * middle * k, middle + math.sin(a) * middle * k) for k in (0.735, 0.735 + long)], 120, 4)

    chalk = mask(side, side, rings, 1.0) * np.clip(noise(rng, side, side, 420, 420, 2) * 2.4 - 0.6, 0, 1)
    colour = over(colour, hexa("c9cfcb"), chalk * 0.8)

    def scratches(draw):
        for _ in range(120):
            px, py, a, long = rng.uniform(0, side), rng.uniform(0, side), rng.uniform(0, 6.28), rng.uniform(20, 260)
            draw.line([(px, py), (px + math.cos(a) * long, py + math.sin(a) * long)], int(rng.uniform(40, 170)), 1)

    lines = mask(side, side, scratches, 0.5)
    colour = over(colour, hexa("6d7d84"), lines * 0.5)
    return colour, layers * 0.35 + fine * 0.12 - lines * 0.3, 0.58 + 0.22 * fine + 0.2 * wiped, 3.0


SHEET = (1024, 682)


def _paper(rng, base="d9c8a4"):
    wide, high = SHEET
    pulp, specks = noise(rng, wide, high, 9, 6, 6), noise(rng, wide, high, 400, 300, 2)
    colour = mix(hexa(base), hexa("9c7f55"), np.clip(pulp * 1.5 - 0.62, 0, 1) * 0.6) * (0.94 + 0.09 * specks)[..., None]
    y, x = np.mgrid[0:high, 0:wide]
    edge = np.minimum(np.minimum(x, wide - x), np.minimum(y, high - y)) / 60
    colour = over(colour, hexa("7a5c38"), np.exp(-edge * 2.2) * 0.5)
    return Image.fromarray((np.clip(colour, 0, 1) * 255).astype(np.uint8))


def _wobbly(rng, points, amount=1.6):
    return [(x + rng.normal(0, amount), y + rng.normal(0, amount)) for x, y in points]


def _circle(cx, cy, r, count=60):
    return [(cx + math.cos(math.tau * s / count) * r, cy + math.sin(math.tau * s / count) * r) for s in range(count + 1)]


def _sheet_shell(rng):
    """A shell cut open, as Ilse drew it for herself: casing, stars in rings, the burst in the
    middle, the fuse below."""
    paper = _paper(rng)
    draw = ImageDraw.Draw(paper)
    cx, cy = 350, 330
    for r, width in ((262, 5), (240, 3), (152, 2), (72, 2)):
        for _ in range(2):
            draw.line(_wobbly(rng, _circle(cx, cy, r), 1.3), INK, width)
    for r, count, tone in ((214, 26, (150, 70, 40)), (126, 15, (44, 88, 110)), (0, 1, (90, 80, 60))):
        for index in range(count):
            a = math.tau * index / count
            x, y, k = cx + math.cos(a) * r, cy + math.sin(a) * r, 17
            draw.ellipse([x - k, y - k, x + k, y + k], tone, INK, 2)
    draw.line(_wobbly(rng, [(cx, cy + 72), (cx + 4, cy + 200), (cx - 2, cy + 300), (cx + 40, cy + 335)]), INK, 6)
    font = ImageFont.truetype(HAND, 58)
    for index, y in enumerate((120, 250, 380, 510)):
        far = (cx + (214, 126, 60, 8)[index] * 0.86, cy + (-120, -40, 20, 230)[index])
        draw.line(_wobbly(rng, [far, (660, y + 34)]), PENCIL, 3)
        draw.text((676, y), "%d." % (index + 1), INK, font)
        draw.line(_wobbly(rng, [(740 + s * 22, y + 40 + 6 * math.sin(s * 1.9)) for s in range(10 - index)], 2.5), INK, 4)
    return paper


def _sheet_blooms(rng):
    """Four blooms in coloured pencil."""
    paper = _paper(rng, "e0d3b6")
    draw = ImageDraw.Draw(paper)
    spots = [(190, 180, 130, (176, 74, 46)), (520, 200, 120, (46, 92, 140)), (820, 210, 140, (150, 118, 40)), (330, 490, 120, (92, 62, 130)), (690, 500, 130, (60, 110, 70))]
    for number, (cx, cy, size, tone) in enumerate(spots):
        for index in range(44 if number != 1 else 26):
            a = math.tau * index / (44 if number != 1 else 26) + rng.normal(0, 0.03)
            near, far = (0.15, 1.0) if number != 1 else (0.88, 1.0)
            line = []
            for step in range(8):
                k = near + (far - near) * step / 7
                sag = (k**2) * size * (0.75 if number == 2 else 0.12)
                line.append((cx + math.cos(a) * k * size, cy + math.sin(a) * k * size * (0.7 if number == 2 else 1) + sag))
            draw.line(_wobbly(rng, line, 1.0), tone, 3)
            x, y = line[-1]
            draw.ellipse([x - 4, y - 4, x + 4, y + 4], tone)
    return paper


def _sheet_letter(rng):
    """Handwriting too small and too fast to read, two coffee drops, a fold."""
    paper = _paper(rng, "e4dbc4")
    draw = ImageDraw.Draw(paper)
    for row in range(13):
        x, y = 90, 70 + row * 42
        end = 930 - (0 if row % 5 else 300) - rng.uniform(0, 90)
        while x < end:
            word = rng.uniform(30, 110)
            points = [(x + s * 5.5, y + math.sin(s * rng.uniform(1.3, 2.2)) * rng.uniform(5, 11) - (13 if rng.random() < 0.14 else 0)) for s in range(int(word / 5.5))]
            if len(points) > 1:
                draw.line(points, INK, 3)
            x += word + 20
    draw.line([(0, 344), (1024, 338)], (150, 128, 96), 3)
    return paper


def _sheet_map(rng):
    """The bay: shore, pier, the island with the light, and the way of the ferry."""
    paper = _paper(rng, "c9c6a8")
    draw = ImageDraw.Draw(paper)
    water = [(0, 210), (150, 260), (300, 250), (410, 320), (520, 330), (640, 290), (760, 330), (900, 270), (1024, 300), (1024, 682), (0, 682)]
    draw.polygon(water, (126, 160, 162))
    draw.line(water[:9], (52, 62, 60), 6)
    for step in range(1, 5):
        draw.line([(x, y + step * 26 + 5 * math.sin(x * 0.02 + step)) for x, y in water[:9]], (96, 134, 140), 2)
    draw.line([(500, 328), (500, 440)], (70, 50, 36), 9)
    draw.ellipse([700, 480, 840, 560], (176, 172, 140), (52, 62, 60), 5)
    draw.polygon([(760, 500), (780, 500), (775, 455), (765, 455)], (150, 52, 40))
    for step in range(16):
        x = 505 + step * 28
        draw.line([(x, 450 + step * 13), (x + 15, 457 + step * 13)], (150, 52, 40), 5)
    for index in range(46):
        x, y = rng.uniform(20, 1000), rng.uniform(20, 200)
        draw.rectangle([x, y, x + rng.uniform(14, 40), y + rng.uniform(12, 26)], (150, 116, 88), (80, 60, 46), 2)
    draw.line(_wobbly(rng, _circle(500, 520, 62)), (160, 44, 34), 6)
    return paper


def _sheet_poster(rng):
    """A printed poster of a show long ago, two inks and no words: the pier under a bloom."""
    wide, high = SHEET
    paper = Image.new("RGB", SHEET, (22, 44, 62))
    draw = ImageDraw.Draw(paper)
    for index in range(56):
        a = math.tau * index / 56
        for step in range(9):
            k = 60 + step * 27
            x, y = 512 + math.cos(a) * k, 270 + math.sin(a) * k + step * step * 0.9
            r = 3 + step * 0.9
            draw.ellipse([x - r, y - r, x + r, y + r], (226, 150, 62) if index % 2 else (232, 208, 150))
    draw.rectangle([0, 560, wide, high], (12, 26, 38))
    for x in range(0, wide, 74):
        tall = 34 + 40 * ((x * 7) % 5) / 4
        draw.polygon([(x, 562), (x, 562 - tall), (x + 34, 540 - tall), (x + 66, 562 - tall), (x + 66, 562)], (12, 26, 38))
        draw.rectangle([x + 26, 575 - tall, x + 36, 590 - tall], (232, 208, 150))
    draw.rectangle([14, 14, wide - 15, high - 15], outline=(232, 208, 150), width=7)
    worn = np.asarray(paper).astype(np.float32) / 255
    worn = over(worn, hexa("c8b48c"), np.clip(noise(rng, wide, high, 12, 9, 6) * 3.4 - 2.05, 0, 1) * 0.75)
    return Image.fromarray((np.clip(worn, 0, 1) * 255).astype(np.uint8))


def _sheet_table(rng):
    """A printed tide table with one evening circled."""
    paper = _paper(rng, "d6d2c2")
    draw = ImageDraw.Draw(paper)
    font = ImageFont.truetype(os.path.join(FONTS, "AlegreyaSans-Regular.ttf"), 34)
    for row in range(14):
        y = 44 + row * 44
        draw.line([(50, y), (974, y)], (120, 112, 98), 2)
        for column in range(8):
            if row < 13:
                text = str(row + 1) if column == 0 else "%d.%02d" % (rng.integers(0, 24), rng.integers(0, 60))
                draw.text((64 + column * 116, y + 3), text, (60, 56, 52), font)
    for column in range(9):
        draw.line([(50 + column * 115.5, 44), (50 + column * 115.5, 616)], (120, 112, 98), 2)
    draw.line(_wobbly(rng, [(cx, cy * 0.4 + 195) for cx, cy in _circle(462, 330, 74)], 2), (168, 44, 34), 7)
    return paper


def papers(rng):
    """Six sheets in two columns and three rows. Order as in kit.SHEETS."""
    atlas = Image.new("RGB", (SHEET[0] * 2, SHEET[1] * 3))
    for index, make in enumerate((_sheet_shell, _sheet_blooms, _sheet_letter, _sheet_map, _sheet_poster, _sheet_table)):
        atlas.paste(make(rng), (index % 2 * SHEET[0], index // 2 * SHEET[1]))
    colour = np.asarray(atlas).astype(np.float32) / 255
    creases = noise(rng, atlas.width, atlas.height, 16, 16, 6)
    return colour, creases, 0.86 + 0.08 * creases, 2.0


RECIPES = {"benchtop": benchtop, "slate_work": slate, "papers": papers}


def main():
    out, names = sys.argv[1], sys.argv[2:] or list(RECIPES)
    for name in names:
        colour, height, rough, strength = RECIPES[name](np.random.default_rng(sum(name.encode()) * 7919))
        save(os.path.join(out, f"{name}_colour.jpg"), colour)
        half = Image.fromarray(height.astype(np.float32)).resize((height.shape[1] // 2, height.shape[0] // 2), Image.BOX)
        save(os.path.join(out, f"{name}_normal.png"), normal_map(np.asarray(half), strength))
        save(os.path.join(out, f"{name}_rough.jpg"), rough)
        print("painted", name)


if __name__ == "__main__":
    main()
