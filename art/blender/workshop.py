"""Ilse's workshop: the room with the hatch to the harbour, the bench, and every tool the
hands use. Static things are joined; what moves in the game is its own object with its
origin where the hand holds it.

Usage: blender -b --factory-startup -P art/blender/workshop.py -- assets/models
Origin: floor in front of the middle of the bench. The hatch lies along +y.
"""

import math
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit  # noqa: E402
from comforts import build_comforts  # noqa: E402
from furniture import barrel, build_jar, coil, crate, rack  # noqa: E402

TOP = 0.95  # bench top
WALL = 0.78  # distance to the hatch wall
SILL = 1.17


def build_room():
    part = kit.Part("Room")
    for index in range(22):
        part.box((0.29, 5.6, 0.05), (-3.05 + index * 0.295, -1.6, -0.025), "oak", 0.006, segments=1)
    # Hatch wall: boards below, plaster above and beside the opening.
    part.box((6.6, 0.14, SILL), (0, WALL + 0.07, SILL / 2), "oak", 0.01)
    for side in (-1, 1):
        part.box((2.1, 0.14, 1.75), (side * 2.23, WALL + 0.07, SILL + 0.87), "whitewash", 0.01)
        part.box((0.16, 0.24, 1.42), (side * 1.24, WALL + 0.04, SILL + 0.62), "dark_oak", 0.015)
        part.box((0.14, 5.6, 2.95), (side * 3.2, -1.6, 1.45), "whitewash", 0.01)
        part.box((0.18, 0.2, 2.9), (side * 3.05, WALL - 0.05, 1.45), "dark_oak", 0.02)
    part.box((6.6, 0.14, 0.62), (0, WALL + 0.07, 2.76), "whitewash", 0.01)
    part.box((2.9, 0.26, 0.2), (0, WALL + 0.03, SILL + 1.36), "dark_oak", 0.02)
    part.box((2.78, 0.46, 0.055), (0, WALL + 0.09, SILL + 0.02), "bench", 0.012)
    part.box((6.6, 5.6, 0.1), (0, -1.6, 2.98), "dark_oak", 0.01)
    for y in (0.35, -0.75, -1.85):
        part.box((6.4, 0.16, 0.2), (0, y, 2.84), "dark_oak", 0.02)
    # Shutters stand open outside; a small roof keeps the rain off the counter.
    for side in (-1, 1):
        part.box((0.05, 0.62, 1.3), (side * 1.3, WALL + 0.46, SILL + 0.66), "paint_green", 0.01, (0, 0, side * -14))
    part.box((3.3, 1.1, 0.06), (0, WALL + 0.62, 2.62), "shingles", 0.015, (-17, 0, 0))
    part.done()


def build_ground():
    """The quay in front of the hatch, out to the pier."""
    part = kit.Part("Terrace")
    part.box((60, 13, 0.6), (0, WALL + 6.7, -0.42), "stone", 0.05)
    for side in (-1, 1):
        part.lathe([(0.19, 0), (0.16, 0.12), (0.15, 0.5), (0.24, 0.58), (0.2, 0.7), (0, 0.72)], (side * 2.6, WALL + 8, -0.12), "iron", 14)
    for x, y, s in ((2.35, 1.75, 0.5), (2.9, 2.05, 0.42), (-2.5, 1.8, 0.46)):
        crate(part, (x, y, -0.12), s)
    barrel(part, (-3.2, 2.2, -0.12), 0.8)
    part.done()


def build_bench():
    part = kit.Part("Bench")
    for index in range(4):
        part.box((2.9, 0.262, 0.07), (0, -0.36 + index * 0.265, TOP - 0.035), "bench", 0.008)
    part.box((2.8, 0.05, 0.14), (0, -0.44, TOP - 0.14), "dark_oak", 0.01)
    for x in (-1.3, 1.3):
        for y in (-0.38, 0.42):
            part.box((0.11, 0.11, TOP - 0.07), (x, y, (TOP - 0.07) / 2), "dark_oak", 0.015)
    part.box((2.8, 0.05, 0.09), (0, 0.545, TOP + 0.045), "dark_oak", 0.01)
    part.done()
    # The turntable in the middle that holds the shell.
    table = kit.Part("Turntable")
    table.lathe([(0, 0), (0.16, 0), (0.17, 0.012), (0.17, 0.02), (0.08, 0.03), (0.075, 0.04), (0.0, 0.04)], (0, 0, 0), "brass", 48)
    table.lathe([(0.105, 0.045), (0.115, 0.05), (0.118, 0.062), (0.108, 0.066), (0.1, 0.06), (0.105, 0.045)], (0, 0, 0), "rope", 40)
    table.done((0, 0, TOP))


