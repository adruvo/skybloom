"""What the workshop can give the town: parts named Gift_..., in the bay from the evening they
are paid for."""

import math

import kit
from bay_kit import lamp_post, string_of_lights, window
from places import CASTLE, CASTLE_TOP, rock


def build_water_lamps(rng):
    """Seventy paper lamps on the water in front of the pier, a lane left free in the middle."""
    part = kit.Part("Gift_WATER_LAMPS")
    made = 0
    while made < 70:
        x, y = rng.uniform(-52, 60), rng.uniform(27, 150)
        if abs(x) < 5 + y * 0.03:
            continue
        made += 1
        size = rng.uniform(0.36, 0.5)
        part.box((size * 2.1, size * 2.1, 0.08), (x, y, 0.02), "oak", 0.02, (0, 0, rng.uniform(0, 90)), 1)
        part.lathe([(size * 0.72, 0), (size * 0.9, size * 0.5), (size * 0.78, size * 1.7), (size * 0.5, size * 1.9)], (x, y, 0.06), "paper_lamp" if made % 4 else "lamp", 8)
    part.done()


def build_fleet(rng):
    """The boats of the bay with lamps up to the mast heads and along the rail."""
    part = kit.Part("Gift_FLEET")
    for x, y, turn in ((-24, 32, 24), (-34, 66, -38), (-44, 104, 12), (30, 58, 60), (62, 120, -20), (-70, 170, 80), (96, 230, 35)):
        a = math.radians(turn)

        def at(across, along, high):
            return (x + math.cos(a) * across - math.sin(a) * along, y + math.sin(a) * across + math.cos(a) * along, high - 0.35)

        string_of_lights(part, at(0, 0.6, 7.3), at(0, 4.6, 2.2), 8)
        string_of_lights(part, at(0, 0.6, 7.3), at(0, -3.9, 2.4), 8)
        for side in (-1, 1):
            string_of_lights(part, at(side * 1.35, -3.6, 2.5), at(side * 1.0, 3.0, 2.7), 9)
            string_of_lights(part, at(0, 0.6, 7.3), at(side * 1.4, -1.0, 2.6), 6)
    part.done()


