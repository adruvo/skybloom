"""Pieces that stand in more than one room: crates, barrels, shelves and the glass a kind of
star is kept in."""

import math

import kit


def crate(part, at, size):
    x, y, z = at
    part.box((size, size, size), (x, y, z + size / 2), "deck", 0.01)
    for dz in (0.06, size - 0.06):
        part.box((size + 0.04, size + 0.04, 0.07), (x, y, z + dz), "deck", 0.01)
    for sx in (-1, 1):
        part.box((0.06, size + 0.05, size), (x + sx * size / 2, y, z + size / 2), "deck", 0.01)


def barrel(part, at, high):
    r = high * 0.32
    part.lathe([(0, 0), (r * 0.8, 0), (r, high * 0.5), (r * 0.8, high), (r * 0.72, high), (r * 0.72, high - 0.04), (0, high - 0.04)], at, "oak", 20)
    for h, k in ((0.16, 0.89), (0.84, 0.89)):
        part.lathe([(r * k + 0.004, high * h - 0.025), (r * k + 0.012, high * h), (r * k + 0.004, high * h + 0.025)], at, "iron", 20)


def rack(part, at, wide, levels, deep=0.22, wood="oak"):
    """Boards on iron brackets. at: middle of the wall behind them, on the floor."""
    x, y, z = at
    for level in levels:
        part.box((wide, deep, 0.035), (x, y - deep / 2 - 0.01, z + level), wood, 0.006)
        for dx in (-wide * 0.4, wide * 0.4):
            part.prism([(0, 0), (0.0, -0.16), (0.02, -0.16), (deep - 0.06, 0)], 0.03, (x + dx, y - 0.01, z + level - 0.018), "iron", 0, (0, 0, 90))


def coil(part, at, radius, turns, thick=0.014):
    """Rope that hangs on a nail, facing -y."""
    x, y, z = at
    for turn in range(turns):
        r = radius * (1 - 0.05 * (turn % 3))
        part.tube([(x + math.cos(a) * r, y - 0.012 * turn, z + math.sin(a) * r * 1.15) for a in (2 * math.pi * s / 28 for s in range(29))], thick, "rope", 6)


def build_jar():
    """One jar in three layers, so the game can fill it with the colours of any star."""
    high, wide = 0.2, 0.062
    glass = kit.Part("JarGlass")
    glass.lathe([(0, 0.0), (wide * 0.9, 0), (wide, 0.012), (wide, high * 0.76), (wide * 0.78, high * 0.88), (wide * 0.8, high * 0.97)], (0, 0, 0), "glass", 28)
    glass.lathe([(wide * 0.86, high * 0.94), (wide * 0.9, high * 1.08), (wide * 0.4, high * 1.12), (0, high * 1.12)], (0, 0, 0), "cork", 18)
    glass.lathe([(wide * 0.8, high * 0.86), (wide * 0.86, high * 0.88), (wide * 0.8, high * 0.9)], (0, 0, 0), "rope", 18)
    glass.box((wide * 1.2, 0.003, high * 0.3), (0, -wide * 1.02, high * 0.33), "paper", 0.001, segments=1)
    glass.done()
    for layer in range(3):
        fill = kit.Part("JarFill%d" % (layer + 1))
        for ring in range(2):
            z = 0.018 + (layer * 2 + ring) * 0.0215
            for count, away in ((11, 0.045), (6, 0.024), (1, 0.0)):
                for index in range(count):
                    a = 2 * math.pi * (index + 0.37 * ring + 0.21 * layer) / count
                    r = 0.0125
                    fill.lathe([(0, -r), (r * 0.72, -r * 0.7), (r, 0), (r * 0.72, r * 0.7), (0, r)], (math.cos(a) * away, math.sin(a) * away, z + 0.002 * math.sin(index * 2.3)), "star_white", 9)
        fill.done()
