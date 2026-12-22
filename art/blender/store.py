"""The harbour store: one long wall of shelves behind a counter, everything a boat or a
fireworks workshop needs. The goods themselves are put up by the game.

Usage: blender -b --factory-startup -P art/blender/store.py -- assets/models
Origin: floor in front of the left end of the shelves. The shelves run along +x, the wall
is at +y, the counter between the shelves and the one who buys.
"""

import math
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit  # noqa: E402
from furniture import barrel, coil, crate, rack  # noqa: E402

BAYS = 10
WIDE = 7.827  # goods stand between 0 and here
EDGE = 1.7  # wall beyond both ends
WALL = 1.0
LEVELS = (0.86, 1.24, 1.56, 1.88)
COUNTER = 1.02


def build_room():
    part = kit.Part("StoreRoom")
    left, right = -EDGE, WIDE + EDGE
    long = right - left
    middle = (left + right) / 2
    for index in range(int(long / 0.29) + 1):
        part.box((0.283, 4.2, 0.05), (left + 0.145 + index * 0.29, -0.9, -0.025), "deck", 0.006, segments=1)
    for index in range(int(long / 0.2) + 1):
        part.box((0.194, 0.05, 2.7), (left + 0.1 + index * 0.2, WALL + 0.025, 1.35), "paint_teal", 0.008, segments=1)
    part.box((long, 4.2, 0.08), (middle, -0.9, 2.74), "dark_oak", 0.01)
    for x in (left - 0.05, right + 0.05):
        part.box((0.1, 4.2, 2.8), (x, -0.9, 1.4), "whitewash", 0.01)
    for index in range(BAYS + 1):
        x = -0.12 + index * (WIDE + 0.24) / BAYS
        part.box((0.055, 0.3, 2.35), (x, WALL - 0.15, 1.175), "dark_oak", 0.01)
        part.box((0.11, 4.0, 0.14), (x, -0.9, 2.63), "dark_oak", 0.015)
    part.box((WIDE + 0.5, 0.36, 0.09), (WIDE / 2, WALL - 0.18, 2.36), "dark_oak", 0.02)
    rack(part, (WIDE / 2, WALL, 0), WIDE + 0.24, LEVELS, 0.27)
    # Drawers under the lowest board.
    for index in range(BAYS * 2):
        x = 0.06 + index * (WIDE - 0.12) / (BAYS * 2 - 1)
        for z in (0.25, 0.62):
            part.box((WIDE / (BAYS * 2) - 0.03, 0.04, 0.3), (x, WALL - 0.25, z), "oak", 0.01)
            part.lathe([(0, 0), (0.012, 0.002), (0.016, 0.014), (0.01, 0.022), (0, 0.024)], (x, WALL - 0.27, z), "brass", 12, (90, 0, 0))
    part.done()


def build_counter():
    part = kit.Part("StoreCounter")
    left, right = -EDGE + 0.2, WIDE + EDGE
    middle, long = (left + right) / 2, right - left
    part.box((long, 0.5, 0.055), (middle, -0.18, COUNTER - 0.028), "bench", 0.012)
    part.box((long, 0.04, COUNTER - 0.06), (middle, -0.38, (COUNTER - 0.06) / 2), "paint_green", 0.008)
    for index in range(21):
        part.box((0.06, 0.055, COUNTER - 0.06), (left + 0.1 + index * (long - 0.2) / 20, -0.385, (COUNTER - 0.06) / 2), "dark_oak", 0.01)
    part.done()