def build_bandstand(rng):
    """An eight sided pavilion on piles to the left of the pier, where the brass band sits."""
    part = kit.Part("Gift_BANDSTAND")
    cx, cy, top = -17.0, 21.0, 1.7
    corners = [(cx + math.cos(math.radians(22.5 + 45 * k)) * 4.6, cy + math.sin(math.radians(22.5 + 45 * k)) * 4.6) for k in range(8)]
    part.lathe([(0, -0.45), (4.9, -0.45), (5.0, -0.3), (5.0, 0), (0, 0)], (cx, cy, top), "deck", 8, (0, 0, 22.5))
    for index, (x, y) in enumerate(corners):
        after = corners[(index + 1) % 8]
        part.lathe([(0.2, -7), (0.19, 0), (0, 0)], (x, y, top - 0.2), "deck", 9)
        part.lathe([(0.15, 0), (0.15, 0.25), (0.075, 0.4), (0.07, 2.9), (0.14, 3.05), (0.14, 3.2), (0, 3.2)], (x, y, top), "boards_white", 12)
        if index != 5:
            for z in (0.45, 0.95):
                part.tube([(x, y, top + z), (after[0], after[1], top + z)], 0.045, "boards_white", 6)
            for step in range(1, 8):
                t = step / 8
                px, py = x + (after[0] - x) * t, y + (after[1] - y) * t
                part.tube([(px, py, top + 0.45), (px, py, top + 0.95)], 0.02, "boards_white", 5)
        string_of_lights(part, (x, y, top + 3.15), (after[0], after[1], top + 3.15), 5)
    part.lathe([(5.4, 3.1), (5.3, 3.25), (3.2, 4.3), (1.1, 5.0), (0.9, 5.7), (0.5, 6.3), (0.12, 6.7), (0.08, 7.5), (0, 7.6)], (cx, cy, top), "slate", 8, (0, 0, 22.5))
    part.lathe([(5.3, 3.2), (3.0, 4.2), (0, 4.9)][::-1], (cx, cy, top - 0.08), "boards_white", 8, (0, 0, 22.5))
    part.lathe([(0, 0), (0.3, 0.06), (0.4, 0.5), (0, 0.8)], (cx, cy, top + 3.6), "lamp", 12)
    # Five chairs, five stands, and a horn that somebody left on a chair.
    for index in range(5):
        a = math.radians(205 + index * 32)
        x, y = cx + math.cos(a) * 2.5, cy + math.sin(a) * 2.5
        part.box((0.42, 0.42, 0.05), (x, y, top + 0.46), "oak", 0.01, (0, 0, math.degrees(a)), 1)
        part.box((0.05, 0.42, 0.5), (x + math.cos(a) * 0.2, y + math.sin(a) * 0.2, top + 0.75), "oak", 0.01, (0, 0, math.degrees(a)), 1)
        for dx, dy in ((-0.17, -0.17), (0.17, -0.17), (-0.17, 0.17), (0.17, 0.17)):
            part.tube([(x + dx, y + dy, top), (x + dx, y + dy, top + 0.46)], 0.018, "iron", 5)
        sx, sy = cx + math.cos(a) * 1.5, cy + math.sin(a) * 1.5
        part.tube([(sx, sy, top), (sx, sy, top + 1.05)], 0.016, "iron", 5)
        part.box((0.4, 0.03, 0.3), (sx, sy, top + 1.15), "trim", 0.005, (-20, 0, math.degrees(a) + 90), 1)
    for step in range(12):
        part.box((0.3, 1.3, 0.09), (cx + 5.0 + step * 0.56, cy + 0.2, top - 0.05), "deck", 0.01, segments=1)
    part.done()


def build_carousel(rng):
    """A small roundabout on the harbour front with ten horses, two of them with all their legs.
    Its own part, so that the game can turn it."""
    foot = kit.Part("Gift_CAROUSEL")
    foot.lathe([(0, -3), (6.4, -3), (6.6, 0), (6.4, 0.25), (0, 0.25)], (0, 0, 0), "stone", 28)
    foot.lathe([(6.2, 5.0), (6.0, 5.3), (3.2, 6.7), (0.7, 7.6), (0.3, 8.4), (0, 8.7)], (0, 0, 0), "boards_red", 20)
    foot.lathe([(6.2, 4.5), (6.25, 5.05), (6.2, 5.1)], (0, 0, 0), "boards_white", 20)
    foot.lathe([(6.1, 4.6), (0, 4.9)][::-1], (0, 0, 0), "boards_white", 20)
    for index in range(40):
        a = math.tau * index / 40
        foot.lathe([(0, -0.12), (0.12, 0), (0, 0.12)], (math.cos(a) * 6.32, math.sin(a) * 6.32, 4.75), "lamp", 7)
    foot.lathe([(1.0, 0.25), (1.0, 4.6)], (0, 0, 0), "trim", 12)
    for x, y in ((-9, 2), (-9, -5)):
        lamp_post(foot, (x, y, 0.1), 3.6)
    foot.done((-71.0, 62.0, 2.0))
    ride = kit.Part("Gift_CAROUSEL_Ride")
    ride.lathe([(1.1, 0.3), (5.9, 0.3), (5.9, 0.5), (1.1, 0.5)][::-1], (0, 0, 0), "deck", 24)
    for index in range(10):
        a = math.tau * index / 10
        reach = 4.7 if index % 2 else 3.1
        x, y = math.cos(a) * reach, math.sin(a) * reach
        up = 1.5 + 0.35 * math.sin(index * 2.1)
        turn = math.degrees(a) + 90
        colour = ("boards_white", "paint_red", "trim", "paint_blue", "kraft")[index % 5]
        ride.tube([(x, y, 0.5), (x, y, 4.6)], 0.045, "trim", 7)
        ride.lathe([(0, -0.62), (0.2, -0.55), (0.3, -0.2), (0.27, 0.2), (0.31, 0.5), (0, 0.62)], (x, y, up), colour, 12, (0, 90, turn))
        ahead = (math.cos(math.radians(turn)), math.sin(math.radians(turn)))
        ride.tube([(x + ahead[0] * 0.45, y + ahead[1] * 0.45, up + 0.1), (x + ahead[0] * 0.75, y + ahead[1] * 0.75, up + 0.65), (x + ahead[0] * 1.05, y + ahead[1] * 1.05, up + 0.55)], 0.17, colour, 9, 0.6)
        for along, across in ((0.4, 0.14), (0.4, -0.14), (-0.42, 0.14), (-0.42, -0.14)):
            px, py = x + ahead[0] * along - ahead[1] * across, y + ahead[1] * along + ahead[0] * across
            ride.tube([(px, py, up - 0.1), (px + ahead[0] * 0.18, py + ahead[1] * 0.18, up - 0.55), (px, py, up - 0.85)], 0.06, colour, 6, 0.7)
    ride.done((-71.0, 62.0, 2.0))


