"""Things for the workshop that can be bought: they stand on the shelf of the store first and
in the workshop later. The names end in the ids of src/data/comforts.gd. Every origin is the
middle of the bottom, so the game can put them on any board."""

import math

import kit

SILL_TOP = 1.2175


def geranium():
    pot = kit.Part("Comfort_GERANIUM")
    pot.lathe([(0, 0), (0.042, 0), (0.058, 0.085), (0.064, 0.087), (0.064, 0.104), (0.055, 0.105), (0.052, 0.092), (0, 0.092)], (0, 0, 0), "glaze", 30)
    pot.lathe([(0, 0), (0.07, 0), (0.076, 0.012), (0.07, 0.012), (0, 0.006)], (0, 0, -0.001), "glaze", 30)
    for index in range(15):
        a = index * 2.4
        reach = 0.03 + 0.055 * ((index * 7) % 5) / 4
        high = 0.15 + 0.1 * ((index * 3) % 7) / 6
        top = (math.cos(a) * reach, math.sin(a) * reach, high)
        pot.tube([(math.cos(a) * 0.012, math.sin(a) * 0.012, 0.09), (top[0] * 0.6, top[1] * 0.6, high * 0.75), top], 0.0028, "leaf", 6)
        size = 0.034 + 0.008 * (index % 3)
        leaf = [(math.cos(t) * size * (1 + 0.13 * math.cos(5 * t)), math.sin(t) * size * (1 + 0.13 * math.cos(5 * t))) for t in (math.tau * s / 20 for s in range(20))]
        pot.prism(leaf, 0.003, top, "leaf", 0, (70 + 20 * math.cos(a), 25 * math.sin(a), math.degrees(a)))
    for index in range(4):
        a = 0.7 + index * 1.7
        head = (math.cos(a) * 0.045, math.sin(a) * 0.045, 0.27 + 0.025 * (index % 3))
        pot.tube([(0, 0, 0.1), (head[0] * 0.5, head[1] * 0.5, 0.2), head], 0.0028, "leaf", 6)
        for bud in range(13):
            t, h = bud * 2.4, 1 - 2 * (bud + 0.5) / 13
            r = math.sqrt(1 - h * h)
            at = (head[0] + math.cos(t) * r * 0.024, head[1] + math.sin(t) * r * 0.024, head[2] + h * 0.02)
            pot.lathe([(0, -0.009), (0.009, -0.004), (0.0105, 0.003), (0.004, 0.008), (0, 0.006)], at, "paint_red", 8)
    pot.done((-0.6, 0.96, SILL_TOP))


def kettle():
    part = kit.Part("Comfort_KETTLE")
    part.lathe([(0, 0), (0.08, 0), (0.092, 0.012), (0.09, 0.055), (0.066, 0.1), (0.042, 0.112), (0.042, 0.117), (0, 0.117)], (0, 0, 0), "enamel_blue", 36)
    part.lathe([(0.044, 0.114), (0.044, 0.121), (0.02, 0.13), (0, 0.131)], (0, 0, 0), "crockery", 30)
    part.lathe([(0, 0), (0.007, 0.002), (0.011, 0.012), (0.006, 0.02), (0, 0.021)], (0, 0, 0.13), "dark_oak", 14)
    part.tube([(-0.08, 0, 0.05), (-0.115, 0, 0.072), (-0.135, 0, 0.112)], 0.016, "enamel_blue", 14, 0.55)
    part.tube([(0.066, 0, 0.09), (0.075, 0, 0.16), (0.0, 0, 0.198), (-0.05, 0, 0.17), (-0.056, 0, 0.1)], 0.0055, "iron", 10)
    part.tube([(0.045, 0, 0.187), (0.0, 0, 0.199), (-0.03, 0, 0.19)], 0.0095, "dark_oak", 10)
    # Two cups, one of them for whoever stands outside.
    for x, y, paint in ((0.13, 0.03, "crockery"), (0.11, -0.075, "crockery")):
        part.lathe([(0, 0.004), (0.022, 0), (0.031, 0.01), (0.036, 0.058), (0.0335, 0.058), (0.028, 0.012), (0, 0.009)], (x, y, 0), paint, 26)
        part.lathe([(0.0345, 0.0565), (0.0362, 0.0595), (0.0335, 0.0595)], (x, y, 0), "enamel_blue", 26)
        part.tube([(x + 0.033, y, 0.046), (x + 0.055, y, 0.043), (x + 0.052, y, 0.018), (x + 0.03, y, 0.014)], 0.0035, paint, 8)
    part.done((0.56, 0.96, SILL_TOP), (0, 0, 18))


