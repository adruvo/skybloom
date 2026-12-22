"""What the people of the second year leave in the workshop. Same rules as the keepsakes of the
first one in workshop.py."""

import math

import kit

TOP = 0.95
SILL_TOP = 1.2175


def dividing_disc():
    """Lene's: a brass disc with a hole for every way to cut a circle."""
    part = kit.Part("Keep_DIVIDING_DISC")
    part.lathe([(0, 0), (0.17, 0), (0.173, 0.004), (0.17, 0.009), (0.035, 0.009), (0.03, 0.016), (0, 0.016)], (0, 0, 0), "brass", 60, (90, 0, 0))
    for count, r in ((12, 0.15), (11, 0.13), (10, 0.111), (9, 0.092), (7, 0.073), (5, 0.054)):
        for index in range(count):
            a = math.tau * index / count
            part.lathe([(0, 0), (0.0042, 0.0), (0.0042, 0.0012), (0, 0.0012)], (math.sin(a) * r, -0.0088, math.cos(a) * r), "ink", 10, (90, 0, 0))
    part.box((0.012, 0.004, 0.16), (0, -0.018, 0.075), "steel", 0.0012)
    part.lathe([(0, 0), (0.012, 0.0), (0.01, 0.012), (0, 0.013)], (0, -0.018, 0), "steel", 16, (90, 0, 0))
    part.done((3.115, 0.42, 1.98), (0, 0, -90))


def gauge():
    """Her second gift: a gauge with a dial that says every number."""
    part = kit.Part("Keep_GAUGE")
    part.box((0.13, 0.08, 0.012), (0, 0, 0.006), "iron", 0.003)
    part.box((0.02, 0.02, 0.17), (-0.042, 0, 0.097), "steel", 0.002)
    part.box((0.1, 0.014, 0.018), (0.0, 0, 0.16), "steel", 0.002)
    part.lathe([(0, 0), (0.04, 0), (0.042, -0.004), (0.044, 0.004), (0.042, 0.016), (0, 0.018)], (0.032, -0.012, 0.125), "brass", 36, (90, 0, 0))
    part.lathe([(0, 0.0), (0.037, 0.0)], (0.032, -0.031, 0.125), "enamel", 32, (90, 0, 0))
    for step in range(20):
        a = math.tau * step / 20
        part.box((0.0014, 0.001, 0.008 if step % 5 else 0.013), (0.032 + math.sin(a) * 0.03, -0.0318, 0.125 + math.cos(a) * 0.03), "ink", 0, (0, math.degrees(a), 0), 1)
    part.box((0.002, 0.001, 0.03), (0.04, -0.0325, 0.134), "paint_red", 0, (0, 40, 0), 1)
    part.tube([(0.032, -0.012, 0.085), (0.032, -0.012, 0.02)], 0.004, "steel", 10)
    part.done((-1.14, -0.24, TOP), (0, 0, 22))


def lamp_horn():
    """The fog horn of the light, which Oda felt long after she stopped hearing it."""
    part = kit.Part("Keep_LAMP_HORN")
    part.box((0.13, 0.11, 0.05), (0, 0, 0.025), "dark_oak", 0.006)
    part.lathe([(0, 0), (0.035, 0), (0.035, 0.05), (0.02, 0.06), (0, 0.06)], (0, 0, 0.05), "brass", 24)
    points = [(0.0, 0.0, 0.1), (0.0, -0.01, 0.15), (0.0, -0.045, 0.19), (0.0, -0.1, 0.2)]
    part.tube(points, 0.016, "brass", 16)
    part.lathe([(0.014, 0.0), (0.02, 0.05), (0.036, 0.09), (0.066, 0.118), (0.07, 0.12), (0.062, 0.118), (0.03, 0.088), (0.012, 0.045)], (0, -0.09, 0.2), "brass", 36, (90, 0, 0))
    part.lathe([(0, 0), (0.024, 0.0), (0.027, 0.01), (0.02, 0.02), (0, 0.022)], (0.045, 0.02, 0.05), "paint_red", 20)
    part.done((-1.0, 0.95, SILL_TOP), (0, 0, 24))


def two_bowls():
    """Two bowls from one hand: for years only one of them was on the table."""
    part = kit.Part("Keep_TWO_BOWLS")
    for x, y, z, paint in ((0, 0, 0, "enamel_blue"), (0.012, -0.004, 0.026, "glaze")):
        part.lathe([(0, 0), (0.032, 0), (0.034, 0.006), (0.058, 0.03), (0.073, 0.062), (0.0705, 0.063), (0.054, 0.032), (0.03, 0.01), (0, 0.009)], (x, y, z), paint, 36)
        part.lathe([(0.0725, 0.06), (0.0745, 0.0625), (0.0715, 0.0645)], (x, y, z), "crockery", 36)
    part.done((0.92, 0.95, SILL_TOP), (0, 0, 0))


def build_late_keepsakes():
    for make in (dividing_disc, gauge, lamp_horn, two_bowls):
        make()
