"""What every part of Lantern Bay is built with: the lie of the land, lamps, windows, people far
away, and the racks with the mortars."""

import math

# The bald hill over the town: middle and height of its top, as in src/world/bay.gd.
HILL, HILL_TOP, HILL_GAP = (-215.0, 330.0), 62.0, 30.0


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


def hill_share(x, y):
    """1 on the bald top of the hill over the town, 0 where the slope of the bay takes over."""
    away = math.hypot((x - HILL[0]) / 128, (y - HILL[1]) / 78)
    return 1 - smooth(0.62, 1.3, away)


def ground(x, y):
    """Height of the land. The far side of the bay closes with mountains."""
    left, right = shore(y)
    inland = max(left - x, x - right, y - 760 - 30 * math.sin(x * 0.006))
    if inland <= 0:
        return -3.0 + 3.0 * smooth(-14, 0, inland)
    rise = 26 * smooth(0, 130, inland) + 0.24 * max(inland - 60, 0)
    rough = 1 + 0.5 * wave(x, y, 3.0)
    rocky = 1.6 * smooth(0, 8, inland)
    high = rocky + rise * rough * smooth(0, 60, inland) * 0.92
    return high + (HILL_TOP - high) * hill_share(x, y) * smooth(-4, 105, inland)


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


def lamp_post(part, at, high=3.4):
    x, y, z = at
    part.lathe([(0.17, 0), (0.17, 0.12), (0.09, 0.3), (0.055, 0.5), (0.05, high - 0.5), (0.09, high - 0.42), (0.05, high - 0.34), (0.05, high - 0.3), (0, high - 0.3)], at, "iron", 10)
    part.lathe([(0.1, 0), (0.17, 0.32), (0, 0.32)], (x, y, z + high - 0.32), "lamp", 6)
    part.lathe([(0.24, 0), (0.13, 0.14), (0.04, 0.2), (0.03, 0.3), (0, 0.32)], (x, y, z + high), "iron", 6)


def paper_lantern(part, at, wide=0.13, high=0.27):
    """A round paper lantern that hangs from at: paper over thin hoops, a dark ring at both ends."""
    x, y, z = at
    rings = 12
    outline = [(wide * 0.36, -high)]
    for ring in range(1, rings * 2):
        t = ring / (rings * 2)
        hoop = 1.0 if ring % 2 == 0 else 0.965
        outline.append((wide * (0.36 + 0.64 * math.sin(math.pi * t) ** 0.7) * hoop, -high * (1 - t)))
    outline.append((wide * 0.36, 0))
    part.lathe(outline, (x, y, z - 0.03), "paper_lamp", 22)
    for end in (-high - 0.012, -0.012):
        part.lathe([(0, 0), (wide * 0.4, 0), (wide * 0.4, 0.024), (0, 0.024)], (x, y, z - 0.03 + end), "iron", 14)


def string_of_lights(part, start, end, count):
    points = []
    for step in range(count * 2 + 1):
        t = step / (count * 2)
        sag = 0.75 * 4 * t * (1 - t)
        points.append(tuple(a + (b - a) * t - (sag if i == 2 else 0) for i, (a, b) in enumerate(zip(start, end))))
    part.tube(points, 0.012, "rope", 5)
    for index in range(1, len(points), 2):
        paper_lantern(part, points[index])


def tube_rack(part, at):
    """Three mortar tubes on a sledge."""
    x, y, z = at
    part.box((4, 2.4, 0.4), (x, y, z + 0.2), "oak", 0.05)
    for dx in (-1.1, 0, 1.1):
        part.lathe([(0.42, 0), (0.42, 2.0), (0.48, 2.05), (0.48, 2.2), (0.36, 2.2), (0.36, 0.3), (0, 0.3)], (x + dx, y, z + 0.4), "iron", 16)
    part.lathe([(0, 0), (0.12, 0.03), (0.16, 0.3), (0, 0.4)], (x + 1.8, y - 1.1, z + 0.6), "lamp", 8)


def people(part, rng, x, y, z, count, wide=1.6):
    """A few standing figures, far away: a coat, shoulders, a head."""
    for _ in range(count):
        px, py, high = x + rng.uniform(-wide, wide), y + rng.uniform(-1.2, 1.2), rng.uniform(1.25, 1.75)
        part.lathe([(0.24, 0), (0.27, high * 0.4), (0.2, high * 0.78), (0.08, high * 0.84), (0.13, high * 0.92), (0, high)], (px, py, z), rng.choice(("paint_blue", "paint_red", "kraft", "slate")), 8)
