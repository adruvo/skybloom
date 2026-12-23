"""The machines that come to the store later in the year. Each takes one job off the hands that
they know by heart. Named like the others in machines.py, after the ids of src/data/goods.gd."""

import math

import kit

TOP = 0.95
LEATHER_BELT = 0.0035


def off_the_wall(part, at):
    """Finishes something modelled with the wall at y = 0 and the room beyond, for the right wall.
    It keeps its face to the front, as it lies on the shelf of the store."""
    part.mesh.transform(kit.placed((0, 0, 0), (0, 0, 180)))
    part.done(at, (0, 0, -90))


def wheel(part, at, radius, turn, spokes=6, rim="iron"):
    """A cast wheel with spokes, its axle along z before it is turned."""
    r = radius
    part.lathe([(r - 0.014, -0.009), (r, -0.011), (r + 0.004, 0.0), (r, 0.011), (r - 0.014, 0.009), (r - 0.018, 0.0), (r - 0.014, -0.009)], at, rim, 40, turn)
    part.lathe([(0, -0.018), (0.018, -0.016), (0.02, 0.0), (0.018, 0.016), (0, 0.018)], at, rim, 18, turn)
    spin = kit.placed(at, turn)
    for index in range(spokes):
        a = math.tau * index / spokes
        points = [spin @ kit.Vector((math.cos(a + bend) * out, math.sin(a + bend) * out, 0)) for out, bend in ((0.012, 0.0), (r * 0.5, 0.16), (r - 0.01, 0.0))]
        part.tube(points, 0.0055, rim, 8)


def belt(part, one, other, radius, wide):
    """A flat leather band round two pulleys of the same size that stand along x."""
    (x0, y, z), (x1, _, _) = one, other
    line = [(x1 + math.cos(a) * radius, z + math.sin(a) * radius) for a in (math.radians(-90 + 180 * k / 12) for k in range(13))]
    line += [(x0 - math.cos(a) * radius, z + math.sin(a) * radius) for a in (math.radians(90 - 180 * k / 12) for k in range(13))]
    line.append(line[0])
    for lift, order in ((0.0, 1), (LEATHER_BELT, -1)):
        rows = []
        for px, pz in line:
            cx = x1 if px > x1 else x0 if px < x0 else px
            out = kit.Vector((px - cx, 0, pz - z)).normalized() * lift
            rows.append([(px + out.x, y + way * wide / 2 * order, pz + out.z) for way in (-1, 1)])
        part.sheet(rows, "leather")


def press():
    """A bookbinder's screw press of cast iron. It closes a shell in one turn."""
    part = kit.Part("Comfort_PRESS")
    part.box((0.22, 0.17, 0.022), (0, 0, 0.011), "iron", 0.006)
    part.box((0.17, 0.13, 0.012), (0, 0, 0.028), "steel", 0.003)
    for side in (-1, 1):
        part.tube([(side * 0.098, 0, 0.015), (side * 0.098, 0, 0.15), (side * 0.09, 0, 0.19), (side * 0.062, 0, 0.218), (0, 0, 0.23)], 0.0125, "iron", 12)
        part.lathe([(0, 0), (0.021, 0), (0.021, 0.008), (0.015, 0.016), (0, 0.016)], (side * 0.098, 0, 0.022), "iron", 18)
        part.lathe([(0, 0), (0.007, 0.001), (0.009, 0.006), (0, 0.01)], (side * 0.06, -0.068, 0.022), "brass", 12)
    part.lathe([(0, 0), (0.026, 0), (0.028, 0.006), (0.028, 0.034), (0.022, 0.042), (0, 0.042)], (0, 0, 0.208), "iron", 24)
    # The thread, turn by turn.
    screw = [(0, 0.0)]
    for index in range(19):
        screw += [(0.0105, index * 0.0085), (0.0128, index * 0.0085 + 0.004)]
    part.lathe(screw + [(0.0105, 0.164), (0, 0.164)], (0, 0, 0.125), "steel", 18)
    part.box((0.165, 0.125, 0.02), (0, 0, 0.108), "iron", 0.006)
    part.lathe([(0.034, 0), (0.028, 0.01), (0.016, 0.016), (0, 0.018)], (0, 0, 0.118), "iron", 22)
    wheel(part, (0, 0, 0.292), 0.082, (0, 0, 15), 4)
    for index in range(4):
        a = math.radians(15 + index * 90)
        part.lathe([(0, 0), (0.007, 0.002), (0.011, 0.012), (0.009, 0.026), (0, 0.03)], (math.cos(a) * 0.082, math.sin(a) * 0.082, 0.298), "dark_oak", 14)
    # Half a casing waits between the plates.
    part.lathe([(0.052, 0.0), (0.05, 0.016), (0.04, 0.034), (0.02, 0.046), (0, 0.05)], (0, 0, 0.036), "kraft", 28)
    part.done((-1.04, 0.24, TOP), (0, 0, 14))


