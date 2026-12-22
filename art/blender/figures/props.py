"""What people hold: each one thing that tells who they are. Every prop is modelled around
its grip and hangs on the hand."""

import math

from mathutils import Vector

import kit
from figures.clay import attach


def give(part, hand, at, turn=(0, 0, 0)):
    """Puts a finished part into a hand at a world place."""
    item = attach(part.name, part.mesh_data(), at, hand)
    item.rotation_euler = [math.radians(a) for a in turn]
    return item


def loaf(hand, at, turn):
    """A round country loaf in a cloth."""
    part = kit.Part("Loaf")
    rows = []
    for r in range(25):
        up = math.pi * (r / 24 - 0.5)
        row = []
        for c in range(65):
            a = 2 * math.pi * c / 64
            wide = math.cos(up) * 0.128
            x, y = math.cos(a) * wide, math.sin(a) * wide
            score = 0.0
            for slash in (-0.052, 0.0, 0.052):
                across = abs(x * 0.8 + y * 0.6 - slash)
                along = abs(y * 0.8 - x * 0.6)
                if up > 0 and along < 0.085:
                    score = max(score, 0.013 * max(1 - across / 0.013, 0.0) * min((0.085 - along) / 0.02, 1.0))
            row.append((math.cos(a) * wide, math.sin(a) * wide, math.sin(up) * (0.088 if up > 0 else 0.05) - score))
        rows.append(row)
    part.sheet(rows, "crust")
    cloth = []
    for level, (out, high) in enumerate(((0.05, -0.062), (0.118, -0.042), (0.142, 0.0), (0.15, 0.022), (0.144, 0.02))):
        row = []
        for s in range(49):
            a = 2 * math.pi * s / 48
            reach = out + 0.012 * math.sin(a * 5 + 1) * level / 3
            row.append((math.cos(a) * reach, math.sin(a) * reach, high + 0.016 * math.sin(a * 7) * level / 3))
        cloth.append(row)
    part.sheet(cloth, "cloth_white")
    part.sheet([[(x * 0.98, y * 0.98, z + 0.002) for x, y, z in row[::-1]] for row in cloth], "cloth_white")
    return give(part, hand, at, turn)


def flour(item):
    """Pale cuts and a dusting on the crust, as blushes for figures.clay.shade."""
    turn = item.rotation_euler.to_matrix()
    marks = []
    for slash in (-0.052, 0.0, 0.052):
        for step in range(13):
            along = -0.078 + 0.013 * step
            x, y = slash * 0.8 - along * 0.6, slash * 0.6 + along * 0.8
            high = 0.088 * math.sqrt(max(1 - (x * x + y * y) / 0.128**2, 0)) - 0.01
            marks.append((Vector(item["origin"]) + turn @ Vector((x, y, high)), 0.021, (1.6, 2.5, 4.4), 0.95, "crust"))
    return marks


def lantern(hand, at):
    """A storm lantern; `at` is the top of its handle."""
    part = kit.Part("Lantern")
    part.tube([(math.cos(a) * 0.055, 0, -0.06 + math.sin(a) * 0.058) for a in (math.pi * s / 14 for s in range(15))], 0.0035, "iron", 6)
    part.lathe([(0, -0.29), (0.062, -0.29), (0.066, -0.275), (0.066, -0.245), (0.045, -0.23), (0.04, -0.222)], (0, 0, 0), "paint_red", 22)
    part.lathe([(0.036, -0.222), (0.05, -0.19), (0.05, -0.15), (0.034, -0.115)], (0, 0, 0), "glass", 22)
    part.lathe([(0.0, -0.215), (0.013, -0.2), (0.015, -0.18), (0.006, -0.155), (0, -0.145)], (0, 0, 0), "lamp", 12)
    part.lathe([(0.04, -0.118), (0.052, -0.11), (0.05, -0.095), (0.028, -0.075), (0.03, -0.058), (0.016, -0.05), (0, -0.048)], (0, 0, 0), "paint_red", 22)
    for side in (-1, 1):
        part.tube([(side * 0.06, 0, -0.26), (side * 0.064, 0, -0.17), (side * 0.055, 0, -0.06)], 0.0045, "paint_red", 6)
    return give(part, hand, at)


def boat(hand, at, turn):
    """The twins' racing boat, all of 22 centimetres."""
    part = kit.Part("ToyBoat")
    rows = []
    for s in range(13):
        t = s / 12
        beam = 0.034 * math.sin(math.pi * min(0.18 + t * 0.82, 1.0)) ** 0.7 + 0.001
        rows.append([(-0.11 + 0.23 * t, math.cos(math.pi * k / 8) * beam, 0.012 * t * t - math.sin(math.pi * k / 8) ** 0.8 * 0.034 * (1 - 0.5 * t**4)) for k in range(9)])
    part.sheet([row[::-1] for row in rows], "paint_red")
    part.sheet([[(row[0][0], row[0][1] * (1 - 2 * k / 4), row[0][2] - 0.003) for k in range(5)] for row in rows], "oak")
    part.tube([(0.0, 0, 0), (0.0, 0, 0.21)], 0.0035, "oak", 7)
    for front, tip, low in ((0.1, 0.0, 0.03), (-0.085, -0.004, 0.022)):
        sail = []
        for r in range(8):
            t = r / 7
            reach = [Vector((tip * 0.05, 0, low)).lerp(Vector((front, 0, low)), c / 6) for c in range(7)]
            sail.append([(p.x * (1 - t), 0.02 * math.sin(math.pi * c / 6) * (1 - t) + 0.002, p.z + (0.195 - low) * t) for c, p in enumerate(reach)])
        part.sheet(sail, "cloth_white")
        part.sheet([[(x, y - 0.0015, z) for x, y, z in row[::-1]] for row in sail], "cloth_white")
    part.prism([(0, 0.21), (0.04, 0.2), (0, 0.19)], 0.002, (0, 0, 0), "cloth_red")
    return give(part, hand, at, turn)


