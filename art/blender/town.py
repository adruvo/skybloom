"""Lantern Bay: hills, houses on the slopes, lighthouse, pier, barge with mortars, boats.

Usage: blender -b --factory-startup -P art/blender/town.py -- assets/models
The crowd stands at the origin and looks along +y over the water at height 0.
"""

import math
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit  # noqa: E402

BARGE_AWAY = 330.0
MORTAR_GAP = 62.0
MORTARS = 7
# Middle and spacing of the other places to launch from, as in src/world/bay.gd.
BEACH, BEACH_GAP = (-52.0, 236.0), 44.0
BEACH_FIRES = ((-128, 219), (-88, 226), (-30, 233), (8, 239))
BOAT, BOAT_GAP = (0.0, 285.0), 46.0


def smooth(low, high, value):
    share = min(max((value - low) / (high - low), 0.0), 1.0)
    return share * share * (3 - 2 * share)


def wave(x, y, seed):
    total, weight = 0.0, 0.0
    for octave in range(4):
        pace, size = 0.0085 * 2.1**octave, 0.5**octave
        total += size * math.sin(x * pace + seed * 1.7 + octave * 2.1 + math.sin(y * pace * 1.3 + seed))
        weight += size
    return total / weight


def shore(y):
    """How far left and right of the middle the land begins at a distance."""
    left = -58 - 74 * smooth(20, 230, y) + 9 * math.sin(y * 0.031)
    right = 104 + 96 * smooth(30, 260, y) + 12 * math.sin(y * 0.027 + 1.0)
    return left, right


def ground(x, y):
    """Height of the land. The far side of the bay closes with mountains."""
    left, right = shore(y)
    inland = max(left - x, x - right, y - 760 - 30 * math.sin(x * 0.006))
    if inland <= 0:
        return -3.0 + 3.0 * smooth(-14, 0, inland)
    rise = 26 * smooth(0, 130, inland) + 0.24 * max(inland - 60, 0)
    rough = 1 + 0.5 * wave(x, y, 3.0)
    rocky = 1.6 * smooth(0, 8, inland)
    return rocky + rise * rough * smooth(0, 60, inland) * 0.92


def build_land():
    for name, xs, ys in (
        ("LandLeft", (-520, -40, 60), (-60, 780, 90)),
        ("LandRight", (90, 640, 60), (-60, 780, 90)),
        ("LandFar", (-1300, 1300, 120), (735, 1250, 34)),
    ):
        part = kit.Part(name)
        columns = [xs[0] + (xs[1] - xs[0]) * i / xs[2] for i in range(xs[2] + 1)]
        rows = [ys[0] + (ys[1] - ys[0]) * i / ys[2] for i in range(ys[2] + 1)]
        part.sheet([[(x, y, ground(x, y)) for x in columns] for y in rows], "ground")
        part.done()


def window(part, at, size, lit, turn=0.0, shutters=None):
    """A window in a wall that faces -y before the turn."""
    x, y, z = at
    spin = math.radians(turn)

    def put(dx, dy):
        return (x + dx * math.cos(spin) - dy * math.sin(spin), y + dx * math.sin(spin) + dy * math.cos(spin))

    wide, high = size
    px, py = put(0, 0.02)
    part.box((wide, 0.06, high), (px, py, z), "window_lit" if lit else "window_dark", 0, (0, 0, turn))
    for dx in (-wide / 2, 0, wide / 2):
        fx, fy = put(dx, -0.04)
        part.box((0.09, 0.12, high + 0.1), (fx, fy, z), "trim", 0.015, (0, 0, turn), 1)
    for dz in (-high / 2, 0.0, high / 2):
        fx, fy = put(0, -0.04)
        part.box((wide + 0.2, 0.12, 0.09), (fx, fy, z + dz), "trim", 0.015, (0, 0, turn), 1)
    if shutters:
        for side in (-1, 1):
            fx, fy = put(side * (wide / 2 + 0.3), -0.03)
            part.box((0.46, 0.06, high + 0.05), (fx, fy, z), shutters, 0.015, (0, 0, turn), 1)