def turntable():
    """The motor of a sewing machine, a treadle and a round plate that turns the shell."""
    part = kit.Part("Comfort_TURNTABLE")
    for side in (-1, 1):
        for y in (-0.13, 0.13):
            part.tube([(side * 0.2, y * 1.25, 0.0), (side * 0.17, y, 0.05), (side * 0.15, y * 0.55, 0.3), (side * 0.17, y, 0.6)], 0.0095, "iron", 10)
        part.tube([(side * 0.152, -0.075, 0.3), (side * 0.152, 0.075, 0.3)], 0.007, "iron", 8)
        part.tube([(side * 0.186, -0.15, 0.03), (side * 0.186, 0.15, 0.03)], 0.007, "iron", 8)
    part.tube([(-0.186, 0.1, 0.06), (0.186, 0.1, 0.06)], 0.008, "iron", 8)
    part.box((0.46, 0.34, 0.03), (0, 0, 0.615), "oak", 0.008)
    # The treadle: a grid of iron, tilted under a foot.
    for index in range(7):
        part.box((0.012, 0.2, 0.008), (-0.09 + index * 0.03, -0.01, 0.085), "iron", 0.002, (9, 0, 0), 1)
    for y, z in ((-0.105, 0.07), (-0.01, 0.085), (0.085, 0.1)):
        part.box((0.2, 0.014, 0.012), (0, y, z), "iron", 0.003, (9, 0, 0), 1)
    wheel(part, (0.125, 0.06, 0.32), 0.12, (0, 90, 0), 6)
    part.tube([(0.1, 0.06, 0.32), (0.155, 0.06, 0.32)], 0.008, "steel", 10)
    part.tube([(0.115, 0.075, 0.1), (0.115, 0.055, 0.2), (0.115, 0.03, 0.29)], 0.005, "steel", 8)
    # The cord runs from the wheel through the plate of the table up to the motor.
    for y, top in ((-0.058, 0.088), (0.178, 0.112)):
        part.tube([(0.125, y, 0.33), (0.125, 0.1 + (0.02 if y > 0 else -0.02), 0.69)], 0.004, "leather", 8, 1.0)
    part.lathe([(0, -0.075), (0.036, -0.072), (0.043, -0.06), (0.043, 0.045), (0.036, 0.058), (0, 0.06)], (0.035, 0.1, 0.688), "iron", 28, (0, 90, 0))
    part.box((0.1, 0.075, 0.018), (0.035, 0.1, 0.638), "iron", 0.004)
    part.lathe([(0, 0), (0.026, 0), (0.021, 0.007), (0.026, 0.014), (0, 0.014)], (0.118, 0.1, 0.688), "brass", 22, (0, 90, 0))
    part.box((0.045, 0.002, 0.018), (0.03, 0.0567, 0.69), "brass", 0.0005, segments=1)
    part.lathe([(0, 0), (0.03, 0), (0.034, 0.006), (0.02, 0.014), (0.014, 0.05), (0, 0.05)], (-0.075, -0.035, 0.63), "iron", 22)
    part.lathe([(0, 0), (0.125, 0), (0.13, 0.004), (0.13, 0.018), (0.125, 0.022), (0, 0.022)], (-0.075, -0.035, 0.68), "oak", 44)
    for r in (0.045, 0.085, 0.115):
        part.lathe([(r - 0.0012, 0.0), (r, 0.0007), (r + 0.0012, 0.0)], (-0.075, -0.035, 0.702), "ink", 44)
    part.done((-1.8, -0.55, 0.0), (0, 0, 28))


