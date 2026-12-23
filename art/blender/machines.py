"""Machines for the workshop: bought once, they change how the hands work. The names end in the
ids of src/data/goods.gd, like the comforts. Next to them small models of what can be given to
the town, which only ever stand on the shelf of the store."""

import math

import kit

TOP = 0.95


def ring_of(count, radius, z=0.0, start=0.0):
    return [(math.cos(start + math.tau * k / count) * radius, math.sin(start + math.tau * k / count) * radius, z) for k in range(count)]


def scale():
    """Three brass measures on a board: a quarter, a half and three quarters."""
    part = kit.Part("Comfort_SCALE")
    part.box((0.3, 0.12, 0.016), (0, 0, 0.008), "oak", 0.004)
    for x, r, high in ((-0.1, 0.026, 0.04), (-0.015, 0.034, 0.055), (0.088, 0.042, 0.07)):
        part.lathe([(0, 0), (r, 0), (r * 1.05, 0.003), (r, 0.007), (r, high), (r * 1.06, high + 0.003), (r * 0.92, high + 0.003), (r * 0.92, 0.012), (0, 0.012)], (x, 0, 0.016), "brass", 30)
        part.lathe([(0, 0), (r * 0.9, 0.0), (0, 0.006)], (x, 0, 0.016 + high * 0.72), "ink", 24)
        part.tube([(x, -r, 0.03), (x, -r - 0.018, 0.033), (x, -r - 0.018, 0.012 + high * 0.8), (x, -r, 0.016 + high * 0.85)], 0.0032, "brass", 8)
    part.done((1.14, -0.3, TOP), (0, 0, -16))


def winder():
    """A crank with a roll of paper that lays all ten strips in one go. Screwed to the bench."""
    part = kit.Part("Comfort_WINDER")
    part.box((0.18, 0.2, 0.025), (0, 0, 0.0125), "dark_oak", 0.005)
    for y in (-0.085, 0.085):
        part.box((0.11, 0.016, 0.21), (0, y, 0.12), "iron", 0.006)
        part.lathe([(0, 0), (0.022, 0), (0.022, 0.012), (0, 0.012)], (0, y + (0.02 if y > 0 else -0.008), 0.18), "brass", 20, (90, 0, 0))
    part.lathe([(0, -0.074), (0.048, -0.074), (0.05, -0.07), (0.05, 0.07), (0.048, 0.074), (0, 0.074)], (0, 0, 0.18), "kraft", 32, (90, 0, 0))
    part.lathe([(0, -0.07), (0.015, -0.07), (0.016, 0.07), (0, 0.07)], (-0.03, 0, 0.085), "steel", 16, (90, 0, 0))
    part.tube([(0, -0.09, 0.18), (0, -0.12, 0.18), (0.055, -0.122, 0.225)], 0.006, "iron", 8)
    part.lathe([(0, 0), (0.01, 0.002), (0.013, 0.02), (0.01, 0.045), (0, 0.047)], (0.055, -0.122, 0.225), "oak", 14, (90, 0, 0))
    part.sheet([[(-0.045, y, 0.2), (-0.075, y, 0.12), (-0.1, y, 0.035), (-0.16, y, 0.028)] for y in (-0.055, 0.055)], "kraft")
    part.done((1.28, 0.12, TOP), (0, 0, 8))


def twin_rack():
    """Two tubes side by side: the last shell goes up next to the new one."""
    part = kit.Part("Comfort_TWIN_RACK")
    for z in (0.14, 0.5):
        part.box((0.5, 0.25, 0.045), (0, 0, z), "oak", 0.006)
    for x in (-0.235, 0.235):
        for y in (-0.1, 0.1):
            part.box((0.05, 0.05, 0.6), (x, y, 0.3), "dark_oak", 0.006)
    for x, paint in ((-0.11, "steel"), (0.11, "brass")):
        part.lathe([(0, 0.03), (0.07, 0.03), (0.072, 0.04), (0.072, 0.7), (0.082, 0.705), (0.082, 0.73), (0.062, 0.73), (0.062, 0.12), (0, 0.12)], (x, 0, 0), paint, 32)
    part.done((-1.72, 0.12, 0.0), (0, 0, 10))