def ship_lamp():
    lamp = kit.Part("Comfort_SHIP_LAMP")
    lamp.lathe([(0, 0), (0.075, 0), (0.078, 0.014), (0.062, 0.022), (0.062, 0.034), (0, 0.034)], (0, 0, 0), "brass", 32)
    lamp.lathe([(0.048, 0.034), (0.057, 0.06), (0.057, 0.125), (0.048, 0.15)], (0, 0, 0), "glass", 32)
    lamp.lathe([(0, 0.036), (0.012, 0.038), (0.014, 0.05), (0, 0.054)], (0, 0, 0), "brass", 16)
    lamp.lathe([(0.0, 0.05), (0.02, 0.066), (0.017, 0.09), (0, 0.125)], (0, 0, 0), "flame", 14)
    lamp.lathe([(0, 0.148), (0.062, 0.148), (0.066, 0.158), (0.04, 0.19), (0.034, 0.21), (0.02, 0.222), (0, 0.224)], (0, 0, 0), "brass", 32)
    for index in range(4):
        a = math.radians(45 + index * 90)
        c, s = math.cos(a) * 0.066, math.sin(a) * 0.066
        lamp.tube([(c, s, 0.02), (c, s, 0.155)], 0.0032, "brass", 8)
    for z in (0.07, 0.115):
        lamp.tube([(math.cos(t) * 0.067, math.sin(t) * 0.067, z) for t in (math.tau * n / 28 for n in range(29))], 0.0026, "brass", 6)
    lamp.tube([(-0.05, 0, 0.17), (-0.045, 0, 0.25), (0, 0, 0.278), (0.045, 0, 0.25), (0.05, 0, 0.17)], 0.0038, "iron", 8)
    lamp.done((-1.95, -0.2, 2.2))


def rug():
    """Rolled up in the store, flat on the floor of the workshop."""
    roll = kit.Part("ComfortRolled_RUG")
    for index in range(4):
        r = 0.062 - index * 0.013
        roll.lathe([(r, -0.15), (r + 0.006, -0.15), (r + 0.006, 0.15), (r, 0.15)], (0, 0, 0.069), "cloth_wine" if index % 2 == 0 else "cloth_ochre", 30, (0, 90, 0))
    for x in (-0.09, 0.09):
        roll.lathe([(0.069, -0.004), (0.074, 0.0), (0.069, 0.004)], (x, 0, 0.069), "rope", 30, (0, 90, 0))
    roll.done((0, 0, 0))
    flat = kit.Part("Comfort_RUG")
    flat.box((1.7, 1.1, 0.012), (0, 0, 0.006), "cloth_wine", 0.004)
    for inset, paint in ((0.08, "cloth_ochre"), (0.13, "cloth_navy"), (0.24, "cloth_wine"), (0.27, "cloth_ochre"), (0.29, "cloth_wine")):
        flat.box((1.7 - inset * 2, 1.1 - inset * 2, 0.001), (0, 0, 0.0122 + inset * 0.004), paint, 0, segments=1)
    for index in range(5):
        x = -0.48 + index * 0.24
        flat.prism([(0.085, 0), (0, 0.12), (-0.085, 0), (0, -0.12)], 0.0012, (x, 0, 0.0142), "cloth_ochre" if index % 2 else "cloth_cream", 0, (90, 0, 0))
        flat.prism([(0.045, 0), (0, 0.065), (-0.045, 0), (0, -0.065)], 0.0012, (x, 0, 0.0152), "cloth_navy", 0, (90, 0, 0))
    for side in (-1, 1):
        for index in range(36):
            y = -0.53 + index * 0.0303
            flat.tube([(side * 0.85, y, 0.007), (side * 0.885, y + 0.006 * math.sin(index * 2.1), 0.005), (side * 0.915, y + 0.01 * math.sin(index * 3.7), 0.003)], 0.0028, "cloth_cream", 5)
    flat.done((-0.1, -1.0, 0.0), (0, 0, 3))


