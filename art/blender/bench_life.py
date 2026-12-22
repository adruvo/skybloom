"""What lies about on Ilse's bench, clear of the slate: papers, tea, glue, string, bread."""

import math

import kit
from bench import TOP


def _loaf(part, at, turn):
    """A round loaf on a checked cloth, one end cut."""
    x, y, z = at
    part.box((0.2, 0.17, 0.0016), (x, y, z + 0.0008), "cloth_cream", 0.0005, (0, 0, turn), 1)
    for step in range(-2, 3):
        a = math.radians(turn)
        off = step * 0.036
        part.box((0.006, 0.17, 0.0006), (x + math.cos(a) * off, y + math.sin(a) * off, z + 0.0018), "cloth_red", 0, (0, 0, turn), 1)
        part.box((0.2, 0.006, 0.0006), (x - math.sin(a) * off * 0.8, y + math.cos(a) * off * 0.8, z + 0.0019), "cloth_red", 0, (0, 0, turn), 1)
    part.lathe([(0, 0.0), (0.056, 0.0), (0.07, 0.016), (0.066, 0.042), (0.044, 0.062), (0, 0.07)], (x, y, z + 0.002), "crust", 36, squash=(1.16, 0.9))
    for index in range(3):
        t = (index - 1) * 0.034
        part.tube([(x + t - 0.012, y - 0.034, z + 0.06), (x + t, y, z + 0.0725), (x + t + 0.012, y + 0.034, z + 0.06)], 0.0034, "flour", 6)


def _mug(part, at):
    x, y, z = at
    part.lathe([(0, 0), (0.036, 0), (0.04, 0.006), (0.041, 0.084), (0.0425, 0.088), (0.038, 0.088), (0.037, 0.02), (0, 0.016)], (x, y, z), "enamel_blue", 32)
    part.lathe([(0.0408, 0.0855), (0.0432, 0.088), (0.0405, 0.0905), (0.0378, 0.088)], (x, y, z), "crockery", 32)
    part.lathe([(0, 0.071), (0.0372, 0.071)][::-1], (x, y, z), "tea", 28)
    part.tube([(x - 0.038, y, z + 0.07), (x - 0.064, y + 0.003, z + 0.064), (x - 0.063, y + 0.003, z + 0.03), (x - 0.038, y, z + 0.022)], 0.0046, "enamel_blue", 8)


def _glue(part, at):
    x, y, z = at
    part.lathe([(0, 0), (0.031, 0), (0.034, 0.006), (0.034, 0.05), (0.026, 0.06), (0.027, 0.07), (0.022, 0.07), (0.022, 0.03), (0, 0.03)], (x, y, z), "glass_brown", 28)
    part.lathe([(0.0345, 0.012), (0.0348, 0.013), (0.0348, 0.04), (0.0345, 0.041)], (x, y, z), "paper", 28)
    for a, r, drop in ((0.4, 0.0275, 0.03), (2.2, 0.028, 0.018), (4.4, 0.0275, 0.04)):
        part.tube([(x + math.cos(a) * r * 0.9, y + math.sin(a) * r * 0.9, z + 0.069), (x + math.cos(a) * r * 1.25, y + math.sin(a) * r * 1.25, z + 0.06 - drop)], 0.0032, "crockery", 6, 0.6)
    part.lathe([(0, 0), (0.006, 0.002), (0.0075, 0.12), (0.005, 0.15), (0, 0.152)], (x + 0.004, y, z + 0.03), "oak", 10, (0, 17, 0))


def _twine(part, at):
    x, y, z = at
    r = 0.036
    part.lathe([(0.0 if s in (0, 10) else math.sin(math.pi * s / 10) * r, -math.cos(math.pi * s / 10) * r) for s in range(11)], (x, y, z + r), "rope", 24)
    for k in range(9):
        a, tilt = k * 0.7, 0.5 + 0.33 * math.sin(k * 2.1)
        ring = []
        for s in range(33):
            t = math.tau * s / 32
            px, py, pz = math.cos(t), math.sin(t) * math.cos(tilt), math.sin(t) * math.sin(tilt)
            ring.append((x + (px * math.cos(a) - py * math.sin(a)) * r * 1.02, y + (px * math.sin(a) + py * math.cos(a)) * r * 1.02, z + r + pz * r * 1.02))
        part.tube(ring, 0.0017, "rope", 5)
    part.tube([(x + r, y, z + 0.004), (x + 0.06, y - 0.02, z + 0.002), (x + 0.1, y + 0.012, z + 0.002), (x + 0.15, y - 0.01, z + 0.002), (x + 0.16, y - 0.05, z + 0.002)], 0.0016, "rope", 6)