def on_the_rock(share, turn):
    """A place on the front of the castle rock: share is how far up, turn is where around."""
    away = 1.06 - 0.4 * share
    x = CASTLE[0] + 84 * away * math.cos(math.radians(turn))
    y = CASTLE[1] + 46 * away * math.sin(math.radians(turn))
    return (x, y, max(rock(x, y), 0.4))


def build_castle_path(rng):
    """Lamps up to the ruin in three bends, a light in every window that is left, and a fire on
    each tower. All of it is big, it is seen from four hundred metres."""
    part = kit.Part("Gift_CASTLE_PATH")
    bends = ((-28, -122, 22), (-118, -52, 15), (-58, -96, 8))
    total, made = sum(bend[2] for bend in bends), 0
    for start, end, count in bends:
        for index in range(count):
            x, y, z = on_the_rock(0.06 + 0.9 * made / total, start + (end - start) * index / count)
            part.tube([(x, y, z - 1), (x, y, z + 2.6)], 0.12, "iron", 6)
            part.lathe([(0.35, 0), (0.75, 0.45), (0.8, 1.0), (0.5, 1.6), (0, 1.7)], (x, y, z + 2.2), "lamp" if made % 5 == 0 else "paper_lamp", 9)
            made += 1
    cx, cy = CASTLE
    for x, y, high, wide, levels in ((-56, -4, 25, 6.4, (0.22, 0.58)), (57, 2, 15, 5.4, (0.3,)), (6, 25, 34, 7.2, (0.2, 0.62))):
        for level in levels:
            for turn in (-32, 32) if level < 0.5 else (0,):
                a = math.radians(turn - 90)
                window(part, (cx + x + math.cos(a) * wide * 1.06, cy + y + math.sin(a) * wide * 1.06, CASTLE_TOP + high * level), (1.3, 2.5), True, turn)
        crown = CASTLE_TOP + high * 0.98
        part.tube([(cx + x, cy + y, CASTLE_TOP), (cx + x, cy + y, crown)], 0.3, "iron", 7)
        part.lathe([(0.5, 0), (1.3, 0.9), (1.2, 1.8), (0.5, 3.2), (0, 3.6)], (cx + x, cy + y, crown), "lamp", 11)
    # The great hall: five lanterns hang where the window was.
    for index in range(5):
        x, z = cx - 26 + (index - 2) * 2.5, CASTLE_TOP + 9.5 - abs(index - 2) * 1.6
        part.lathe([(0.3, 0), (0.75, 0.5), (0.75, 1.3), (0.3, 1.8), (0, 1.9)], (x, cy + 6, z), "paper_lamp", 10)
    part.done()


def build(rng):
    build_water_lamps(rng)
    build_fleet(rng)
    build_bandstand(rng)
    build_carousel(rng)
    build_castle_path(rng)