def radio():
    part = kit.Part("Comfort_RADIO")
    part.box((0.3, 0.13, 0.2), (0, 0, 0.108), "oak", 0.022, segments=4)
    part.box((0.155, 0.006, 0.14), (-0.055, -0.064, 0.112), "cloth_ochre", 0.002)
    for index in range(6):
        part.box((0.004, 0.006, 0.145), (-0.12 + index * 0.026, -0.068, 0.112), "dark_oak", 0.001, segments=1)
    part.box((0.09, 0.004, 0.055), (0.084, -0.0655, 0.15), "enamel", 0.002)
    for index in range(9):
        part.box((0.0012, 0.002, 0.012 if index % 2 else 0.02), (0.05 + index * 0.0085, -0.0685, 0.156), "ink", 0, segments=1)
    part.box((0.0016, 0.002, 0.046), (0.092, -0.069, 0.15), "paint_red", 0, segments=1)
    for x in (0.058, 0.11):
        part.lathe([(0, 0), (0.017, 0), (0.0155, 0.014), (0, 0.016)], (x, -0.064, 0.075), "brass", 20, (90, 0, 0))
    for x in (-0.12, 0.12):
        part.box((0.03, 0.11, 0.012), (x, 0, 0.006), "dark_oak", 0.003)
    part.tube([(0.13, 0.04, 0.2), (0.15, 0.045, 0.32), (0.19, 0.05, 0.43)], 0.0018, "steel", 6)
    part.done((-2.6, -0.42, 0.315), (0, 0, 58))


def model_boat():
    """The old ferry, as somebody with a good knife remembers her."""
    part = kit.Part("Comfort_MODEL_BOAT")
    part.box((0.26, 0.07, 0.014), (0, 0, 0.007), "dark_oak", 0.004)
    for x in (-0.07, 0.07):
        part.box((0.012, 0.05, 0.03), (x, 0, 0.026), "dark_oak", 0.002)
    rows = []
    for index in range(13):
        t = index / 12 * 2 - 1
        wide = 0.044 * (1 - abs(t) ** 3.2) + 0.0015
        lift = 0.012 * t * t
        rows.append([(t * 0.155, side * wide * bulge, 0.036 + lift * z + z * 0.045) for side, bulge, z in ((-1, 1.0, 1.0), (-1, 0.93, 0.55), (-1, 0.45, 0.12), (1, 0.0, 0.0), (1, 0.45, 0.12), (1, 0.93, 0.55), (1, 1.0, 1.0))])
    part.sheet(rows, "paint_blue")
    part.prism([(math.copysign(1, math.cos(a)) * abs(math.cos(a)) ** 0.8 * 0.15, math.sin(a) * 0.041) for a in (math.tau * n / 32 for n in range(32))], 0.004, (0, 0, 0.079), "deck", 0, (90, 0, 0))
    part.box((0.15, 0.056, 0.032), (-0.005, 0, 0.097), "paper", 0.003)
    for index in range(6):
        for y in (-0.0285, 0.0285):
            part.box((0.013, 0.002, 0.012), (-0.065 + index * 0.024, y, 0.1), "ink", 0.001, segments=1)
    part.box((0.045, 0.044, 0.026), (0.03, 0, 0.126), "paper", 0.003)
    part.box((0.165, 0.062, 0.004), (-0.005, 0, 0.115), "oak", 0.001)
    part.box((0.052, 0.05, 0.004), (0.03, 0, 0.141), "oak", 0.001)
    part.lathe([(0, 0), (0.0125, 0), (0.0125, 0.048), (0.0095, 0.048), (0, 0.04)], (-0.035, 0, 0.115), "paint_red", 20)
    part.lathe([(0.0128, 0.034), (0.0131, 0.036), (0.0131, 0.044), (0.0128, 0.046)], (-0.035, 0, 0.115), "ink", 20)
    part.tube([(0.03, 0, 0.142), (0.03, 0, 0.215)], 0.0018, "dark_oak", 6)
    for end in (0.15, -0.15):
        part.tube([(0.03, 0, 0.212), ((0.03 + end) / 2, 0, 0.148), (end, 0, 0.096)], 0.0006, "rope", 4)
    part.done((-2.98, -0.62, 1.272), (0, 0, 90))
    board = kit.Part("ComfortUnder_MODEL_BOAT")
    board.box((0.2, 0.42, 0.022), (0, 0, 0), "oak", 0.004)
    for y in (-0.14, 0.14):
        board.box((0.16, 0.02, 0.02), (-0.01, y, -0.02), "iron", 0.003)
        board.box((0.016, 0.02, 0.13), (-0.092, y, -0.07), "iron", 0.003)
    board.done((-3.02, -0.62, 1.26))


def build_comforts():
    for make in (geranium, kettle, ship_lamp, rug, radio, model_boat):
        make()