def build_things(rng):
    """What else a harbour needs, where no goods of ours stand."""
    part = kit.Part("StoreThings")
    for x, z, r in ((-0.55, 1.95, 0.17), (-1.0, 1.85, 0.14), (-0.62, 1.38, 0.13), (WIDE + 0.55, 1.95, 0.17), (WIDE + 1.05, 1.8, 0.15)):
        part.lathe([(0, 0), (0.008, 0), (0.008, 0.09), (0, 0.09)][::-1], (x, WALL, z + r * 1.15), "iron", 8, (90, 0, 0))
        coil(part, (x, WALL - 0.045, z), r, 5, 0.013)
    # A lifebelt, two buoys and a net with glass floats.
    ring = []
    for s in range(41):
        a = 2 * math.pi * s / 40
        ring.append((-1.18 + math.cos(a) * 0.2, WALL - 0.09, 1.2 + math.sin(a) * 0.2))
    part.tube(ring, 0.05, "enamel", 14)
    for a in (0.25, 1.75, 3.35, 4.9):
        part.tube([(-1.18 + math.cos(a + d) * 0.2, WALL - 0.09, 1.2 + math.sin(a + d) * 0.2) for d in (-0.2, 0, 0.2)], 0.0525, "paint_red", 14)
    for x, z, paint in ((WIDE + 0.5, 1.25, "paint_red"), (WIDE + 0.86, 1.2, "enamel")):
        part.lathe([(0, 0), (0.06, 0.02), (0.1, 0.1), (0.105, 0.18), (0.07, 0.3), (0.03, 0.36), (0.02, 0.42), (0, 0.43)], (x, WALL - 0.13, z - 0.2), paint, 24)
        part.lathe([(0.106, 0.15), (0.108, 0.17), (0.106, 0.19)], (x, WALL - 0.13, z - 0.2), "ink", 24)
    crate(part, (-1.15, 0.62, 0.0), 0.5)
    crate(part, (-1.2, 0.6, 0.5), 0.36)
    barrel(part, (WIDE + 0.7, 0.58, 0.0), 0.86)
    barrel(part, (WIDE + 1.3, 0.62, 0.0), 0.8)
    # On the top board: lanterns, tins, a model ship.
    x = 0.1
    while x < WIDE - 0.1:
        pick = rng.random()
        if pick < 0.45:
            for tin in range(rng.randrange(2, 5)):
                part.lathe([(0, 0), (0.045, 0), (0.045, 0.11), (0.047, 0.112), (0.047, 0.122), (0, 0.124)], (x, WALL - 0.17, 2.405 + (0.124 if tin == 3 else 0)), rng.choice(("paint_blue", "paint_red", "kraft", "steel")), 20)
                x += 0.1 if tin < 2 else 0
            x += 0.14
        elif pick < 0.75:
            part.box((0.24, 0.22, 0.13), (x + 0.1, WALL - 0.17, 2.47), "deck", 0.008)
            x += 0.36
        else:
            part.lathe([(0, 0), (0.05, 0), (0.05, 0.02), (0.035, 0.03)], (x, WALL - 0.17, 2.405), "brass", 18)
            part.lathe([(0.034, 0.03), (0.042, 0.07), (0.03, 0.12)], (x, WALL - 0.17, 2.405), "lamp", 18)
            part.lathe([(0.034, 0.12), (0.044, 0.125), (0.02, 0.16), (0, 0.165)], (x, WALL - 0.17, 2.405), "brass", 18)
            x += 0.22
    part.done()
    lamp = kit.Part("StoreLamp")
    lamp.tube([(0, 0, 0.62), (0, 0, 0.2)], 0.006, "iron", 6)
    lamp.lathe([(0.02, 0.21), (0.05, 0.2), (0.17, 0.07), (0.18, 0.055), (0.165, 0.06), (0.045, 0.185), (0, 0.19)], (0, 0, 0), "paint_red", 32)
    lamp.lathe([(0, 0.0), (0.028, 0.012), (0.04, 0.05), (0.03, 0.1), (0.018, 0.13), (0, 0.13)], (0, 0, 0.03), "lamp", 16)
    lamp.done()


