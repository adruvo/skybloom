"""The word Skybloom, drawn for this game: one broad nib, no typeface.

Every letter is a few strokes of the same soft nib, written down as curves. The two o say what the
game is about: the first is an open shell with stars laid in a ring, the second the same ring in
the sky. Units: the small letters are 100 high, the base line is at 0, up is positive.
"""

import math

from PIL import Image, ImageDraw, ImageFilter

NIB = (31.0, 23.0)
NIB_ANGLE = math.radians(28.0)
STEPS = 46
TOP = 172.0
BOTTOM = -70.0
MARGIN = 22.0
CREAM = (255, 243, 218)
AMBER = (255, 190, 104)
PETALS = 12
COPPER = (222, 134, 66)

# A stroke is a start point and cubic curves (six numbers each) or lines (two numbers).
LETTERS = {
    "S": (
        [
            [(82, 126), (74, 143, 60, 151, 43, 151), (20, 151, 5, 136, 5, 116),
             (5, 93, 24, 85, 46, 77), (71, 68, 91, 58, 91, 35), (91, 12, 71, 0, 45, 0),
             (22, 0, 6, 11, 0, 30)],
        ],
        92,
    ),
    "k": (
        [
            [(0, 162), (0, 0)],
            [(60, 99), (52, 74, 30, 58, 3, 52)],
            [(20, 57), (44, 55, 40, 1, 72, 2)],
        ],
        72,
    ),
    "y": (
        [
            [(0, 99), (0, 48), (0, 16, 14, 1, 34, 1), (55, 1, 69, 18, 69, 42)],
            [(69, 99), (69, -4), (69, -36, 50, -51, 27, -51), (14, -51, 4, -46, -3, -38)],
        ],
        69,
    ),
    "b": (
        [
            [(0, 162), (0, 48)],
            [(0, 50), (0, 82, 18, 100, 41, 100), (66, 100, 82, 78, 82, 50), (82, 22, 66, 0, 41, 0),
             (18, 0, 0, 18, 0, 50)],
        ],
        82,
    ),
    "l": ([[(0, 162), (0, 28), (0, 8, 9, 0, 24, 2)]], 20),
    "o": (
        [
            [(43, 100), (17, 100, 0, 78, 0, 50), (0, 22, 17, 0, 43, 0), (69, 0, 86, 22, 86, 50),
             (86, 78, 69, 100, 43, 100)],
        ],
        86,
    ),
    "m": (
        [
            [(0, 99), (0, 0)],
            [(0, 58), (4, 84, 16, 100, 34, 100), (52, 100, 59, 86, 59, 66), (59, 0)],
            [(59, 58), (63, 84, 76, 100, 94, 100), (112, 100, 119, 86, 119, 66), (119, 0)],
        ],
        119,
    ),
}
WORD = [("S", 41), ("k", 36), ("y", 43), ("b", 41), ("l", 34), ("ring", 26), ("bloom", 36), ("m", 0)]


def _along(stroke):
    """Points of a stroke, close enough to each other for the nib to leave no gaps."""
    here = stroke[0]
    points = [here]
    for part in stroke[1:]:
        if len(part) == 2:
            for i in range(1, STEPS + 1):
                t = i / STEPS
                points.append((here[0] + (part[0] - here[0]) * t, here[1] + (part[1] - here[1]) * t))
            here = part
            continue
        a, b, c = part[0:2], part[2:4], part[4:6]
        for i in range(1, STEPS + 1):
            t = i / STEPS
            u = 1.0 - t
            points.append(tuple(
                u**3 * here[k] + 3 * u * u * t * a[k] + 3 * u * t * t * b[k] + t**3 * c[k]
                for k in (0, 1)
            ))
        here = c
    return points


def width():
    total = 0.0
    for name, gap in WORD:
        total += _advance(name) + gap
    return total + MARGIN * 2.0 + NIB[0]


