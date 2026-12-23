"""The other places to launch from: beach, ferry, breakwater, castle ruin and hill. Each part
named Place... is in the bay only on its own night."""

import math

import kit
from bay_kit import HILL, HILL_GAP, ground, lamp_post, people, string_of_lights, tube_rack, window

# Middle and spacing of the mortars, as in src/world/bay.gd.
BEACH, BEACH_GAP = (-52.0, 236.0), 44.0
BEACH_FIRES = ((-128, 219), (-88, 226), (-30, 233), (8, 239))
BOAT, BOAT_GAP = (0.0, 285.0), 46.0
MOLE, MOLE_GAP = (66.0, 240.0), 38.0
CASTLE, CASTLE_TOP, CASTLE_GAP = (-84.0, 424.0), 27.0, 30.0


def beach_ground(x, y):
    """Height of the sand: flat where the mortars stand, then a dune that faces the pier."""
    u = (x - BEACH[0] + 12) / 100
    v = (y - BEACH[1] - 9 * math.sin(u * 2.2)) / 20
    shore = max(1 - u**6 - max(-v, 0) ** 2, 0) ** 0.6
    dune = 5.2 * max(min((v - 0.15) / 0.75, 1), 0) ** 1.4 * (0.75 + 0.25 * math.sin(u * 9))
    return -0.9 + 2.0 * shore + dune * shore + 0.1 * math.sin(x * 0.9 + y * 0.5)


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
    """The Grete in the channel with rafts on both sides, and in winter people on the ice."""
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
    part.done()
    # Ice on both sides of the channel, with those who walked out on it. The Grete goes in summer, too.
    ice = kit.Part("PlaceBoatIce")
    for side in (-1, 1):
        sheet = []
        for r in range(27):
            y = 26 + r * 13
            inner = 34 + 7 * math.sin(r * 0.9 + side) + 3 * math.sin(r * 2.7)
            sheet.append([(side * (inner + c * 14.5), y, 0.07 + 0.03 * math.sin(c * 2.1 + r)) for c in range(9)])
        ice.sheet(sheet if side > 0 else [row[::-1] for row in sheet], "ice")
        for _ in range(26):
            x, y = side * rng.uniform(46, 120), rng.uniform(60, 330)
            people(ice, rng, x, y, 0.05, rng.randrange(1, 4))
            ice.lathe([(0, 0), (0.1, 0.03), (0.13, 0.25), (0, 0.34)], (x + 0.5, y - 1.3, 0.9), "paper_lamp", 8)
    ice.done()


def build_mole(rng):
    """The breakwater in front of the lighthouse, boulders and a wall, with a light at its head."""
    part = kit.Part("PlaceMole")
    middle, y = MOLE
    west, east = middle - 104, middle + 142
    part.box((east - west, 5.6, 3.4), ((west + east) / 2, y, 0.9), "stone", 0.2)
    part.box((east - west, 1.1, 1.3), ((west + east) / 2, y + 2.4, 3.1), "stone", 0.12)
    for index in range(150):
        x = west - 4 + (east - west + 4) * index / 149
        side = -1 if index % 3 else 1
        size = rng.uniform(1.5, 2.9)
        turn = (rng.uniform(0, 90), rng.uniform(0, 90), rng.uniform(0, 90))
        part.box((size, size * 0.9, size * 0.8), (x, y + side * rng.uniform(3.2, 5.4), rng.uniform(-0.5, 0.7)), "stone", size * 0.16, turn, 1)
    for index in range(6):
        tube_rack(part, (middle + (index - 2.5) * MOLE_GAP, y - 0.6, 2.6))
    for index in range(9):
        x = west + 10 + index * 27
        lamp_post(part, (x, y + 1.2, 2.6), 3.6)
        people(part, rng, x + 7, y - 1.4, 2.6, rng.randrange(2, 5), 3.0)
    part.lathe([(2.6, 0), (2.2, 3.2), (2.5, 3.3), (2.5, 3.6), (1.3, 3.6), (1.3, 5.2), (0, 6.1)], (west + 3, y, 2.4), "boards_red", 18)
    part.lathe([(0.9, 0), (1.0, 0.7), (0, 1.0)], (west + 3, y, 6.3), "lamp", 12)
    part.done()