def build_wares():
    """What stands where no stars are sold yet: one cell of a shelf each, 0.22 wide."""
    tins = kit.Part("Ware1")
    for index, (x, y, z, paint) in enumerate(((-0.055, 0.0, 0, "paint_blue"), (0.055, 0.01, 0, "paint_red"), (0.0, 0.09, 0, "kraft"), (0.0, 0.03, 0.125, "steel"))):
        tins.lathe([(0, 0), (0.05, 0), (0.05, 0.115), (0.052, 0.117), (0.052, 0.124), (0, 0.125)], (x, y, z), paint, 24)
        tins.lathe([(0.0505, 0.035), (0.0508, 0.036), (0.0508, 0.084), (0.0505, 0.085)], (x, y, z), "paper", 24)
    tins.done()
    sack = kit.Part("Ware2")
    sack.lathe([(0, 0), (0.085, 0.0), (0.1, 0.03), (0.098, 0.1), (0.075, 0.155), (0.03, 0.18), (0.028, 0.19), (0.05, 0.225), (0.04, 0.23), (0, 0.2)], (0, 0.03, 0), "cloth_cream", 26, (0, 0, 20), (1.0, 0.8))
    sack.lathe([(0.03, 0.178), (0.037, 0.184), (0.03, 0.192)], (0, 0.03, 0), "rope", 16, squash=(1.0, 0.8))
    sack.done()
    boxes = kit.Part("Ware3")
    boxes.box((0.2, 0.15, 0.09), (0, 0.03, 0.045), "deck", 0.005)
    boxes.box((0.16, 0.13, 0.07), (0.01, 0.035, 0.125), "paint_green", 0.005, (0, 0, 7))
    boxes.box((0.07, 0.003, 0.035), (0.0, -0.047, 0.048), "paper", 0.0005, segments=1)
    boxes.done()
    lantern = kit.Part("Ware4")
    lantern.lathe([(0, 0), (0.06, 0), (0.062, 0.03), (0.045, 0.042), (0.03, 0.05)], (0, 0.03, 0), "paint_red", 26)
    lantern.lathe([(0.034, 0.05), (0.047, 0.085), (0.044, 0.12), (0.03, 0.145)], (0, 0.03, 0), "glass", 26)
    lantern.lathe([(0.03, 0.145), (0.045, 0.15), (0.03, 0.18), (0.016, 0.2), (0, 0.202)], (0, 0.03, 0), "paint_red", 26)
    lantern.tube([(-0.055, 0.03, 0.03), (-0.062, 0.03, 0.12), (-0.04, 0.03, 0.23), (0, 0.03, 0.255), (0.04, 0.03, 0.23), (0.062, 0.03, 0.12), (0.055, 0.03, 0.03)], 0.0035, "iron", 6)
    lantern.done()
    line = kit.Part("Ware5")
    for index, z in enumerate((0.03, 0.075, 0.12)):
        for ring in range(3):
            r = 0.095 - ring * 0.022 - index * 0.006
            line.tube([(math.cos(a) * r, 0.03 + math.sin(a) * r * 0.85, z) for a in (math.tau * s / 26 for s in range(27))], 0.022, "rope", 8)
    line.done()


def build_moving():
    """What the game moves: the crate the boy fills, and the board of a price."""
    box = kit.Part("StoreCrate")
    wide, deep, high = 0.42, 0.28, 0.15
    box.box((wide, deep, 0.014), (0, 0, 0.007), "deck", 0.003)
    for side in (-1, 1):
        for z in (0.045, 0.115):
            box.box((wide, 0.014, 0.055), (0, side * (deep / 2 - 0.007), z), "deck", 0.004)
            box.box((0.014, deep, 0.055), (side * (wide / 2 - 0.007), 0, z), "deck", 0.004)
        for other in (-1, 1):
            box.box((0.024, 0.024, high), (side * (wide / 2 - 0.024), other * (deep / 2 - 0.024), high / 2), "oak", 0.003)
    rng = random.Random(5)
    for _ in range(60):
        x, y, a = rng.uniform(-0.17, 0.17), rng.uniform(-0.1, 0.1), rng.uniform(0, 6.28)
        c, s = math.cos(a) * 0.04, math.sin(a) * 0.04
        box.tube([(x - c, y - s, 0.02), (x, y, rng.uniform(0.035, 0.055)), (x + c, y + s, 0.02)], 0.0016, "rope", 4)
    box.done()
    tag = kit.Part("StoreTag")
    tag.box((0.092, 0.003, 0.05), (0, 0, 0), "paper", 0.0008, (-14, 0, 0), 1)
    tag.done()


def main():
    rng = random.Random(9)
    kit.begin()
    build_room()
    build_counter()
    build_things(rng)
    build_moving()
    build_wares()
    kit.export("store")


main()
