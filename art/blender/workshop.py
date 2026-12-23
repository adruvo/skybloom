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
import bench  # noqa: E402
import kit  # noqa: E402
from bench_life import build_life  # noqa: E402
from bench_tools import build_choices, build_tools  # noqa: E402
from comforts import build_comforts  # noqa: E402
from early_days import build_leftovers, build_old_things  # noqa: E402
from late_keepsakes import build_late_keepsakes  # noqa: E402
from late_machines import build_late_machines  # noqa: E402
from machines import build_machines  # noqa: E402
from furniture import barrel, build_jar, coil, crate, rack  # noqa: E402
from shell_parts import build_pellets, build_shell  # noqa: E402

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


def main():
    rng = random.Random(4)
    kit.begin()
    build_room()
    build_ground()
    build_old_things()
    build_leftovers()
    bench.build_all()
    build_shelves(rng)
    build_jar()
    build_keepsakes()
    build_late_keepsakes()
    build_comforts()
    build_machines()
    build_late_machines()
    build_life(rng)
    build_shell()
    build_pellets()
    build_tools()
    build_choices()
    kit.export("workshop")


main()