def transmission():
    """One belt behind everything on the bench: a hand wheel at the right end drives the winder
    and, at the other end, the press. Under the wheel hangs the next roll of paper."""
    part = kit.Part("Comfort_BELT")
    left, right, back, high = -1.27, 1.33, 0.505, 1.052
    for x in (left, right):
        part.box((0.012, 0.03, 0.1), (x, back + 0.032, high - 0.03), "iron", 0.003)
        part.lathe([(0, -0.016), (0.034, -0.016), (0.0345, -0.012), (0.031, -0.01), (0.032, 0.0), (0.031, 0.01), (0.0345, 0.012), (0.034, 0.016), (0, 0.016)], (x, back, high), "brass", 28, (90, 0, 0))
    belt(part, (left, back, high), (right, back, high), 0.033, 0.018)
    # The buckle where the ends of the belt meet.
    part.box((0.03, 0.021, 0.003), (0.74, back, high + 0.0385), "brass", 0.001)
    part.tube([(right, back + 0.03, high), (right, back - 0.05, high)], 0.007, "steel", 10)
    wheel(part, (right + 0.075, back - 0.045, high), 0.105, (90, 0, 0), 5)
    part.tube([(right, back - 0.045, high), (right + 0.075, back - 0.045, high)], 0.007, "steel", 10)
    part.lathe([(0, 0), (0.009, 0.002), (0.012, 0.018), (0.009, 0.04), (0, 0.043)], (right + 0.075 + 0.07, back - 0.055, high + 0.075), "oak", 14, (90, 0, 0))
    # A roll of paper on two hooks at the end of the bench.
    for y in (0.0, 0.26):
        part.tube([(1.45, y, 0.9), (1.5, y, 0.875), (1.525, y, 0.84), (1.535, y, 0.8)], 0.006, "iron", 8)
    part.lathe([(0, -0.15), (0.012, -0.148), (0.012, 0.148), (0, 0.15)], (1.535, 0.13, 0.8), "dark_oak", 14, (90, 0, 0))
    part.lathe([(0.013, -0.115), (0.052, -0.115), (0.054, -0.11), (0.054, 0.11), (0.052, 0.115), (0.013, 0.115)], (1.535, 0.13, 0.8), "kraft", 34, (90, 0, 0))
    part.sheet([[(x, y, z) for y in (0.03, 0.23)] for x, z in ((1.482, 0.81), (1.478, 0.86), (1.468, 0.92), (1.452, 0.956), (1.41, 0.959))], "kraft")
    part.done()


def coiled_belt():
    """The same on the shelf of the store: the belt rolled up, the wheel and the paper beside it."""
    part = kit.Part("ComfortRolled_BELT")
    for lift, order in ((0.0, 1), (LEATHER_BELT, -1)):
        rows = []
        for index in range(24 * 5 + 1):
            a = math.tau * index / 24
            r = 0.022 + 0.0062 * a / math.tau * 1.6 + lift
            rows.append([(math.cos(a) * r - 0.09, math.sin(a) * r - 0.03, 0.019 + way * 0.019 * order) for way in (1, -1)])
        part.sheet(rows, "leather")
    wheel(part, (0.0, 0.055, 0.112), 0.105, (80, 0, 0), 5)
    part.lathe([(0, 0), (0.009, 0.002), (0.012, 0.018), (0.009, 0.04), (0, 0.043)], (0.055, 0.035, 0.18), "oak", 14, (80, 0, 0))
    part.lathe([(0.013, 0.0), (0.036, 0.0), (0.038, 0.004), (0.038, 0.15), (0.036, 0.154), (0.013, 0.154)], (0.1, -0.015, 0.0), "kraft", 30)
    part.done()


def pair_cup():
    """Two brass scoops on one handle: both halves of a shell get their charge at once."""
    part = kit.Part("Comfort_PAIR_CUP")
    part.tube([(0, 0.0, 0.03), (0, 0.022, 0.034), (0, 0.03, 0.02), (0, 0.026, 0.004)], 0.0035, "iron", 8)
    part.lathe([(0.012, -0.003), (0.015, 0.0), (0.012, 0.003), (0.009, 0.0), (0.012, -0.003)], (0, 0.024, -0.008), "brass", 20, (90, 0, 0))
    part.lathe([(0, 0), (0.008, 0.003), (0.0105, 0.03), (0.0085, 0.07), (0.0105, 0.108), (0, 0.112)], (0, 0.024, -0.13), "oak", 18)
    part.lathe([(0.0105, 0.0), (0.0125, 0.002), (0.0125, 0.014), (0.0105, 0.016)], (0, 0.024, -0.137), "brass", 18)
    for side in (-1, 1):
        part.tube([(0, 0.024, -0.132), (side * 0.018, 0.024, -0.152), (side * 0.046, 0.026, -0.16), (side * 0.058, 0.03, -0.175)], 0.0048, "brass", 10)
        part.lathe([(0, -0.036), (0.016, -0.033), (0.029, -0.022), (0.036, -0.004), (0.0375, 0.004), (0.0345, 0.004), (0.033, -0.003), (0.026, -0.019), (0.014, -0.029), (0, -0.032)], (side * 0.06, 0.034, -0.21), "brass", 30, (-62, 0, 0))
    off_the_wall(part, (3.13, 0.03, 1.545))