def _advance(name):
    return LETTERS["o"][1] + 8.0 if name in ("ring", "bloom") else LETTERS[name][1]


class Sheet:
    """A mask at some scale, with the origin of the word on it."""

    def __init__(self, scale):
        self.scale = scale
        size = (math.ceil(width() * scale), math.ceil((TOP - BOTTOM + MARGIN) * scale))
        self.mask = Image.new("L", size, 0)
        self.pen = ImageDraw.Draw(self.mask)

    def at(self, x, y):
        return ((x + MARGIN + NIB[0] / 2) * self.scale, (TOP + MARGIN / 2 - y) * self.scale)

    def nib(self, x, y):
        cx, cy = self.at(x, y)
        outline = []
        for i in range(72):
            a = i / 72 * math.tau
            px, py = NIB[0] / 2 * math.cos(a), NIB[1] / 2 * math.sin(a)
            outline.append((
                cx + (px * math.cos(NIB_ANGLE) - py * math.sin(NIB_ANGLE)) * self.scale,
                cy - (px * math.sin(NIB_ANGLE) + py * math.cos(NIB_ANGLE)) * self.scale,
            ))
        self.pen.polygon(outline, fill=255)

    def dot(self, x, y, radius, light=255):
        cx, cy = self.at(x, y)
        r = radius * self.scale
        self.pen.ellipse((cx - r, cy - r, cx + r, cy + r), fill=light)

    def petal(self, cx, cy, angle, inner, outer, wide):
        """A spark: a thread at the middle that swells to a round head."""
        for i in range(STEPS):
            t = i / (STEPS - 1)
            r = inner + (outer - inner) * t
            self.dot(cx + math.cos(angle) * r, cy + math.sin(angle) * r, wide * (0.32 + 0.68 * t**1.6))


def draw(scale):
    """Masks of the letters, of the shell that is the first o and of its stars, and of the bloom."""
    parts = {name: Sheet(scale) for name in ("letters", "shell", "stars", "bloom")}
    x = 0.0
    for name, gap in WORD:
        if name == "ring":
            cx, cy, r = x + 47.0, 50.0, 57.0
            parts["shell"].dot(cx, cy, r)
            parts["shell"].dot(cx, cy, 23.0, 0)
            for i in range(PETALS):
                a = i / PETALS * math.tau + math.pi / 2
                parts["stars"].dot(cx + math.cos(a) * 40.5, cy + math.sin(a) * 40.5, 8.4)
        elif name == "bloom":
            cx, cy = x + 47.0, 50.0
            for i in range(PETALS):
                a = i / PETALS * math.tau + math.pi / 2
                parts["bloom"].petal(cx, cy, a, 21.0, 53.0, 9.6)
        else:
            for stroke in LETTERS[name][0]:
                for px, py in _along(stroke):
                    parts["letters"].nib(x + px, py)
        x += _advance(name) + gap
    return {name: sheet.mask for name, sheet in parts.items()}


def lettering(wide, glow=0.0):
    """The word as a picture with alpha, `wide` pixels across. glow: light around the bloom."""
    scale = wide * 3 / width()
    masks = draw(scale)
    size = masks["letters"].size
    picture = Image.new("RGBA", size, (*CREAM, 0))
    for name, colour in (("letters", CREAM), ("shell", COPPER), ("stars", CREAM), ("bloom", AMBER)):
        picture.paste((*colour, 255), mask=masks[name])
    small = (wide, round(size[1] * wide / size[0]))
    picture = picture.resize(small, Image.LANCZOS)
    if glow <= 0.0:
        return picture
    light = masks["bloom"].resize(small, Image.LANCZOS).filter(ImageFilter.GaussianBlur(wide * 0.02))
    under = Image.new("RGBA", small, (*AMBER, 0))
    under.putalpha(light.point(lambda value: min(int(value * glow), 255)))
    return Image.alpha_composite(under, picture)