def house(name, wide, deep, floors, wall, roof, rng, shutters):
    """A gabled timber house: door and windows to -y, ridge along x or y."""
    part = kit.Part(name)
    storey, base = 2.7, 0.7
    high = base + floors * storey
    part.box((wide + 0.3, deep + 0.3, base + 6), (0, 0, base / 2 - 3), "stone", 0.05)
    part.box((wide, deep, floors * storey), (0, 0, base + floors * storey / 2), wall, 0.03)
    for sx in (-1, 1):
        for sy in (-1, 1):
            part.box((0.22, 0.22, floors * storey), (sx * wide / 2, sy * deep / 2, base + floors * storey / 2), "trim", 0.02)
    for level in range(1, floors):
        part.box((wide + 0.12, deep + 0.12, 0.16), (0, 0, base + level * storey), "trim", 0.03)
    # Gable towards the bay, roof boards with an overhang.
    rise = wide * rng.uniform(0.44, 0.6)
    part.prism([(-wide / 2, 0), (wide / 2, 0), (0, rise)], deep, (0, 0, high), wall)
    slope = math.hypot(wide / 2, rise)
    lean = math.degrees(math.atan2(rise, wide / 2))
    for side in (-1, 1):
        reach = slope + 0.55
        middle = reach / 2 - 0.02
        x = side * (middle * math.cos(math.radians(lean)))
        z = high + rise - middle * math.sin(math.radians(lean)) + 0.14
        part.box((reach, deep + 1.0, 0.18), (x, 0, z), roof, 0.03, (0, side * lean, 0))
        part.box((reach, 0.12, 0.3), (x, -deep / 2 - 0.5, z - 0.03), "trim", 0.02, (0, side * lean, 0))
    part.box((0.3, deep + 1.0, 0.2), (0, 0, high + rise + 0.2), roof, 0.05)
    chimney = rng.choice((-1, 1)) * wide * 0.24
    part.box((0.7, 0.7, rise + 1.4), (chimney, deep * 0.2, high + rise * 0.5 + 0.7), "stone", 0.04)
    part.box((0.9, 0.9, 0.18), (chimney, deep * 0.2, high + rise + 1.45), "stone", 0.04)
    window(part, (0, -deep / 2, high + rise * 0.36), (0.8, 1.0), rng.random() < 0.5)
    columns = max(int(wide // 2.3), 2)
    door = rng.randrange(columns)
    for level in range(floors):
        for column in range(columns):
            x = (column + 0.5) / columns * (wide - 0.6) - (wide - 0.6) / 2
            z = base + level * storey + 1.55
            if level == 0 and column == door:
                part.box((1.05, 0.14, 2.1), (x, -deep / 2, base + 1.05), "door", 0.03)
                part.box((1.4, 0.9, 0.12), (x, -deep / 2 - 0.45, base + 2.4), roof, 0.03, (14, 0, 0))
                part.box((1.5, 1.0, base), (x, -deep / 2 - 0.5, base / 2 - 0.05), "stone", 0.04)
                part.lathe([(0, 0), (0.09, 0.03), (0.11, 0.2), (0, 0.27)], (x + 0.8, -deep / 2 - 0.16, base + 1.9), "lamp", 8)
                continue
            window(part, (x, -deep / 2, z), (0.95, 1.25), rng.random() < 0.62, 0, shutters)
        for side in (-1, 1):
            for row in (-0.25, 0.25):
                window(part, (side * wide / 2, row * deep, base + level * storey + 1.55), (0.9, 1.2),
                       rng.random() < 0.5, 90 * side, None)
    return part.mesh_data()


def build_houses(rng):
    looks = [
        ("boards_red", "slate", "trim"), ("plaster", "shingles", "paint_green"), ("boards_ochre", "slate", "trim"),
        ("whitewash", "shingles", "paint_blue"), ("boards_blue", "slate", "trim"), ("boards_white", "shingles", "paint_red"),
        ("plaster", "slate", "paint_blue"), ("boards_green", "shingles", "trim"),
    ]
    meshes = []
    for index, (wall, roof, shutters) in enumerate(looks):
        wide, deep = rng.uniform(6.0, 9.0), rng.uniform(7.0, 10.0)
        meshes.append(house(f"House{index}", wide, deep, 1 + (index % 3 > 0) + (index % 4 == 3), wall, roof, rng, shutters))
    taken = []

    def place(x, y, low=0.0):
        if any((x - a) ** 2 + (y - b) ** 2 < 11.5**2 for a, b in taken):
            return
        taken.append((x, y))
        facing = math.degrees(math.atan2(-x, y - 90)) if abs(x) > 1 else 0
        height = max(ground(x, y), low) - 0.4
        index = rng.randrange(len(meshes))
        kit.instance("House", meshes[index], (x, y, height), (0, 0, facing + rng.uniform(-14, 14)), rng.uniform(0.92, 1.12))

    for y in range(24, 420, 12):  # the harbour front, then rows up the hill
        left, right = shore(y)
        place(left - 9 + rng.uniform(-1, 1), y + rng.uniform(-2, 2), 1.4)
        for row in range(1, 6):
            if rng.random() < 0.86 - row * 0.1:
                place(left - 9 - row * 15 + rng.uniform(-3, 3), y + rng.uniform(-4, 4))
        if 40 < y < 230 and rng.random() < 0.5:
            place(right + 12 + rng.uniform(0, 26), y)
    for _ in range(46):  # farms and cottages across the bay
        x = rng.uniform(-420, 420)
        place(x, 772 + 30 * math.sin(x * 0.006) + rng.uniform(4, 70))


def build_quay():
    """The harbour wall along the left shore with its lamps."""
    part = kit.Part("Quay")
    lamps = kit.Part("QuayLamps")
    before = None
    for y in range(-10, 330, 10):
        x = shore(y)[0] + 1.5
        if before:
            length = math.hypot(x - before[0], y - before[1])
            turn = math.degrees(math.atan2(y - before[1], x - before[0]))
            part.box((length + 0.4, 4.5, 4.0), ((x + before[0]) / 2, (y + before[1]) / 2, -0.4), "stone", 0.12, (0, 0, turn))
        before = (x, y)
        if y % 20 == 0:
            lamp_post(lamps, (x + 0.8, y, 1.6))
    part.done()
    lamps.done()


def lamp_post(part, at, high=3.4):
    x, y, z = at
    part.lathe([(0.17, 0), (0.17, 0.12), (0.09, 0.3), (0.055, 0.5), (0.05, high - 0.5), (0.09, high - 0.42), (0.05, high - 0.34), (0.05, high - 0.3), (0, high - 0.3)], at, "iron", 10)
    part.lathe([(0.1, 0), (0.17, 0.32), (0, 0.32)], (x, y, z + high - 0.32), "lamp", 6)
    part.lathe([(0.24, 0), (0.13, 0.14), (0.04, 0.2), (0.03, 0.3), (0, 0.32)], (x, y, z + high), "iron", 6)


def build_lighthouse():
    part = kit.Part("Lighthouse")
    part.lathe([(9, -8), (8, 0), (6.4, 1.6), (0, 1.6)], (0, 0, 0), "stone", 14)
    part.box((6, 5, 3.4), (6.0, 1.5, 3.2), "whitewash", 0.05)
    part.prism([(-3.4, 0), (3.4, 0), (0, 2.2)], 5.8, (6.0, 1.5, 4.9), "slate", 0.05)
    window(part, (6.0, -1.0, 3.4), (1.0, 1.2), True)
    for band in range(6):
        low, high = 1.5 + band * 3.4, 1.5 + (band + 1) * 3.4
        r0, r1 = 3.2 - band * 0.21, 3.2 - (band + 1) * 0.21
        part.lathe([(r0, low), (r1, high)], (0, 0, 0), "boards_red" if band % 2 else "whitewash", 32)
    top = 1.5 + 6 * 3.4
    part.lathe([(1.9, top), (2.7, top + 0.3), (2.7, top + 0.55), (1.5, top + 0.55), (1.5, top + 1.2), (0, top + 1.2)], (0, 0, 0), "stone", 28)
    for step in range(20):
        a = 2 * math.pi * step / 20
        part.tube([(2.55 * math.cos(a), 2.55 * math.sin(a), top + 0.5), (2.55 * math.cos(a), 2.55 * math.sin(a), top + 1.5)], 0.035, "iron", 5)
    for height in (1.0, 1.5):
        part.tube([(2.55 * math.cos(2 * math.pi * s / 28), 2.55 * math.sin(2 * math.pi * s / 28), top + height) for s in range(29)], 0.04, "iron", 5)
    part.lathe([(1.0, top + 1.2), (1.15, top + 2.0), (1.0, top + 2.8), (0, top + 2.8)], (0, 0, 0), "beacon", 16)
    for step in range(8):
        a = 2 * math.pi * step / 8
        part.tube([(1.45 * math.cos(a), 1.45 * math.sin(a), top + 1.2), (1.45 * math.cos(a), 1.45 * math.sin(a), top + 3.2)], 0.05, "iron", 5)
    part.lathe([(1.9, top + 3.1), (1.7, top + 3.3), (0.9, top + 4.3), (0.25, top + 4.7), (0.2, top + 5.0), (0, top + 5.3)], (0, 0, 0), "paint_red", 24)
    x, y = shore(165)[1] - 6, 165
    part.done((x, y, 1.2))


def build_pier(rng):
    """The pier the crowd stands on, from behind the viewer out over the water."""
    part = kit.Part("Pier")
    wide, near, far, top = 11.0, -14.0, 21.0, 1.5
    count = int((far - near) / 0.3)
    for index in range(count):
        y = near + (index + 0.5) * 0.3
        part.box((wide + rng.uniform(-0.1, 0.1), 0.275, 0.09), (rng.uniform(-0.04, 0.04), y, top + rng.uniform(-0.008, 0.008)), "deck", 0.012, (0, 0, rng.uniform(-0.2, 0.2)), 1)
    for x in (-wide / 2 + 0.5, 0, wide / 2 - 0.5):
        part.box((0.3, far - near, 0.35), (x, (near + far) / 2, top - 0.24), "deck", 0.03)
    for y in range(int(near), int(far) + 1, 5):
        for x in (-wide / 2 + 0.15, wide / 2 - 0.15):
            part.lathe([(0.2, -6), (0.19, 0), (0.18, top + 0.5), (0.14, top + 0.6), (0, top + 0.62)], (x, y, 0), "deck", 12)
    part.done()
    rail = kit.Part("PierRail")
    for x in (-wide / 2 + 0.15, wide / 2 - 0.15):
        for y in range(int(near), int(far) + 1, 5):
            rail.box((0.13, 0.13, 1.05), (x, y, top + 0.55), "deck", 0.02)
        for z in (0.55, 1.05):
            rail.box((0.09, far - near, 0.1), (x, (near + far) / 2, top + z), "deck", 0.02)
    for x in range(-5, 6, 2):
        rail.box((0.13, 0.13, 1.05), (x, far - 0.15, top + 0.55), "deck", 0.02)
    for z in (0.55, 1.05):
        rail.box((wide - 0.2, 0.09, 0.1), (0, far - 0.15, top + z), "deck", 0.02)
    rail.done()
    lamps = kit.Part("PierLamps")
    for y in (4, 19):
        for x in (-wide / 2 + 0.6, wide / 2 - 0.6):
            lamp_post(lamps, (x, y, top + 0.04), 3.2)
    # Lantern strings between the posts, the town's own light.
    for x in (-wide / 2 + 0.6, wide / 2 - 0.6):
        string_of_lights(lamps, (x, 4, top + 3.1), (x, 19, top + 3.1), 9)
    string_of_lights(lamps, (-wide / 2 + 0.6, 19, top + 3.1), (wide / 2 - 0.6, 19, top + 3.1), 7)
    lamps.done()


def string_of_lights(part, start, end, count):
    points = []
    for step in range(count * 2 + 1):
        t = step / (count * 2)
        sag = 0.75 * 4 * t * (1 - t)
        points.append(tuple(a + (b - a) * t - (sag if i == 2 else 0) for i, (a, b) in enumerate(zip(start, end))))
    part.tube(points, 0.012, "rope", 5)
    for index in range(1, len(points), 2):
        x, y, z = points[index]
        part.lathe([(0, -0.3), (0.05, -0.29), (0.1, -0.2), (0.1, -0.12), (0.05, -0.03), (0, -0.02)], (x, y, z), "paper_lamp", 10)


def hull_part(part, length, wide, high, name, steps=12):
    """An open wooden hull along y."""
    outer, inner = [], []
    for s in range(steps + 1):
        t = s / steps
        beam = wide / 2 * (math.sin(math.pi * min(t * 0.62 + 0.38, 1.0)) ** 0.7 if t > 0 else 0.92)
        if s == steps:
            beam = 0.03
        lift = high * (1 + 0.45 * t**3)
        y = (t - 0.45) * length
        for shape, store in ((1.0, outer), (0.9, inner)):
            row = []
            for k in range(9):
                a = math.pi * k / 8
                row.append((math.cos(a) * beam * shape, y, lift - math.sin(a) ** 0.7 * lift * shape * 1.12))
            store.append(row)
    part.sheet(outer, name)
    part.sheet([row[::-1] for row in inner], "deck")
    for side in (0, 8):
        part.tube([row[side] for row in outer], 0.05, "trim", 6)
    part.sheet([outer[0], [(p[0] * 0.02, p[1], outer[0][0][2]) for p in outer[0]]], name)


def build_boats(rng):
    row = kit.Part("Rowboat")
    hull_part(row, 4.4, 1.6, 0.55, "paint_blue")
    for y in (-0.9, 0.2, 1.1):
        row.box((1.35, 0.28, 0.05), (0, y, 0.36), "oak", 0.01)
    row_mesh = row.mesh_data()
    sail = kit.Part("Fishing")
    hull_part(sail, 9.0, 3.0, 1.1, "paint_green")
    sail.box((1.7, 2.0, 1.7), (0, -1.4, 1.75), "boards_white", 0.05)
    sail.box((2.0, 2.4, 0.12), (0, -1.4, 2.66), "paint_red", 0.04)
    window(sail, (0, -2.4, 1.95), (1.0, 0.6), True)
    window(sail, (-0.86, -1.4, 1.95), (1.0, 0.6), True, 270)
    window(sail, (0.86, -1.4, 1.95), (1.0, 0.6), True, 90)
    sail.tube([(0, 0.6, 0.6), (0, 0.6, 7.2)], 0.09, "oak", 8, 0.6)
    sail.tube([(0, 0.6, 1.9), (0, -3.6, 3.1)], 0.055, "oak", 7)
    sail.tube([(0, 0.6, 7.0), (0, 4.6, 1.75)], 0.014, "rope", 4)
    sail.tube([(0, 0.6, 7.0), (0, -3.6, 1.4)], 0.014, "rope", 4)
    sail.lathe([(0, 0), (0.1, 0.03), (0.12, 0.24), (0, 0.32)], (0, 0.6, 7.2), "lamp", 8)
    sail_mesh = sail.mesh_data()
    for x, y, turn in ((-24, 32, 24), (-34, 66, -38), (-44, 104, 12), (30, 58, 60), (62, 120, -20), (-70, 170, 80), (96, 230, 35)):
        kit.instance("FishingBoat", sail_mesh, (x, y, -0.35), (0, 0, turn))
    for x, y, turn in ((-9, 12, 8), (-9.6, 17.5, -4), (9.2, 15, 172), (-31, 46, 90), (44, 84, 30), (-46, 80, 70), (18, 46, 130)):
        kit.instance("Rowboat", row_mesh, (x, y, -0.16), (0, 0, turn), rng.uniform(0.9, 1.05))


def build_barge():
    """The long raft the mortars stand on."""
    part = kit.Part("Barge")
    length = MORTAR_GAP * (MORTARS - 1) + 14
    part.box((length, 6, 1.6), (0, BARGE_AWAY, 0.3), "deck", 0.15)
    for index in range(MORTARS):
        x = (index - (MORTARS - 1) / 2) * MORTAR_GAP
        part.box((4, 4, 0.5), (x, BARGE_AWAY, 1.3), "oak", 0.05)
        for dx in (-1.1, 0, 1.1):
            part.lathe([(0.42, 0), (0.42, 2.0), (0.48, 2.05), (0.48, 2.2), (0.36, 2.2), (0.36, 0.3), (0, 0.3)], (x + dx, BARGE_AWAY, 1.4), "iron", 16)
        part.lathe([(0, 0), (0.12, 0.03), (0.16, 0.3), (0, 0.4)], (x + 1.8, BARGE_AWAY - 1.8, 2.2), "lamp", 8)
    part.done()


def tube_rack(part, at):
    """Three mortar tubes on a sledge."""
    x, y, z = at
    part.box((4, 2.4, 0.4), (x, y, z + 0.2), "oak", 0.05)
    for dx in (-1.1, 0, 1.1):
        part.lathe([(0.42, 0), (0.42, 2.0), (0.48, 2.05), (0.48, 2.2), (0.36, 2.2), (0.36, 0.3), (0, 0.3)], (x + dx, y, z + 0.4), "iron", 16)
    part.lathe([(0, 0), (0.12, 0.03), (0.16, 0.3), (0, 0.4)], (x + 1.8, y - 1.1, z + 0.6), "lamp", 8)


def beach_ground(x, y):
    """Height of the sand: flat where the mortars stand, then a dune that faces the pier."""
    u = (x - BEACH[0] + 12) / 100
    v = (y - BEACH[1] - 9 * math.sin(u * 2.2)) / 20
    shore = max(1 - u**6 - max(-v, 0) ** 2, 0) ** 0.6
    dune = 5.2 * max(min((v - 0.15) / 0.75, 1), 0) ** 1.4 * (0.75 + 0.25 * math.sin(u * 9))
    return -0.9 + 2.0 * shore + dune * shore + 0.1 * math.sin(x * 0.9 + y * 0.5)


def people(part, rng, x, y, z, count, wide=1.6):
    """A few standing figures, far away: a coat, shoulders, a head."""
    for _ in range(count):
        px, py, high = x + rng.uniform(-wide, wide), y + rng.uniform(-1.2, 1.2), rng.uniform(1.25, 1.75)
        part.lathe([(0.24, 0), (0.27, high * 0.4), (0.2, high * 0.78), (0.08, high * 0.84), (0.13, high * 0.92), (0, high)], (px, py, z), rng.choice(("paint_blue", "paint_red", "kraft", "slate")), 8)


def build_beach(rng):
    """A beach under a dune off the left shore, nearer than the barge, with fires on it."""
    part = kit.Part("PlaceBeach")
    middle_x, middle_y = BEACH
    rows = []
    for r in range(25):
        rows.append([])
        for c in range(61):
            u = c / 30 - 1
            x, y = middle_x - 12 + u * 100, middle_y + (r / 24 * 2.1 - 1) * 20 + 9 * math.sin(u * 2.2)
            rows[-1].append((x, y, beach_ground(x, y)))
    part.sheet(rows, "sand")
    for index in range(5):
        x = middle_x + (index - 2) * BEACH_GAP
        y = middle_y + 9 * math.sin((x - middle_x + 12) / 100 * 2.2) - 2
        tube_rack(part, (x, y, beach_ground(x, y) - 0.1))
    # Fires with logs round them, people round the fires.
    for x, y in BEACH_FIRES:
        z = beach_ground(x, y) - 0.05
        part.lathe([(0, 0), (0.9, 0.15), (1.0, 0.9), (0.55, 2.0), (0.15, 2.9), (0, 3.3)], (x, y, z), "paper_lamp", 10)
        for a in range(7):
            turn = a * math.tau / 7
            part.tube([(x + math.cos(turn) * 1.3, y + math.sin(turn) * 1.3, z), (x, y, z + 1.3)], 0.16, "oak", 6)
        people(part, rng, x - 4, y + 1, beach_ground(x - 4, y + 1), 3)
        people(part, rng, x + 4, y + 1.5, beach_ground(x + 4, y + 1.5), 2)
    # Net huts on the dune and boats drawn up on the sand.
    for index in range(6):
        x = middle_x - 84 + index * 7.4 + (62 if index > 2 else 0)
        y = middle_y + 9 * math.sin((x - middle_x + 12) / 100 * 2.2) + 12
        z = beach_ground(x, y) - 0.4
        part.box((4.2, 3.6, 3.2), (x, y, z + 1.6), rng.choice(("paint_red", "paint_blue", "boards_white")), 0.04)
        part.prism([(-2.6, 0), (0, 2.1), (2.6, 0)], 4.2, (x, y, z + 3.2), "slate")
        window(part, (x + 0.9, y - 1.82, z + 1.8), (0.9, 0.9), index % 3 != 1)
    part.done()


def build_boat(rng):
    """The Grete in the channel with rafts on both sides, and people on the ice."""
    part = kit.Part("PlaceBoat")
    x0, y0 = BOAT
    rows, low = [], []
    for s in range(25):
        t = s / 24 * 2 - 1
        beam = 5.2 * (1 - abs(t) ** 4.5) ** 0.7 + 0.05
        sheer = 2.6 + 1.1 * t * t
        rows.append([(x0 + t * 25, y0 - beam, sheer), (x0 + t * 24.4, y0 - beam * 0.93, 1.2), (x0 + t * 23, y0 - beam * 0.7, -0.6)])
        low.append([(x0 + t * 23, y0 + beam * 0.7, -0.6), (x0 + t * 24.4, y0 + beam * 0.93, 1.2), (x0 + t * 25, y0 + beam, sheer)])
    part.sheet([row[::-1] for row in rows], "paint_red")
    part.sheet([row[::-1] for row in low], "paint_red")
    part.sheet([[a[0], b[2]] for a, b in zip(rows, low)], "deck")
    part.tube([row[0] for row in rows], 0.14, "trim", 6)
    part.box((27, 6.6, 2.7), (x0 - 1, y0, 4.1), "boards_white", 0.08)
    part.box((29, 7.6, 0.22), (x0 - 1, y0, 5.55), "deck", 0.04)
    part.box((8, 5.4, 2.3), (x0 + 6, y0, 6.8), "boards_white", 0.08)
    part.box((9, 6.2, 0.2), (x0 + 6, y0, 8.05), "paint_red", 0.04)
    for index in range(11):
        window(part, (x0 - 12.6 + index * 2.3, y0 - 3.3, 4.3), (1.2, 1.1), True)
    for index in range(4):
        window(part, (x0 + 3 + index * 2, y0 - 2.7, 7.0), (1.4, 1.0), index != 1)
    part.lathe([(1.15, 0), (1.05, 4.6), (1.15, 4.7), (1.15, 5.0), (0.9, 5.0), (0.9, 3.0)], (x0 - 5, y0, 5.6), "paint_red", 24)
    part.lathe([(1.13, 3.2), (1.13, 4.1)], (x0 - 5, y0, 5.6), "trim", 24)
    for x in (-21, 21):
        part.tube([(x0 + x, y0, 3), (x0 + x, y0, 15)], 0.14, "oak", 7, 0.5)
        part.lathe([(0, 0), (0.18, 0.05), (0.24, 0.4), (0, 0.6)], (x0 + x, y0, 15), "lamp", 8)
    string_of_lights(part, (x0 - 21, y0 - 0.2, 14.8), (x0 - 5, y0 - 0.2, 12.5), 9)
    string_of_lights(part, (x0 - 5, y0 - 0.2, 12.5), (x0 + 21, y0 - 0.2, 14.8), 13)
    for index in range(6):
        x = x0 + (index - 2.5) * BOAT_GAP
        if abs(x - x0) > 20:
            part.box((9, 5, 0.9), (x, y0, 0.25), "deck", 0.1)
        tube_rack(part, (x, y0, 0.7 if abs(x - x0) > 20 else 3.2))
    # Ice on both sides of the channel, with those who walked out on it.
    for side in (-1, 1):
        sheet = []
        for r in range(27):
            y = 26 + r * 13
            inner = 34 + 7 * math.sin(r * 0.9 + side) + 3 * math.sin(r * 2.7)
            sheet.append([(side * (inner + c * 14.5), y, 0.07 + 0.03 * math.sin(c * 2.1 + r)) for c in range(9)])
        part.sheet(sheet if side > 0 else [row[::-1] for row in sheet], "ice")
        for _ in range(26):
            x, y = side * rng.uniform(46, 120), rng.uniform(60, 330)
            people(part, rng, x, y, 0.05, rng.randrange(1, 4))
            part.lathe([(0, 0), (0.1, 0.03), (0.13, 0.25), (0, 0.34)], (x + 0.5, y - 1.3, 0.9), "paper_lamp", 8)
    part.done()


def build_trees(rng):
    """Dark conifers on the slopes, one mesh used many times."""
    part = kit.Part("Spruce")
    part.lathe([(0.22, -1), (0.16, 2), (0, 2)], (0, 0, 0), "deck", 7)
    for level in range(6):
        low, wide = 1.1 + level * 1.15, 2.2 - level * 0.33
        profile = [(wide * 0.2, low + 0.25), (wide, low - 0.15), (wide * 0.55, low + 0.8), (0.05, low + 1.75), (0, low + 1.8)]
        part.lathe(profile, (0, 0, 0), "needles", 9, (0, 0, level * 23))
    mesh = part.mesh_data()
    houses = [o.location for o in kit.bpy.data.objects if o.name.startswith("House")]
    made = 0
    while made < 1500:
        far = rng.random() < 0.3
        x = rng.uniform(-620, 620) if far else rng.choice((rng.uniform(-300, -66), rng.uniform(112, 420)))
        y = rng.uniform(765, 900) if far else rng.uniform(0, 520)
        height = ground(x, y)
        if height < 4 or wave(x * 2.5, y * 2.5, 9.0) < -0.25:
            continue
        if any((x - h.x) ** 2 + (y - h.y) ** 2 < 49 for h in houses):
            continue
        kit.instance("Spruce", mesh, (x, y, height - 0.3), (0, 0, rng.uniform(0, 360)), rng.uniform(0.7, 1.5) * (1.5 if far else 1.0))
        made += 1


def main():
    rng = random.Random(12)
    kit.begin()
    build_land()
    build_houses(rng)
    build_quay()
    build_lighthouse()
    build_pier(rng)
    build_boats(rng)
    build_barge()
    build_beach(rng)
    build_boat(rng)
    build_trees(rng)
    kit.export("town")


main()