def flag(hand, at, turn):
    """A green starting flag on a stick, held at its lower end."""
    part = kit.Part("Flag")
    part.tube([(0, 0, -0.09), (0, 0, 0.36)], 0.0065, "oak", 8, 0.8)
    rows = []
    for c in range(15):
        t = c / 14
        rows.append([(0.005 + 0.2 * t, 0.018 * math.sin(t * 7 + r * 0.25) * t, 0.345 - 0.135 * r / 8 - 0.018 * t * t + 0.004 * math.sin(t * 9)) for r in range(9)])
    part.sheet(rows, "cloth_green")
    part.sheet([[(x, y + 0.0016, z) for x, y, z in row[::-1]] for row in rows], "cloth_green")
    return give(part, hand, at, turn)


def books(hand, at, turn):
    """Three school books and a ruler, carried in the arm. Lying on their long edge."""
    part = kit.Part("Books")
    depth = -0.045
    for thick, high, wide, cover in ((0.034, 0.235, 0.17, "book_blue"), (0.026, 0.215, 0.155, "book_red"), (0.03, 0.2, 0.15, "leather")):
        middle = depth + thick / 2
        for side in (-1, 1):
            part.box((wide, 0.0045, high), (0, middle + side * (thick / 2 - 0.002), 0), cover, 0.0015, segments=1)
        part.box((0.006, thick, high), (-wide / 2, middle, 0), cover, 0.002, segments=1)
        part.box((wide - 0.012, thick - 0.007, high - 0.012), (0.001, middle, 0), "paper", 0.001, segments=1)
        depth += thick + 0.001
    part.box((0.03, 0.004, 0.3), (0.045, -0.049, 0.02), "oak", 0.001, (0, 9, 0), 1)
    return give(part, hand, at, turn)


def watch(hand, at, turn):
    """An open pocket watch; its face looks along -y."""
    part = kit.Part("Watch")
    part.lathe([(0, -0.009), (0.03, -0.008), (0.037, 0.0), (0.036, 0.006), (0.031, 0.008)], (0, 0, 0), "brass", 28, (90, 0, 0))
    part.lathe([(0, 0.0064), (0.032, 0.0064)][::-1], (0, 0, 0), "eye_white", 28, (90, 0, 0))
    for index in range(12):
        a = math.pi * index / 6
        part.box((0.0022, 0.001, 0.006), (math.sin(a) * 0.026, -0.0068, math.cos(a) * 0.026), "eye_pupil", 0, (0, math.degrees(a), 0))
    part.box((0.0024, 0.001, 0.019), (0.004, -0.0074, 0.007), "eye_pupil", 0, (0, 30, 0))
    part.box((0.0018, 0.001, 0.025), (-0.008, -0.0078, 0.008), "eye_pupil", 0, (0, -45, 0))
    part.lathe([(0, 0), (0.006, 0), (0.007, 0.006), (0.005, 0.012), (0, 0.012)], (0, 0, 0.036), "brass", 10)
    part.tube([(math.cos(a) * 0.011, 0, 0.056 + math.sin(a) * 0.011) for a in (math.pi * s / 8 for s in range(17))], 0.0016, "brass", 6)
    return give(part, hand, at, turn)


def binoculars(hand, at, turn):
    """Ship's glasses, held at the right barrel; they look along -y."""
    part = kit.Part("Binoculars")
    for side in (-1, 1):
        x = side * 0.034
        part.lathe([(0, 0.0), (0.019, 0.0), (0.021, 0.012), (0.017, 0.02), (0.019, 0.06), (0.027, 0.085), (0.029, 0.125), (0.031, 0.128), (0.031, 0.142), (0.027, 0.143), (0.026, 0.135)], (x, 0.06, 0), "leather", 22, (90, 0, 0))
        part.lathe([(0.0, 0.1345), (0.0262, 0.134)][::-1], (x, 0.06, 0), "glaze", 22, (90, 0, 0))
        for along in (0.013, 0.084, 0.13):
            part.lathe([(0.02, -0.003), (0.0225 if along < 0.05 else 0.031, 0), (0.02, 0.003)], (x, 0.06 - along, 0), "brass", 22, (90, 0, 0))
    part.box((0.036, 0.04, 0.012), (0, 0.005, 0.002), "brass", 0.003)
    part.lathe([(0, -0.02), (0.009, -0.02), (0.009, 0.02), (0, 0.02)], (0, 0.02, 0.012), "brass", 14, (90, 0, 0))
    return give(part, hand, at, turn)