def slow_glass():
    """A lighthouse keeper's glass on three legs, with a wheel of lenses that takes its time."""
    part = kit.Part("Comfort_SLOW_GLASS")
    for a in range(3):
        c, s = math.cos(math.radians(90 + a * 120)), math.sin(math.radians(90 + a * 120))
        part.tube([(c * 0.03, s * 0.03, 0.98), (c * 0.24, s * 0.24, 0.0)], 0.014, "oak", 10)
        part.tube([(c * 0.135, s * 0.135, 0.48), (0, 0, 0.42)], 0.005, "brass", 6)
    part.lathe([(0, 0), (0.045, 0), (0.045, 0.03), (0.02, 0.04), (0.018, 0.09), (0, 0.09)], (0, 0, 0.96), "brass", 24)
    turn = (-62, 0, 0)
    c, s = math.cos(math.radians(62)), math.sin(math.radians(62))

    def along(t):
        return (0, t * s, 1.09 + t * c)

    part.lathe([(0.03, -0.24), (0.034, -0.24), (0.034, -0.02), (0.042, 0.0), (0.042, 0.2), (0.05, 0.21), (0.05, 0.26), (0.044, 0.26), (0.03, -0.1)], along(0), "brass", 32, turn)
    part.lathe([(0, 0.252), (0.043, 0.252), (0.02, 0.262), (0, 0.264)], along(0), "glass", 28, turn)
    part.lathe([(0, -0.012), (0.088, -0.012), (0.09, 0.0), (0.088, 0.012), (0, 0.012)], along(0.02), "case", 32, turn)
    for x, y, _ in ring_of(6, 0.062):
        part.lathe([(0, 0), (0.019, 0), (0.021, 0.002), (0.019, 0.005), (0, 0.006)], (x, 0.02 * s + y * c + 0.012 * s, 1.09 + 0.02 * c - y * s + 0.012 * c), "brass", 16, turn)
    part.done((1.86, 0.02, 0.0), (0, 0, -20))


def spare_mortar(name, at, turn, size):
    part = kit.Part("Comfort_" + name)
    r = 0.125 * size
    part.lathe([(0, 0.05), (r, 0.05), (r * 1.04, 0.06), (r * 1.04, 0.95), (r * 1.17, 0.955), (r * 1.17, 1.0), (r * 0.9, 1.0), (r * 0.9, 0.2), (0, 0.2)], (0, 0, 0), "steel", 40)
    for z in (0.28, 0.68):
        part.lathe([(r * 1.05, z), (r * 1.13, z + 0.006), (r * 1.13, z + 0.034), (r * 1.05, z + 0.04)], (0, 0, 0), "iron", 40)
    part.box((r * 3.4, r * 3.4, 0.05), (0, 0, 0.025), "oak", 0.008)
    for a in range(4):
        c, s = math.cos(math.radians(45 + a * 90)), math.sin(math.radians(45 + a * 90))
        part.tube([(c * r * 2.1, s * r * 2.1, 0.05), (c * r * 1.04, s * r * 1.04, 0.32)], 0.012, "iron", 8)
    part.done(at, (0, 0, turn))


def water_lamp():
    part = kit.Part("GiftModel_WATER_LAMPS")
    part.box((0.15, 0.15, 0.014), (0, 0, 0.007), "oak", 0.003)
    part.lathe([(0.05, 0), (0.062, 0.035), (0.054, 0.12), (0.036, 0.134)], (0, 0, 0.014), "lamp", 8)
    for z in (0.02, 0.075, 0.13):
        part.lathe([(0.05 if z != 0.075 else 0.06, 0), (0.054 if z != 0.075 else 0.0635, 0.002), (0.05 if z != 0.075 else 0.06, 0.004)], (0, 0, z), "dark_oak", 8)
    part.done()


def small_fleet():
    part = kit.Part("GiftModel_FLEET")
    part.box((0.26, 0.09, 0.012), (0, 0, 0.006), "dark_oak", 0.003)
    for x, paint in ((-0.07, "paint_red"), (0.06, "paint_blue")):
        rows = []
        for index in range(9):
            t = index / 8 * 2 - 1
            wide = 0.022 * (1 - abs(t) ** 2.6) + 0.001
            rows.append([(x + t * 0.055, side * wide * k, 0.016 + 0.006 * t * t + z * 0.024) for side, k, z in ((-1, 1.0, 1.0), (-1, 0.6, 0.2), (1, 0.0, 0.0), (1, 0.6, 0.2), (1, 1.0, 1.0))])
        part.sheet(rows, paint)
        part.tube([(x, 0, 0.02), (x, 0, 0.15)], 0.0018, "dark_oak", 6)
        for end in (-0.055, 0.055):
            for k in range(1, 6):
                at = (x + end * k / 6, 0, 0.148 - 0.105 * k / 6)
                part.lathe([(0, -0.0032), (0.0032, 0), (0, 0.0032)], at, "lamp", 8)
    part.done()