def rock(x, y):
    """Height of the castle rock: steep to the water, level on top."""
    away = math.hypot((x - CASTLE[0]) / 84, (y - CASTLE[1]) / 46)
    rough = 1.9 * math.sin(x * 0.21 + y * 0.13) + 1.3 * math.sin(x * 0.47 - y * 0.36 + 1.0)
    share = min(max((1.06 - away) / 0.4, 0.0), 1.0)
    return -4.0 + (CASTLE_TOP + 4.0) * share**0.72 + rough * (0.25 + 1.2 * share * (1 - share) * 2)


def wall(part, start, end, low, high, rng):
    """A piece of curtain wall that has been falling down for two hundred years."""
    (x0, y0), (x1, y1) = start, end
    length = math.hypot(x1 - x0, y1 - y0)
    turn = math.degrees(math.atan2(y1 - y0, x1 - x0))
    count = max(int(length / 3.2), 1)
    left = high
    for index in range(count):
        t = (index + 0.5) / count
        left = min(max(left + rng.uniform(-1.7, 1.5), high * 0.42), high)
        at = (x0 + (x1 - x0) * t, y0 + (y1 - y0) * t, low + left / 2 - 1.5)
        part.box((length / count + 0.3, 2.2, left + 3), at, "stone", 0.18, (0, 0, turn), 1)
        if left > high * 0.8 and index % 2:
            part.box((1.5, 2.3, 1.3), (at[0], at[1], low + left + 0.6), "stone", 0.12, (0, 0, turn), 1)


def tower(part, x, y, low, high, wide, rng):
    """A round tower with a bite taken out of its crown, and one window somebody forgot."""
    sides = 26
    rows = []
    for level in range(8):
        rows.append([])
        for s in range(sides + 1):
            a = 2 * math.pi * s / sides
            crown = high * (0.78 + 0.16 * math.sin(a + x) + 0.07 * math.sin(a * 3 + y))
            r = wide * (1.12 - 0.12 * min(level / 2, 1)) + 0.12 * math.sin(a * 7 + level)
            rows[-1].append((x + math.cos(a) * r, y + math.sin(a) * r, low - 3 + (crown + 3) * level / 7))
    part.sheet(rows, "stone")
    part.sheet([[(x + (px - x) * 0.72, y + (py - y) * 0.72, pz) for px, py, pz in row] for row in rows][::-1], "stone")
    part.sheet([rows[-1], [(x + (px - x) * 0.72, y + (py - y) * 0.72, pz - 0.2) for px, py, pz in rows[-1]]], "stone")
    window(part, (x, y - wide * 1.02, low + high * rng.uniform(0.35, 0.5)), (0.9, 1.9), True)