def clock_knife():
    """A clockwork on an iron bracket. Wound up, it lets a brass blade fall when the fuse is long
    enough, and the scale on the rail says how long that is."""
    part = kit.Part("Comfort_CLOCK_KNIFE")
    part.box((0.05, 0.008, 0.16), (0, 0.004, -0.06), "iron", 0.003)
    part.tube([(0, 0.008, -0.125), (0, 0.07, -0.1), (0, 0.1, -0.03), (0, 0.104, -0.006)], 0.007, "iron", 10)
    part.box((0.25, 0.125, 0.014), (0, 0.066, 0.0), "dark_oak", 0.004)
    for x in (-0.075, 0.035):
        for y in (0.035, 0.092):
            part.tube([(x, y, 0.006), (x, y, 0.128)], 0.0042, "brass", 10)
            part.lathe([(0, 0), (0.0065, 0.002), (0.005, 0.009), (0, 0.011)], (x, y, 0.128), "brass", 12)
    for y in (0.035, 0.092):
        part.box((0.132, 0.004, 0.112), (-0.02, y, 0.066), "brass", 0.0015, segments=1)
    for x, z, r in ((-0.045, 0.075, 0.03), (0.002, 0.052, 0.021), (0.012, 0.092, 0.014)):
        part.lathe([(0, -0.002), (r, -0.002), (r, 0.002), (0, 0.002)], (x, 0.099, z), "steel", 30, (90, 0, 0))
        for index in range(int(r * 700)):
            a = math.tau * index / int(r * 700)
            part.box((0.0026, 0.0038, 0.0036), (x + math.cos(a) * r, 0.099, z + math.sin(a) * r), "steel", 0, (0, -math.degrees(a), 0), 1)
        part.lathe([(0, 0), (0.005, 0.001), (0.004, 0.005), (0, 0.006)][::-1], (x, 0.101, z), "brass", 12, (-90, 0, 0))
    # The key that winds it.
    part.tube([(-0.045, 0.1, 0.075), (-0.045, 0.122, 0.075)], 0.0032, "steel", 8)
    for side in (-1, 1):
        part.lathe([(0.008, -0.0025), (0.0125, 0.0), (0.008, 0.0025), (0.006, 0.0), (0.008, -0.0025)], (-0.045 + side * 0.0115, 0.125, 0.075), "brass", 18, (90, 0, 0))
    # The blade in its guide, over a piece of fuse on the rail with the marks.
    for x in (0.078, 0.108):
        part.box((0.007, 0.012, 0.13), (x, 0.064, 0.07), "iron", 0.002)
    part.box((0.038, 0.014, 0.01), (0.093, 0.064, 0.135), "iron", 0.003)
    part.prism([(0.082, 0.045), (0.104, 0.058), (0.104, 0.12), (0.082, 0.12)], 0.003, (0, 0.064, 0), "brass")
    part.tube([(0.082, 0.072, 0.112), (0.06, 0.078, 0.116), (0.035, 0.08, 0.1)], 0.003, "steel", 8)
    part.box((0.016, 0.12, 0.006), (0.093, 0.066, 0.01), "steel", 0.0015, segments=1)
    for index in range(9):
        part.box((0.007 if index % 4 else 0.012, 0.0012, 0.001), (0.093, 0.014 + index * 0.013, 0.0134), "ink", 0, segments=1)
    part.tube([(0.093, 0.012, 0.017), (0.093, 0.07, 0.0165), (0.094, 0.13, 0.017), (0.09, 0.15, 0.004), (0.084, 0.154, -0.03)], 0.0036, "rope", 8)
    off_the_wall(part, (3.13, 0.42, 1.36))


def build_late_machines():
    for make in (press, turntable, transmission, coiled_belt, pair_cup, clock_knife):
        make()