def build_shelves(rng):
    """Boards for the jars of the player: three on each side of the hatch, and one for
    casings. They start nearly empty; the game puts up what has been bought."""
    part = kit.Part("Shelves")
    for side in (-1, 1):
        rack(part, (side * 2.12, WALL, 0), 1.36, (1.42, 1.78, 2.14))
        rack(part, (side * 2.12, WALL, 0), 1.36, (0.62,), 0.36, "dark_oak")
        x = side * 2.12 - 0.56
        for _ in range(9):
            thick, high = rng.uniform(0.02, 0.04), rng.uniform(0.15, 0.2)
            part.box((thick, 0.14, high), (x + thick / 2, WALL - 0.12, 2.158 + high / 2), rng.choice(("paint_red", "paint_blue", "paint_green", "kraft")), 0.004)
            x += thick + 0.002
    # A side table for what people leave here.
    part.box((0.62, 1.3, 0.05), (-2.62, -0.62, 0.86), "oak", 0.01)
    for x in (-2.87, -2.37):
        for y in (-0.06, -1.18):
            part.box((0.07, 0.07, 0.84), (x, y, 0.42), "dark_oak", 0.01)
    part.box((0.5, 1.2, 0.03), (-2.62, -0.62, 0.3), "oak", 0.006)
    coil(part, (2.98, 0.1, 1.75), 0.15, 4)
    part.done()


