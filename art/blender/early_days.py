"""The workshop as it was found: things under dust sheets, a bucket below the leak, boxes
nobody opened. The names end in the ids of src/data/leftovers.gd, which says how long each
one stays. And what has always been here: posters, coats, the stove, the string of casings."""

import math

import kit

WALL = 0.78


def _sheet(part, at, size, high):
    """Cloth over something with corners: it hangs in folds and lies on the floor."""
    x, y, z = at
    rows = []
    for ring in range(13):
        t = ring / 12
        row = []
        for s in range(73):
            a = math.tau * s / 72
            square = max(abs(math.cos(a)), abs(math.sin(a)))
            if t < 0.35:
                k, h = t / 0.35, high * (1 + 0.012 * math.sin(a * 3 + 1))
                reach = k / square * 0.97
            else:
                k = (t - 0.35) / 0.65
                fold = 0.05 * math.sin(a * 17) + 0.03 * math.sin(a * 29 + 2)
                h = high * (1 - k) + 0.004
                reach = (1 + 0.02 + k * (0.1 + fold * 1.6) + (0.16 * k**6)) / square ** (1 - 0.5 * k)
            row.append((x + math.cos(a) * size[0] * reach, y + math.sin(a) * size[1] * reach, z + h))
        rows.append(row)
    part.sheet(rows, "dust_sheet")


def build_leftovers():
    chair = kit.Part("Left_CHAIR")
    _sheet(chair, (0, 0, 0), (0.36, 0.34), 0.52)
    _sheet(chair, (0, 0.24, 0.02), (0.36, 0.12), 0.98)
    chair.done((2.15, -1.55, 0), (0, 0, 24))
    boxes = kit.Part("Left_BOXES")
    for x, y, z, s, turn in ((0, 0, 0, 0.44, 4), (0.05, 0.02, 0.44, 0.38, -11), (0.5, -0.08, 0, 0.36, 17)):
        boxes.box((s * 1.15, s * 0.9, s), (x, y, z + s / 2), "kraft", 0.012, (0, 0, turn))
        boxes.box((s * 1.17, 0.05, s * 1.004), (x, y, z + s / 2), "paper", 0.002, (0, 0, turn), 1)
    boxes.done((-1.5, -1.75, 0), (0, 0, -20))
    bucket = kit.Part("Left_BUCKET")
    bucket.lathe([(0, 0.0), (0.105, 0.0), (0.145, 0.26), (0.151, 0.265), (0.147, 0.27), (0.138, 0.262), (0.1, 0.02), (0, 0.02)], (0, 0, 0), "tin", 32)
    bucket.lathe([(0, 0.11), (0.115, 0.11)][::-1], (0, 0, 0), "wet", 28)
    bucket.tube([(0.147, 0, 0.255), (0.15, -0.05, 0.12), (0.1, -0.12, 0.045), (0.0, -0.15, 0.035), (-0.1, -0.12, 0.045), (-0.15, -0.05, 0.12), (-0.147, 0, 0.255)], 0.0035, "iron", 6)
    bucket.done((1.22, -1.0, 0))
    boards = kit.Part("Left_LADDER")
    for x in (-0.2, 0.2):
        boards.box((0.045, 0.03, 2.5), (x, 0, 1.25), "deck", 0.004)
    for step in range(8):
        boards.lathe([(0, -0.2), (0.014, -0.2), (0.014, 0.2), (0, 0.2)], (0, 0, 0.24 + step * 0.29), "deck", 10, (0, 90, 0))
    boards.done((2.93, -0.75, 0.0), (0, 9, 90))