def _brushes(part, at):
    """A jam jar of brushes, a pencil and a folding rule."""
    x, y, z = at
    part.lathe([(0, 0.0), (0.036, 0), (0.039, 0.008), (0.039, 0.075), (0.034, 0.088), (0.035, 0.098), (0.031, 0.098), (0.031, 0.012), (0, 0.01)], (x, y, z), "glass", 28)
    for a, lean, long, paint in ((0.3, 0.026, 0.2, "oak"), (1.7, 0.024, 0.17, "paint_red"), (3.1, 0.027, 0.19, "oak"), (4.5, 0.022, 0.21, "paint_teal"), (5.4, 0.026, 0.16, "dark_oak")):
        top = (x + math.cos(a) * lean * 2.0, y + math.sin(a) * lean * 2.0, z + long)
        part.tube([(x - math.cos(a) * lean * 0.5, y - math.sin(a) * lean * 0.5, z + 0.012), top], 0.0035, paint, 8)
        if paint != "paint_red":
            part.lathe([(0.003, 0), (0.0062, 0.01), (0.006, 0.022), (0, 0.036)], (top[0], top[1], top[2] - 0.003), "bristle", 10, (0, 0, 0))


def _scissors(part, at, turn):
    x, y, z = at
    a = math.radians(turn)

    def spot(along, side, high=0.003):
        return (x + math.cos(a) * along - math.sin(a) * side, y + math.sin(a) * along + math.cos(a) * side, z + high)

    for side in (-1, 1):
        part.tube([spot(0.0, 0.0), spot(0.045, side * 0.004), spot(0.095, side * 0.009)], 0.0042, "steel", 6, 0.3)
        part.tube([spot(0.0, 0), spot(-0.025, -side * 0.008)], 0.0042, "iron", 8)
        part.tube([spot(-0.045 + math.cos(t) * 0.02, -side * 0.017 + math.sin(t) * 0.0125) for t in (math.tau * s / 20 for s in range(21))], 0.0034, "iron", 8)
    part.lathe([(0, 0), (0.0045, 0), (0.004, 0.0025), (0, 0.003)], spot(0.004, 0, 0.0055), "brass", 12)


def _weights(part, at):
    """The small brass weights of the scales in their block, one missing."""
    x, y, z = at
    part.box((0.15, 0.036, 0.018), (x, y, z + 0.009), "case", 0.003, (0, 0, -12))
    a = math.radians(-12)
    for index, r in enumerate((0.0125, 0.0105, 0.009, 0.0, 0.0065)):
        off = -0.055 + index * 0.028
        spot = (x + math.cos(a) * off, y + math.sin(a) * off, z + 0.013)
        if r == 0.0:
            part.lathe([(0, 0), (0.008, 0)][::-1], (spot[0], spot[1], z + 0.0184), "ink", 14)
            continue
        part.lathe([(0, 0), (r, 0), (r, r * 1.7), (r * 0.5, r * 2.0), (r * 0.42, r * 2.4), (r * 0.62, r * 2.8), (0, r * 3.1)], spot, "brass", 18)


def _paper_strips(part, at, turn):
    """Cut strips for wrapping, tied in a bundle."""
    x, y, z = at
    a = math.radians(turn)
    for index in range(7):
        off = (index - 3) * 0.0085
        part.box((0.19 - 0.01 * (index % 3), 0.024, 0.0012), (x - math.sin(a) * off, y + math.cos(a) * off, z + 0.002 + 0.0016 * (index % 4)), "kraft", 0.0002, (0, 1.5 * (index % 2), turn + (index - 3) * 1.6), 1)
    part.tube([(x + 0.02 * math.cos(a) - math.sin(a) * s, y + 0.02 * math.sin(a) + math.cos(a) * s, z + h) for s, h in ((-0.045, 0.001), (-0.04, 0.0095), (0.0, 0.0115), (0.04, 0.0095), (0.045, 0.001))], 0.0013, "rope", 6)