def small_bandstand():
    part = kit.Part("GiftModel_BANDSTAND")
    part.lathe([(0, 0), (0.1, 0), (0.1, 0.018), (0, 0.018)], (0, 0, 0), "deck", 8, (0, 0, 22.5))
    for x, y, _ in ring_of(8, 0.086, start=math.radians(22.5)):
        part.tube([(x, y, 0.018), (x, y, 0.1)], 0.0032, "enamel", 8)
        part.lathe([(0, -0.004), (0.004, 0), (0, 0.004)], (x, y, 0.096), "lamp", 8)
    part.lathe([(0.108, 0), (0.106, 0.004), (0.06, 0.03), (0.022, 0.045), (0.016, 0.062), (0.003, 0.072), (0, 0.09)], (0, 0, 0.1), "slate", 8, (0, 0, 22.5))
    part.done()


def small_carousel():
    part = kit.Part("GiftModel_CAROUSEL")
    part.lathe([(0, 0), (0.095, 0), (0.095, 0.014), (0, 0.014)], (0, 0, 0), "paint_red", 28)
    part.tube([(0, 0, 0.014), (0, 0, 0.13)], 0.012, "brass", 14)
    for index, (x, y, _) in enumerate(ring_of(8, 0.07)):
        part.tube([(x, y, 0.014), (x, y, 0.125)], 0.0018, "brass", 6)
        a = math.atan2(y, x) + math.pi / 2
        c, s = math.cos(a), math.sin(a)
        high = 0.05 + 0.014 * (index % 2)
        part.tube([(x - c * 0.018, y - s * 0.018, high), (x + c * 0.014, y + s * 0.014, high), (x + c * 0.022, y + s * 0.022, high + 0.017)], 0.0072, "enamel" if index % 2 else "paint_blue", 8, 0.7)
    part.lathe([(0.105, 0), (0.105, 0.012), (0.05, 0.035), (0.012, 0.055), (0, 0.075)], (0, 0, 0.122), "paint_red", 16)
    for x, y, _ in ring_of(12, 0.105):
        part.lathe([(0, -0.0036), (0.0036, 0), (0, 0.0036)], (x, y, 0.128), "lamp", 8)
    part.done()


def small_castle():
    part = kit.Part("GiftModel_CASTLE_PATH")

    def ground(away):
        return 0.075 * min(max((1 - away) / 0.6, 0), 1) ** 0.7

    rows = [[(math.cos(math.tau * k / 24) * 0.12 * away, math.sin(math.tau * k / 24) * 0.09 * away, ground(away)) for k in range(25)] for away in (1.0, 0.85, 0.7, 0.55, 0.4, 0.2, 0.0)]
    part.sheet(rows, "stone")
    for x, y, high, wide in ((-0.032, 0.0, 0.06, 0.014), (0.036, 0.004, 0.036, 0.012), (0.004, 0.02, 0.08, 0.016)):
        part.lathe([(wide * 1.1, -0.01), (wide, high * 0.3), (wide, high), (wide * 0.7, high), (wide * 0.7, high * 0.8), (0, high * 0.8)], (x, y, 0.072), "stone", 14)
        part.lathe([(0, 0), (0.0045, 0.004), (0, 0.012)], (x, y, 0.072 + high * 0.95), "lamp", 8)
        part.box((0.005, 0.002, 0.01), (x, y - wide * 1.02, 0.072 + high * 0.5), "lamp", 0)
    for index in range(19):
        t = index / 18
        a = math.radians(-90 + 62 * math.cos(math.pi * 3 * t))
        away = 0.96 - 0.5 * t
        part.lathe([(0, 0), (0.0034, 0.0034), (0, 0.007)], (math.cos(a) * 0.12 * away, math.sin(a) * 0.09 * away, ground(away) + 0.002), "lamp", 8)
    part.done()


def build_machines():
    for make in (scale, winder, twin_rack, slow_glass, water_lamp, small_fleet, small_bandstand, small_carousel, small_castle):
        make()
    spare_mortar("SIXTH_MORTAR", (2.42, -0.86, 0.0), 5, 0.9)
    spare_mortar("SEVENTH_MORTAR", (1.58, -1.5, 0.0), 32, 1.08)