def build_old_things():
    """What stays, first evening to last."""
    part = kit.Part("Room_LIFE")
    part.paper("poster", 0.66, (3.118, -0.5, 1.6), (90, 2, -90), 0.0)
    part.paper("blooms", 0.34, (1.62, WALL - 0.004, 1.27), (90, -3, 0), 0.0)
    part.paper("table", 0.26, (-1.52, WALL - 0.004, 1.28), (90, 2, 0), 0.0)
    # Half casings drying on a string below the beam.
    for index in range(17):
        x = -2.7 + index * 0.33
        part.tube([(x, 0.3, 2.62 - 0.05 * math.sin(index * 1.9) ** 2), (x + 0.33, 0.3, 2.62 - 0.05 * math.sin((index + 1) * 1.9) ** 2)], 0.0025, "rope", 5)
        if index in (3, 4, 12, 13, 14):
            r = 0.075 + 0.02 * (index % 3)
            steps = [math.pi / 2 * s / 9 for s in range(10)]
            part.lathe([(math.sin(a) * r, math.cos(a) * r) for a in steps][::-1] + [(math.sin(a) * r * 0.94, math.cos(a) * r * 0.94) for a in steps][1:], (x, 0.3, 2.44 - r), "kraft", 28, (0, 8 * math.sin(index), 0))
            part.tube([(x, 0.3, 2.44), (x, 0.3, 2.61)], 0.0016, "rope", 5)
    # The stove in the corner, its pipe, and wood beside it.
    x, y = 2.62, -2.55
    part.lathe([(0, 0.16), (0.2, 0.16), (0.22, 0.2), (0.22, 0.78), (0.25, 0.8), (0.25, 0.83), (0.08, 0.86), (0, 0.86)], (x, y, 0), "iron", 28)
    part.lathe([(0.075, 0.85), (0.075, 2.95)], (x, y + 0.06, 0), "iron", 20)
    for a in range(3):
        part.tube([(x + math.cos(a * 2.09) * 0.17, y + math.sin(a * 2.09) * 0.17, 0.18), (x + math.cos(a * 2.09) * 0.23, y + math.sin(a * 2.09) * 0.23, 0.0)], 0.016, "iron", 8)
    part.box((0.02, 0.2, 0.16), (x - 0.222, y, 0.46), "iron", 0.006)
    for bar in range(4):
        part.box((0.008, 0.024, 0.09), (x - 0.234, y - 0.054 + bar * 0.036, 0.46), "stove_fire", 0.001, segments=1)
    for index in range(7):
        part.lathe([(0, -0.17), (0.042, -0.17), (0.042, 0.17), (0, 0.17)], (x - 0.02 + 0.09 * (index % 3) + (0.045 if index > 2 else 0), y + 0.5 + 0.0, 0.045 + 0.075 * (index // 3)), "deck", 9, (90, 0, 6 * index))
    # Hooks by the door: a coat that still fits nobody else, a hat, a bag.
    part.box((0.02, 0.9, 0.09), (-3.11, -2.55, 1.78), "dark_oak", 0.005)
    for y in (-2.25, -2.55, -2.85):
        part.tube([(-3.1, y, 1.78), (-3.05, y, 1.765), (-3.035, y, 1.8)], 0.007, "brass", 8)
    rows = []
    for step in range(11):
        t = step / 10
        half = 0.09 + 0.2 * min(t * 5, 1) + 0.05 * t
        rows.append([(-3.075 + 0.09 * math.sin(math.pi * k / 24) * (0.6 + 0.5 * t) + 0.018 * math.sin(k * 1.25) * t, -2.55 - half + 2 * half * k / 24, 1.76 - 1.02 * t - 0.03 * abs(k / 12 - 1) * (1 - t)) for k in range(25)])
    part.sheet([row[::-1] for row in rows], "cloth_moss")
    part.lathe([(0.17, 0.0), (0.1, 0.01), (0.09, 0.07), (0.06, 0.1), (0, 0.105)], (-3.04, -2.25, 1.72), "cloth_coal", 26, (0, 62, 0))
    # A stool with a cushion worn thin.
    part.lathe([(0, 0.0), (0.16, 0.0), (0.17, 0.012), (0.165, 0.035), (0, 0.04)], (0.62, -0.95, 0.52), "oak", 30)
    part.lathe([(0, 0.0), (0.14, 0.0), (0.155, 0.016), (0.14, 0.034), (0, 0.042)], (0.62, -0.95, 0.558), "cloth_wine", 28)
    for a in range(4):
        c, s = math.cos(0.7 + a * math.pi / 2), math.sin(0.7 + a * math.pi / 2)
        part.tube([(0.62 + c * 0.11, -0.95 + s * 0.11, 0.53), (0.62 + c * 0.18, -0.95 + s * 0.18, 0.0)], 0.017, "oak", 10, 0.8)
    part.done()