def _scales(part, at):
    x, y, z = at
    part.lathe([(0, 0), (0.075, 0), (0.075, 0.01), (0.018, 0.025), (0.01, 0.04), (0.01, 0.27), (0.017, 0.28), (0, 0.295)], (x, y, z), "brass", 24)
    part.tube([(x - 0.16, y, z + 0.24), (x, y, z + 0.27), (x + 0.16, y, z + 0.256)], 0.006, "brass", 8)
    for dx, h in ((-0.16, 0.24), (0.16, 0.256)):
        part.lathe([(0, 0.0), (0.045, 0.008), (0.062, 0.022), (0.059, 0.022), (0.043, 0.011), (0, 0.004)], (x + dx, y, z + h - 0.16), "brass", 20)
        for k in range(3):
            c, s = math.cos(k * 2.094) * 0.058, math.sin(k * 2.094) * 0.058
            part.tube([(x + dx + c, y + s, z + h - 0.139), (x + dx, y, z + h)], 0.0014, "brass", 4)


def build_life(rng):
    part = kit.Part("Clutter")
    part.paper("shell", 0.27, (-0.23, -0.385, TOP + 0.0012), (0, 0, 9), 0.003)
    part.paper("letter", 0.24, (0.36, 0.2, TOP + 0.0012), (0, 0, -14), 0.004)
    part.paper("table", 0.25, (0.28, 0.27, TOP + 0.0022), (0, 0, 11), 0.005)
    part.paper("map", 0.36, (-0.66, 0.29, TOP + 0.0014), (0, 0, -8), 0.002)
    part.paper("blooms", 0.3, (0.88, -0.12, TOP + 0.0012), (0, 0, -21), 0.005)
    part.paper("letter", 0.22, (-0.93, -0.16, TOP + 0.0012), (0, 0, 24), 0.004)
    _mug(part, (0.24, 0.42, TOP))
    _glue(part, (0.66, 0.3, TOP))
    _brushes(part, (0.72, 0.43, TOP))
    _twine(part, (-0.86, 0.12, TOP))
    _scissors(part, (-0.1, -0.37, TOP + 0.002), 14)
    _weights(part, (0.84, 0.24, TOP))
    _paper_strips(part, (0.8, -0.3, TOP), 32)
    _scales(part, (1.12, 0.36, TOP))
    _loaf(part, (-0.62, 0.42, TOP + 0.001), 14)
    # Rolled paper along the back board, a stack of paper plates, a coil of fuse.
    for index, (y, r) in enumerate(((0.5, 0.02), (0.462, 0.017), (0.483, 0.016))):
        part.lathe([(r * 0.55, -0.3), (r, -0.3), (r, 0.3), (r * 0.55, 0.3), (r * 0.5, 0.29)], (-1.02 + index * 0.03, y, TOP + (r if index < 2 else 0.05)), ("kraft", "paper", "kraft")[index], 20, (0, 90, 3 * index))
    for index in range(9):
        part.lathe([(0, 0), (0.1, 0), (0.12, 0.011), (0.118, 0.013), (0.098, 0.003), (0, 0.003)], (1.18 + rng.uniform(-0.004, 0.004), 0.02, TOP + index * 0.0042), "paper", 32)
    for turn in range(5):
        r = 0.058 - 0.006 * turn
        part.tube([(-1.14 + math.cos(t) * r, 0.13 + math.sin(t) * r, TOP + 0.005 + 0.004 * (turn % 2)) for t in (math.tau * s / 32 for s in range(33))], 0.0042, "fuse_cord", 7)
    part.done()
    lamp = kit.Part("Lamp")
    lamp.tube([(0, 0, 0.9), (0, 0, 0.2)], 0.006, "iron", 6)
    lamp.lathe([(0.02, 0.21), (0.05, 0.2), (0.17, 0.07), (0.18, 0.055), (0.165, 0.06), (0.045, 0.185), (0, 0.19)], (0, 0, 0), "paint_green", 32)
    lamp.lathe([(0, 0.0), (0.028, 0.012), (0.04, 0.05), (0.03, 0.1), (0.018, 0.13), (0, 0.13)], (0, 0, 0.03), "lamp", 16)
    lamp.done((0, 0.12, 2.0))