def build_keepsakes():
    """One object for each thing somebody can leave in the workshop. Hidden until it is
    given. The names end in the ids of src/data/keepsakes.gd."""
    book = kit.Part("Keep_PRICE_BOOK")
    for index, (dx, turn) in enumerate(((0.0, 3), (0.012, -2), (-0.006, 1))):
        book.box((0.2, 0.003, 0.3), (dx, -0.004 * index, 0), "paper", 0.0008, (0, turn, 0), 1)
    for row in range(9):
        book.box((0.12 - 0.02 * (row % 3), 0.001, 0.006), (-0.012, -0.0105, 0.1 - row * 0.024), "ink", 0, segments=1)
        book.box((0.018, 0.001, 0.006), (0.068, -0.0105, 0.1 - row * 0.024), "paint_red", 0, segments=1)
    book.lathe([(0, 0.012), (0.009, 0.01), (0.007, 0.0), (0, 0)][::-1], (0, -0.012, 0.135), "brass", 12, (90, 0, 0))
    book.done((-1.24, WALL - 0.1, 1.92))

    grid = kit.Part("Keep_COOLING_RACK")
    for index in range(13):
        x = -0.2 + index * 0.0335
        grid.tube([(x, -0.15, 0.06 + 0.012 * math.sin(index * 0.5)), (x, 0.15, 0.06)], 0.0025, "steel", 6)
    for y in (-0.15, 0.0, 0.15):
        grid.tube([(-0.21, y, 0.062), (0.0, y, 0.056 if y else 0.05), (0.21, y, 0.064)], 0.004, "steel", 6)
    for x in (-0.2, 0.2):
        for y in (-0.15, 0.15):
            grid.tube([(x, y, 0.062), (x * 1.04, y * 1.04, 0.0)], 0.004, "steel", 6)
    for index in range(44):
        r = 0.0115
        grid.lathe([(0, -r), (r * 0.7, -r * 0.7), (r, 0), (r * 0.7, r * 0.7), (0, r)], (-0.185 + 0.037 * (index % 11), -0.11 + 0.07 * (index // 11), 0.076), "star_amber" if index % 3 else "star_white", 8)
    grid.done((-2.62, -0.3, 0.885), (0, 0, 84))

    stone = kit.Part("Keep_WALL_STONE")
    stone.box((0.42, 0.26, 0.2), (0, 0, 0.1), "stone", 0.045, (0, 3, 0), 3)
    stone.box((0.13, 0.006, 0.05), (0.02, -0.129, 0.115), "brass", 0.002)
    stone.done((2.35, -0.35, 0.0), (0, 0, -16))

    press = kit.Part("Keep_LEAF_PRESS")
    for z in (0.02, 0.075):
        press.box((0.3, 0.24, 0.026), (0, 0, z), "oak", 0.006)
    for z in (0.038, 0.046, 0.054):
        press.box((0.27, 0.21, 0.006), (0, 0, z), "paper", 0.001, segments=1)
    for x in (-0.12, 0.12):
        for y in (-0.09, 0.09):
            press.lathe([(0, 0), (0.007, 0), (0.007, 0.13), (0, 0.13)], (x, y, 0), "steel", 10)
            press.box((0.05, 0.012, 0.014), (x, y, 0.105), "brass", 0.004, (0, 0, 40 * x / 0.12 + y * 200))
    for a, leaf in ((20, "star_amber"), (75, "paint_red"), (140, "star_gold")):
        c, s = math.cos(math.radians(a)), math.sin(math.radians(a))
        press.prism([(0, 0), (0.03, 0.022), (0.075, 0.0), (0.03, -0.022)], 0.0015, (0.02 * c - 0.02, 0.02 * s, 0.09), leaf, 0, (90, 0, a))
    press.done((-2.62, -0.74, 0.885), (0, 0, 8))

    clock = kit.Part("Keep_MANTEL_CLOCK")
    clock.box((0.3, 0.12, 0.035), (0, 0, 0.0175), "dark_oak", 0.006)
    clock.lathe([(0, 0), (0.115, 0), (0.12, 0.008), (0.12, 0.092), (0.115, 0.1), (0, 0.1)], (0, 0.05, 0.145), "dark_oak", 40, (90, 0, 0))
    clock.box((0.23, 0.1, 0.12), (0, 0, 0.085), "dark_oak", 0.006)
    clock.lathe([(0, 0), (0.088, 0), (0.094, -0.006), (0.099, 0.0), (0.099, 0.008)], (0, -0.056, 0.145), "brass", 40, (90, 0, 0))
    clock.lathe([(0, 0.0), (0.086, 0.0)][::-1], (0, -0.0575, 0.145), "enamel", 40, (90, 0, 0))
    for hour in range(12):
        a = math.radians(hour * 30)
        clock.box((0.005, 0.002, 0.014 if hour % 3 else 0.02), (math.sin(a) * 0.072, -0.059, 0.145 + math.cos(a) * 0.072), "ink", 0, (0, hour * 30, 0), 1)
    clock.box((0.007, 0.002, 0.045), (-0.0215, -0.0605, 0.1505), "ink", 0, (0, -72, 0), 1)
    clock.box((0.005, 0.002, 0.066), (0, -0.0615, 0.178), "ink", 0, (0, 0, 0), 1)
    clock.done((2.62, WALL - 0.14, 2.158))

    bell = kit.Part("Keep_SHIPS_BELL")
    bell.lathe([(0.0, 0.2), (0.03, 0.198), (0.06, 0.18), (0.075, 0.12), (0.085, 0.06), (0.12, 0.005), (0.128, 0.0), (0.112, 0.004), (0.07, 0.07), (0, 0.17)][::-1], (0, 0, -0.27), "brass", 40)
    bell.lathe([(0.0865, 0.058), (0.089, 0.052), (0.092, 0.046)], (0, 0, -0.27), "ink", 40)
    bell.tube([(0, 0, -0.12), (0, 0, -0.29)], 0.006, "iron", 8)
    bell.lathe([(0, -0.02), (0.016, -0.014), (0.02, 0), (0.014, 0.014), (0, 0.018)], (0, 0, -0.29), "iron", 14)
    bell.tube([(0, 0, -0.3), (0.006, 0, -0.38), (-0.004, 0, -0.47)], 0.009, "rope", 8)
    bell.tube([(0, 0, -0.07), (0, 0, 0.0)], 0.011, "iron", 8)
    bell.done((0.94, 0.35, 2.74))

    stamp = kit.Part("Keep_TOWN_STAMP")
    stamp.box((0.13, 0.09, 0.02), (0, 0, 0.01), "ink", 0.004)
    stamp.box((0.115, 0.075, 0.004), (0, 0, 0.021), "paint_blue", 0.001)
    stamp.lathe([(0, 0), (0.026, 0), (0.028, 0.012), (0.014, 0.024), (0.01, 0.045), (0.02, 0.07), (0.018, 0.088), (0, 0.095)], (0.12, -0.02, 0), "dark_oak", 24)
    stamp.lathe([(0.0285, 0.001), (0.03, 0.004), (0.0285, 0.007)], (0.12, -0.02, 0), "brass", 24)
    stamp.done((-2.62, -1.08, 0.885), (0, 0, 12))

    frame = kit.Part("Keep_ILSES_BRUSH")
    frame.box((0.12, 0.014, 0.36), (0, 0, 0), "dark_oak", 0.004)
    frame.box((0.095, 0.004, 0.335), (0, -0.008, 0), "cloth_wine", 0.001, segments=1)
    frame.lathe([(0, 0), (0.008, 0.004), (0.016, 0.03), (0.012, 0.05)], (0, -0.022, -0.14), "rope", 12)
    frame.lathe([(0.013, 0.048), (0.013, 0.07), (0.008, 0.076), (0.011, 0.14), (0.005, 0.28), (0, 0.284)], (0, -0.022, -0.14), "oak", 12)
    frame.done((1.24, WALL - 0.09, 1.92))

    mortar = kit.Part("Keep_FIFTH_MORTAR")
    mortar.lathe([(0, 0.05), (0.125, 0.05), (0.13, 0.06), (0.13, 0.98), (0.146, 0.985), (0.146, 1.03), (0.112, 1.03), (0.112, 0.2), (0, 0.2)], (0, 0, 0), "steel", 40)
    for z in (0.3, 0.72):
        mortar.lathe([(0.131, z), (0.142, z + 0.006), (0.142, z + 0.034), (0.131, z + 0.04)], (0, 0, 0), "iron", 40)
    mortar.box((0.44, 0.44, 0.05), (0, 0, 0.025), "dark_oak", 0.008)
    for a in range(4):
        c, s = math.cos(math.radians(45 + a * 90)), math.sin(math.radians(45 + a * 90))
        mortar.tube([(c * 0.27, s * 0.27, 0.05), (c * 0.13, s * 0.13, 0.34)], 0.013, "iron", 8)
    mortar.done((1.98, -1.05, 0.0), (0, 0, 20))


def build_clutter(rng):
    """What lies about on the bench, clear of the middle."""
    part = kit.Part("Clutter")
    # Scales.
    part.lathe([(0, 0), (0.09, 0), (0.09, 0.012), (0.02, 0.03), (0.012, 0.05), (0.012, 0.3), (0.02, 0.31), (0, 0.33)], (0.98, 0.36, TOP), "brass", 24)
    part.tube([(0.8, 0.36, TOP + 0.27), (0.98, 0.36, TOP + 0.3), (1.16, 0.36, TOP + 0.285)], 0.007, "brass", 8)
    for x, z in ((0.8, 0.27), (1.16, 0.285)):
        part.lathe([(0, 0.0), (0.05, 0.008), (0.07, 0.024), (0.067, 0.024), (0.048, 0.012), (0, 0.005)], (x, 0.36, TOP + z - 0.17), "brass", 20)
        for a in range(3):
            c, s = math.cos(a * 2.094) * 0.066, math.sin(a * 2.094) * 0.066
            part.tube([(x + c, 0.36 + s, TOP + z - 0.147), (x, 0.36, TOP + z)], 0.0016, "brass", 4)
    # A tray of loose stars, a stack of paper plates, twine, a mug with brushes.
    part.box((0.36, 0.24, 0.012), (-0.95, 0.3, TOP + 0.006), "dark_oak", 0.004)
    for dx, dy, w, d in ((0, 0.115, 0.36, 0.012), (0, -0.115, 0.36, 0.012), (0.175, 0, 0.012, 0.24), (-0.175, 0, 0.012, 0.24)):
        part.box((w, d, 0.045), (-0.95 + dx, 0.3 + dy, TOP + 0.022), "dark_oak", 0.004)
    for _ in range(90):
        r = rng.uniform(0.008, 0.013)
        part.lathe([(0, -r), (r * 0.7, -r * 0.7), (r, 0), (r * 0.7, r * 0.7), (0, r)], (-0.95 + rng.uniform(-0.15, 0.15), 0.3 + rng.uniform(-0.09, 0.09), TOP + 0.02 + rng.uniform(0, 0.012)), rng.choice(("star_amber", "star_red", "star_green", "star_white")), 8)
    for index in range(7):
        part.lathe([(0, 0), (0.1, 0), (0.125, 0.012), (0.123, 0.014), (0.098, 0.003), (0, 0.003)], (1.0 + rng.uniform(-0.004, 0.004), 0.02, TOP + index * 0.0045), "paper", 32)
    part.lathe([(0, 0), (0.045, 0), (0.05, 0.02), (0.03, 0.05), (0.05, 0.08), (0.045, 0.1), (0, 0.1)], (-0.62, 0.44, TOP), "rope", 20)
    part.lathe([(0, 0), (0.042, 0), (0.046, 0.05), (0.044, 0.11), (0.04, 0.11), (0.04, 0.02), (0, 0.02)], (0.62, 0.44, TOP), "glaze", 20)
    for a, lean in ((0.3, 0.02), (1.9, 0.03), (3.6, 0.025)):
        part.tube([(0.62, 0.44, TOP + 0.03), (0.62 + math.cos(a) * lean * 1.5, 0.44 + math.sin(a) * lean, TOP + 0.22)], 0.005, "oak", 6)
    part.lathe([(0, 0), (0.05, 0), (0.054, 0.06), (0.05, 0.075), (0.046, 0.075), (0.046, 0.03), (0, 0.03)], (-1.28, 0.05, TOP), "glaze", 20)
    part.done()
    lamp = kit.Part("Lamp")
    lamp.tube([(0, 0, 0.9), (0, 0, 0.2)], 0.006, "iron", 6)
    lamp.lathe([(0.02, 0.21), (0.05, 0.2), (0.17, 0.07), (0.18, 0.055), (0.165, 0.06), (0.045, 0.185), (0, 0.19)], (0, 0, 0), "paint_green", 32)
    lamp.lathe([(0, 0.0), (0.028, 0.012), (0.04, 0.05), (0.03, 0.1), (0.018, 0.13), (0, 0.13)], (0, 0, 0.03), "lamp", 16)
    lamp.done((0, 0.12, 2.0))


def half_shell(name, up):
    """Half a casing of radius 1: pressed paper with a rim. up: the lid, opening down."""
    part = kit.Part(name)
    steps, sign = 18, 1 if up else -1
    profile = []
    for s in range(steps + 1):
        a = math.pi / 2 * (1 - s / steps)
        profile.append((math.cos(a) * 1.0 if s else 0.0, sign * math.sin(a) * 1.0))
    outer = profile[:-1] + [(1.0, sign * 0.03), (1.0, 0.0)]
    inner = [(0.955, 0.0)]
    for s in range(1, steps + 1):
        a = math.pi / 2 * s / steps
        inner.append((math.cos(a) * 0.955 if s < steps else 0.0, sign * math.sin(a) * 0.955))
    if up:
        outer, inner = outer[::-1], inner[::-1]
        part.lathe(outer, (0, 0, 0), "kraft", 64)
        part.lathe(inner, (0, 0, 0), "lining", 64)
        part.lathe([(1.0, 0.0), (0.955, 0.0)][::-1], (0, 0, 0), "paper", 64)
    else:
        part.lathe(outer, (0, 0, 0), "kraft", 64)
        part.lathe(inner, (0, 0, 0), "lining", 64)
        part.lathe([(1.0, 0.0), (0.955, 0.0)], (0, 0, 0), "paper", 64)
    part.done()


def build_shell():
    half_shell("BowlLower", False)
    half_shell("BowlUpper", True)
    plate = kit.Part("Plate")
    plate.lathe([(0, -0.012), (0.94, -0.012), (0.95, 0), (0.94, 0.004), (0, 0.0)], (0, 0, 0), "paper", 64)
    plate.done()
    ball = kit.Part("Ball")
    ball.lathe([(0.0 if s in (0, 24) else math.sin(math.pi * s / 24), -math.cos(math.pi * s / 24)) for s in range(25)], (0, 0, 0), "kraft", 48)
    for k in range(3):
        a = k * math.pi / 3
        ball.tube([(math.cos(a) * math.cos(t) * 1.012, math.sin(a) * math.cos(t) * 1.012, math.sin(t) * 1.012) for t in (2 * math.pi * s / 40 for s in range(41))], 0.012, "rope", 6)
    ball.lathe([(0.12, 0.985), (0.12, 1.03), (0.09, 1.04), (0, 1.04)], (0, 0, 0), "paper", 20)
    ball.done()
    strip = kit.Part("Strip")
    rows = []
    for s in range(33):
        a = 2 * math.pi * s / 32
        rows.append([(math.cos(a) * math.cos(w) * 1.0, math.sin(w) * 1.0, math.sin(a) * math.cos(w) * 1.0) for w in (-0.16, -0.08, 0, 0.08, 0.16)])
    strip.sheet(rows, "paper", 1.0)
    strip.done()
    grain = kit.Part("Grain")
    grain.lathe([(0, -0.5), (0.22, -0.25), (0.28, 0), (0.2, 0.28), (0, 0.5)], (0, 0, 0), "hull", 7)
    grain.done()
    star = kit.Part("Star")
    star.lathe([(0.0 if s in (0, 12) else math.sin(math.pi * s / 12), -math.cos(math.pi * s / 12)) for s in range(13)], (0, 0, 0), "star_white", 20)
    star.done()


def build_tools():
    """Origins at the working end: the tip, the lip, the blade."""
    tweezers = kit.Part("Tweezers")
    for side in (-1, 1):
        tweezers.tube([(side * 0.002, 0, 0), (side * 0.011, 0, 0.045), (side * 0.01, 0, 0.1), (side * 0.002, 0, 0.145)], 0.0032, "brass", 8, 1.35)
    tweezers.lathe([(0, 0), (0.007, 0.002), (0.0075, 0.03), (0.005, 0.036), (0, 0.037)], (0, 0, 0.14), "brass", 12)
    tweezers.done()
    scoop = kit.Part("Scoop")
    rows = []
    for s in range(9):
        t = s / 8
        rows.append([(math.cos(a) * 0.036 * (0.75 + 0.25 * t), -t * 0.11, -math.sin(a) * 0.036 * (0.75 + 0.25 * t)) for a in (math.pi * k / 10 for k in range(11))])
    scoop.sheet(rows, "brass")
    scoop.sheet([row[::-1] for row in [[(x * 0.93, y, z * 0.93) for x, y, z in row] for row in rows]], "brass")
    scoop.tube([(0, 0.0, -0.012), (0, 0.05, -0.004), (0, 0.13, 0.01)], 0.009, "oak", 10)
    scoop.lathe([(0, -0.036), (0.02, -0.033), (0.03, -0.018), (0.034, 0)], (0, -0.004, 0), "brass", 16)
    scoop.done()
    knife = kit.Part("Knife")
    knife.prism([(0, 0), (0.09, 0.006), (0.1, 0.022), (0.02, 0.022)], 0.0022, (0, 0, 0), "steel", 0.0004)
    knife.box((0.095, 0.014, 0.022), (0.145, 0, 0.014), "dark_oak", 0.005)
    knife.done()
    brush = kit.Part("Brush")
    brush.lathe([(0, 0), (0.008, 0.004), (0.012, 0.022), (0.009, 0.034)], (0, 0, 0), "rope", 10)
    brush.lathe([(0.0098, 0.032), (0.0098, 0.05), (0.006, 0.054), (0.0075, 0.1), (0.004, 0.19), (0, 0.192)], (0, 0, 0), "oak", 10)
    brush.done()
    for name, strokes in FIGURES.items():
        mould = kit.Part("Mould" + name)
        for points in strokes:
            mould.tube([(x, y, 0.02) for x, y in points], 0.022, "brass", 8)
        mould.done()
    book = kit.Part("Notebook")
    book.box((0.17, 0.23, 0.006), (0, 0, 0.003), "leather", 0.002)
    book.box((0.158, 0.22, 0.022), (0.003, 0, 0.017), "paper", 0.003)
    book.box((0.17, 0.23, 0.006), (0, 0, 0.031), "leather", 0.002)
    book.box((0.012, 0.23, 0.034), (-0.083, 0, 0.017), "leather", 0.004)
    book.box((0.008, 0.234, 0.038), (0.05, 0, 0.017), "rope", 0.001)
    book.done((-0.72, -0.2, TOP), (0, 0, 17))


def build_choices():
    """What the hand chooses from while it lays stars. Origins in the middle, on the bench."""
    tray = kit.Part("Tray")
    tray.box((0.07, 0.074, 0.004), (0, 0, 0.002), "dark_oak", 0.001, segments=1)
    for x in (-0.0335, 0.0335):
        tray.box((0.004, 0.074, 0.02), (x, 0, 0.01), "oak", 0.001, segments=1)
    for y in (-0.022, 0.0355):
        tray.box((0.07, 0.004, 0.02), (0, y, 0.01), "oak", 0.001, segments=1)
    tray.box((0.064, 0.0185, 0.0015), (0, -0.0325, 0.0102), "paper", 0.0003, (36, 0, 0), 1)
    tray.done()
    template = kit.Part("Template")
    template.lathe([(0.03, 0), (0.034, 0), (0.034, 0.003), (0.03, 0.003), (0.03, 0)], (0, 0.03, 0), "brass", 40)
    for turn in range(8):
        a = turn * math.pi / 4
        template.lathe([(0.0, 0.0), (0.0042, 0.0), (0.0042, 0.0042), (0, 0.0042)], (math.cos(a) * 0.032, 0.03 + math.sin(a) * 0.032, 0), "brass", 10)
    template.tube([(0, -0.004, 0.0015), (0, -0.03, 0.003)], 0.003, "brass", 8)
    template.lathe([(0, 0), (0.0055, 0.002), (0.008, 0.02), (0.0065, 0.06), (0.0075, 0.072), (0, 0.076)], (0, -0.026, 0.005), "oak", 14, (90, 0, 0))
    template.done()
    for name, strokes in FIGURES.items():
        cutter = kit.Part("Cutter" + name)
        for stroke in strokes:
            points = [(x * 0.036, y * 0.036) for x, y in stroke]
            cutter.sheet([[(x, y, z) for x, y in points] for z in (0.0, 0.016)], "brass")
            cutter.sheet([[(x, y, z) for x, y in points[::-1]] for z in (0.0, 0.016)], "brass")
            cutter.tube([(x, y, 0.016) for x, y in points], 0.0026, "brass", 8)
        cutter.done()
    leather = kit.Part("ToolRoll")
    leather.box((0.27, 0.215, 0.004), (0, 0, 0.002), "leather", 0.0015, segments=1)
    leather.box((0.27, 0.02, 0.005), (0, -0.04, 0.0065), "leather", 0.002, segments=1)
    leather.lathe([(0, 0), (0.014, 0), (0.015, 0.01), (0.015, 0.205), (0.014, 0.215), (0, 0.215)], (0.143, 0.1075, 0.014), "leather", 18, (90, 0, 0))
    leather.tube([(0.128, 0.05, 0.004), (0.138, 0.05, 0.03), (0.158, 0.05, 0.016), (0.146, 0.05, 0.001)], 0.0022, "rope", 6)
    leather.done()
    gauge = kit.Part("Gauge")
    gauge.box((0.168, 0.12, 0.008), (0, -0.022, 0.004), "dark_oak", 0.002)
    gauge.done()
    for name, r in (("GaugeOuter", 0.066), ("GaugeMiddle", 0.041)):
        arc = kit.Part(name)
        arc.tube([(math.cos(a) * r, -math.sin(a) * r, 0.0085) for a in (math.pi * s / 28 for s in range(29))], 0.0042, "brass", 8)
        arc.done()
    core = kit.Part("GaugeCore")
    core.lathe([(0, 0.0), (0.0135, 0.0), (0.012, 0.005), (0, 0.007)], (0, -0.012, 0.008), "brass", 20)
    core.done()
    plate = kit.Part("GaugePlate")
    plate.box((0.15, 0.006, 0.005), (0, 0.018, 0.0095), "brass", 0.0012)
    plate.done()
    wheel = kit.Part("Wheel")
    wheel.lathe([(0, 0), (0.05, 0), (0.052, 0.003), (0.05, 0.008), (0.045, 0.009), (0.043, 0.0065), (0.022, 0.0065), (0.02, 0.01), (0, 0.01)], (0, 0, 0), "brass", 48)
    for turn in range(24):
        a = turn * math.pi / 12
        wheel.box((0.005, 0.003, 0.006), (math.cos(a) * 0.0525, math.sin(a) * 0.0525, 0.004), "brass", 0.0008, (0, 0, turn * 15), 1)
    wheel.done()


def heart(along):
    t = along * 2 * math.pi
    up = 13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t)
    return 16 * math.sin(t) ** 3 / 17, (up + 2.5) / 17


def star_shape(along):
    corner = along * 10
    index = int(corner)

    def point(i):
        r = 1.0 if i % 2 == 0 else 0.42
        a = math.pi / 2 + i * math.pi / 5
        return math.cos(a) * r, math.sin(a) * r

    a, b = point(index), point(index + 1)
    k = corner - index
    return a[0] + (b[0] - a[0]) * k, a[1] + (b[1] - a[1]) * k


def spiral(along):
    way = math.sqrt(along)
    return math.cos(way * 4 * math.pi) * way, -math.sin(way * 4 * math.pi) * way


def pen(corners):
    """A stroke with steps small enough for a bent tube. y up, as on the paper."""
    points = [corners[0]]
    for (ax, ay), (bx, by) in zip(corners, corners[1:]):
        steps = max(int(math.hypot(bx - ax, by - ay) / 0.08), 1)
        points += [(ax + (bx - ax) * k / steps, ay + (by - ay) * k / steps) for k in range(1, steps + 1)]
    return points


# The outlines of BloomShape in src/sim: what the mould shows is what the sky will read.
FIGURES = {
    "Heart": [[heart(s / 72) for s in range(73)]],
    "Star": [[star_shape(s / 72) for s in range(73)]],
    "Spiral": [[spiral((s / 90) ** 2) for s in range(91)]],
    "LetterG": [pen([(0.62, 0.58), (0.3, 0.82), (-0.12, 0.84), (-0.5, 0.6), (-0.68, 0.2), (-0.68, -0.24), (-0.48, -0.62), (-0.1, -0.84), (0.32, -0.8), (0.64, -0.52), (0.66, -0.08), (0.18, -0.08)])],
    "LetterR": [pen([(-0.54, -0.84), (-0.54, 0.84), (0.16, 0.84), (0.5, 0.64), (0.54, 0.36), (0.36, 0.08), (0.0, 0.0), (-0.4, 0.0)]), pen([(0.12, -0.12), (0.56, -0.84)])],
}


def main():
    rng = random.Random(4)
    kit.begin()
    build_room()
    build_ground()
    build_bench()
    build_shelves(rng)
    build_jar()
    build_keepsakes()
    build_comforts()
    build_clutter(rng)
    build_shell()
    build_tools()
    build_choices()
    kit.export("workshop")


main()