def build_castle(rng):
    """The ruin on its rock near the left shore. It always stands there; somebody has to be
    paid to carry mortars up."""
    part = kit.Part("Castle")
    cx, cy = CASTLE
    rows = [[(cx + (c / 46 - 0.5) * 200, cy + (r / 26 - 0.5) * 112, rock(cx + (c / 46 - 0.5) * 200, cy + (r / 26 - 0.5) * 112)) for c in range(47)] for r in range(27)]
    part.sheet(rows, "ground")
    top = CASTLE_TOP
    tower(part, cx - 56, cy - 4, top, 25, 6.4, rng)
    tower(part, cx + 57, cy + 2, top, 15, 5.4, rng)
    tower(part, cx + 6, cy + 25, top, 34, 7.2, rng)
    wall(part, (cx - 50, cy + 2), (cx + 1, cy + 23), top, 9.0, rng)
    wall(part, (cx + 12, cy + 22), (cx + 52, cy + 6), top, 8.0, rng)
    wall(part, (cx - 50, cy - 7), (cx - 12, cy - 19), top, 4.6, rng)
    wall(part, (cx + 20, cy - 18), (cx + 52, cy - 4), top, 4.0, rng)
    # The great hall: a gable with the hole where the window was.
    for side in (-1, 1):
        part.box((3.4, 2.4, 13), (cx - 26 + side * 7.4, cy + 7, top + 5.5), "stone", 0.2)
    for step in range(9):
        a = math.pi * step / 8
        part.box((2.5, 2.3, 2.0), (cx - 26 - math.cos(a) * 6.6, cy + 7, top + 11 + math.sin(a) * 6.2), "stone", 0.15, (0, 90 - math.degrees(a), 0), 1)
    part.done()
    racks = kit.Part("PlaceCastle")
    for index in range(6):
        x = cx + (index - 2.5) * CASTLE_GAP * 0.62
        tube_rack(racks, (cx + (index - 2.5) * CASTLE_GAP, cy - 9, max(rock(cx + (index - 2.5) * CASTLE_GAP, cy - 9), 2) - 0.2))
        racks.lathe([(0, 0), (0.5, 0.1), (0.55, 0.7), (0.2, 1.6), (0, 2.0)], (x + 6, cy - 21, max(rock(x + 6, cy - 21), 2)), "paper_lamp", 9)
        people(racks, rng, x, cy - 15, max(rock(x, cy - 15), 2), 3, 3.4)
    string_of_lights(racks, (cx - 56, cy - 11, top + 15), (cx - 26, cy + 5, top + 17), 11)
    string_of_lights(racks, (cx - 26, cy + 5, top + 17), (cx + 6, cy + 17, top + 22), 11)
    string_of_lights(racks, (cx + 6, cy + 17, top + 22), (cx + 57, cy - 4, top + 11), 17)
    racks.done()


def build_hill(rng):
    """Seven racks on the bald top, a fire at each end, and carts from the villages behind."""
    part = kit.Part("PlaceHill")
    hx, hy = HILL
    for index in range(7):
        x = hx + (index - 3) * HILL_GAP
        tube_rack(part, (x, hy, ground(x, hy) - 0.15))
    for side in (-1, 1):
        x, y = hx + side * 62, hy - 26
        z = ground(x, y) - 0.1
        part.lathe([(0, 0), (1.5, 0.2), (1.7, 1.6), (0.9, 3.6), (0.25, 5.2), (0, 5.9)], (x, y, z), "paper_lamp", 11)
        for a in range(9):
            turn = a * math.tau / 9
            part.tube([(x + math.cos(turn) * 2.1, y + math.sin(turn) * 2.1, z), (x, y, z + 2.6)], 0.2, "oak", 6)
    for index in range(15):
        x, y = hx - 84 + index * 12, hy - 31 - 5 * math.sin(index * 1.3)
        people(part, rng, x, y, ground(x, y), rng.randrange(3, 6), 3.6)
        if index % 3 == 1:
            z = ground(x, y + 9)
            part.box((3.4, 1.8, 0.9), (x, y + 9, z + 1.2), "oak", 0.05, (0, 0, 12 * index), 1)
            for dx in (-1.1, 1.1):
                part.lathe([(0, -0.08), (0.62, -0.07), (0.66, 0), (0.62, 0.07), (0, 0.08)], (x + dx, y + 8, z + 0.6), "oak", 14, (90, 0, 12 * index))
            part.lathe([(0, 0), (0.12, 0.03), (0.15, 0.3), (0, 0.4)], (x, y + 9, z + 1.7), "lamp", 8)
    # The way up from the town, a lamp at every bend.
    for index in range(17):
        t = index / 16
        x, y = -128 - 62 * t + 13 * math.sin(t * 13), 196 + 104 * t
        lamp_post(part, (x, y, ground(x, y) - 0.1), 3.8)
    part.done()


def build(rng):
    build_beach(rng)
    build_boat(rng)
    build_mole(rng)
    build_castle(rng)
    build_hill(rng)
