"""What the hands use at the bench: tools, moulds, and the things that lie there to choose
from. Origins at the working end of a tool, or in the middle, on the bench."""

import math

import kit

TOP = 0.95


def heart(along):
    t = along * 2 * math.pi
    up = 13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t)
    return 16 * math.sin(t) ** 3 / 17, (up + 2.5) / 17


def star_shape(along):
    corner = along * 10
    index = int(corner)

    def point(i):
        r = 1.0 if i % 2 == 0 else 0.42
        a = math.pi / 2 + i * math.pi / 5
        return math.cos(a) * r, math.sin(a) * r

    a, b = point(index), point(index + 1)
    k = corner - index
    return a[0] + (b[0] - a[0]) * k, a[1] + (b[1] - a[1]) * k


def spiral(along):
    way = math.sqrt(along)
    return math.cos(way * 4 * math.pi) * way, -math.sin(way * 4 * math.pi) * way


def pen(corners):
    """A stroke with steps small enough for a bent tube. y up, as on the paper."""
    points = [corners[0]]
    for (ax, ay), (bx, by) in zip(corners, corners[1:]):
        steps = max(int(math.hypot(bx - ax, by - ay) / 0.08), 1)
        points += [(ax + (bx - ax) * k / steps, ay + (by - ay) * k / steps) for k in range(1, steps + 1)]
    return points


# The outlines of BloomShape in src/sim: what the mould shows is what the sky will read.
FIGURES = {
    "Heart": [[heart(s / 72) for s in range(73)]],
    "Star": [[star_shape(s / 72) for s in range(73)]],
    "Spiral": [[spiral((s / 90) ** 2) for s in range(91)]],
    "LetterG": [pen([(0.62, 0.58), (0.3, 0.82), (-0.12, 0.84), (-0.5, 0.6), (-0.68, 0.2), (-0.68, -0.24), (-0.48, -0.62), (-0.1, -0.84), (0.32, -0.8), (0.64, -0.52), (0.66, -0.08), (0.18, -0.08)])],
    "LetterR": [pen([(-0.54, -0.84), (-0.54, 0.84), (0.16, 0.84), (0.5, 0.64), (0.54, 0.36), (0.36, 0.08), (0.0, 0.0), (-0.4, 0.0)]), pen([(0.12, -0.12), (0.56, -0.84)])],
    "Fish": [pen([(0.94, 0.42), (0.5, 0.0), (0.14, -0.3), (-0.3, -0.42), (-0.68, -0.28), (-0.94, 0.0), (-0.68, 0.28), (-0.3, 0.42), (0.14, 0.3), (0.5, 0.0), (0.94, -0.42), (0.94, 0.42)])],
    "Crown": [pen([(-0.78, -0.6), (-0.94, 0.46), (-0.44, -0.06), (0.0, 0.66), (0.44, -0.06), (0.94, 0.46), (0.78, -0.6), (-0.78, -0.6)])],
}


def build_tools():
    """Origins at the working end: the tip, the lip, the blade."""
    tweezers = kit.Part("Tweezers")
    for side in (-1, 1):
        tweezers.tube([(side * 0.002, 0, 0), (side * 0.011, 0, 0.045), (side * 0.01, 0, 0.1), (side * 0.002, 0, 0.145)], 0.0032, "brass", 8, 1.35)
    tweezers.lathe([(0, 0), (0.007, 0.002), (0.0075, 0.03), (0.005, 0.036), (0, 0.037)], (0, 0, 0.14), "brass", 12)
    tweezers.done()
    scoop = kit.Part("Scoop")
    rows = []
    for s in range(9):
        t = s / 8
        rows.append([(math.cos(a) * 0.036 * (0.75 + 0.25 * t), -t * 0.11, -math.sin(a) * 0.036 * (0.75 + 0.25 * t)) for a in (math.pi * k / 10 for k in range(11))])
    scoop.sheet(rows, "brass")
    scoop.sheet([row[::-1] for row in [[(x * 0.93, y, z * 0.93) for x, y, z in row] for row in rows]], "brass")
    scoop.tube([(0, 0.0, -0.012), (0, 0.05, -0.004), (0, 0.13, 0.01)], 0.009, "oak", 10)
    half = [(math.cos(a) * 0.0272, -math.sin(a) * 0.0272) for a in (math.pi * k / 14 for k in range(15))]
    scoop.prism(half, 0.0022, (0, 0.0, 0), "brass", 0.0005)
    scoop.done()
    knife = kit.Part("Knife")
    knife.prism([(0, 0), (0.09, 0.006), (0.1, 0.022), (0.02, 0.022)], 0.0022, (0, 0, 0), "steel", 0.0004)
    knife.box((0.095, 0.014, 0.022), (0.145, 0, 0.014), "dark_oak", 0.005)
    knife.done()
    rule = kit.Part("Rule")
    rule.box((0.37, 0.034, 0.007), (0.18, 0, 0), "oak", 0.0012)
    for step in range(15):
        rule.box((0.0016, 0.018 if step % 5 == 0 else 0.01, 0.0006), (0.05 + step * 0.0207, 0.008, 0.0037), "ink", 0, segments=1)
    rule.done()
    mark = kit.Part("RuleMark")
    mark.prism([(-0.008, 0.012), (0.008, 0.012), (0.0, 0.0)], 0.0024, (0, -0.002, 0.0045), "brass", 0.0004, (-90, 0, 0))
    mark.box((0.0028, 0.034, 0.0022), (0, 0, 0.0042), "brass", 0.0004)
    mark.done()
    brush = kit.Part("Brush")
    brush.lathe([(0, 0), (0.008, 0.004), (0.012, 0.022), (0.009, 0.034)], (0, 0, 0), "rope", 10)
    brush.lathe([(0.0098, 0.032), (0.0098, 0.05), (0.006, 0.054), (0.0075, 0.1), (0.004, 0.19), (0, 0.192)], (0, 0, 0), "oak", 10)
    brush.done()
    for name, strokes in FIGURES.items():
        mould = kit.Part("Mould" + name)
        for points in strokes:
            mould.tube([(x, y, 0.02) for x, y in points], 0.022, "brass", 8)
        mould.done()
    book = kit.Part("Notebook")
    book.box((0.17, 0.23, 0.006), (0, 0, 0.003), "leather", 0.002)
    book.box((0.158, 0.22, 0.022), (0.003, 0, 0.017), "paper", 0.003)
    book.box((0.17, 0.23, 0.006), (0, 0, 0.031), "leather", 0.002)
    book.box((0.012, 0.23, 0.034), (-0.083, 0, 0.017), "leather", 0.004)
    book.box((0.008, 0.234, 0.038), (0.05, 0, 0.017), "rope", 0.001)
    book.done((-0.335, 0.42, TOP), (0, 0, 14))


def build_choices():
    """What the hand chooses from while it lays stars. Origins in the middle, on the bench."""
    template = kit.Part("Template")
    template.lathe([(0.03, 0), (0.034, 0), (0.034, 0.003), (0.03, 0.003), (0.03, 0)], (0, 0.03, 0), "brass", 40)
    for turn in range(8):
        a = turn * math.pi / 4
        template.lathe([(0.0, 0.0), (0.0042, 0.0), (0.0042, 0.0042), (0, 0.0042)], (math.cos(a) * 0.032, 0.03 + math.sin(a) * 0.032, 0), "brass", 10)
    template.tube([(0, -0.004, 0.0015), (0, -0.03, 0.003)], 0.003, "brass", 8)
    template.lathe([(0, 0), (0.0055, 0.002), (0.008, 0.02), (0.0065, 0.06), (0.0075, 0.072), (0, 0.076)], (0, -0.026, 0.005), "oak", 14, (90, 0, 0))
    template.done()
    for name, strokes in FIGURES.items():
        cutter = kit.Part("Cutter" + name)
        for stroke in strokes:
            points = [(x * 0.036, y * 0.036) for x, y in stroke]
            cutter.sheet([[(x, y, z) for x, y in points] for z in (0.0, 0.016)], "brass")
            cutter.sheet([[(x, y, z) for x, y in points[::-1]] for z in (0.0, 0.016)], "brass")
            cutter.tube([(x, y, 0.016) for x, y in points], 0.0026, "brass", 8)
        cutter.done()
    leather = kit.Part("ToolRoll")
    leather.box((0.27, 0.215, 0.004), (0, 0, 0.002), "leather", 0.0015, segments=1)
    leather.box((0.27, 0.02, 0.005), (0, -0.04, 0.0065), "leather", 0.002, segments=1)
    leather.lathe([(0, 0), (0.014, 0), (0.015, 0.01), (0.015, 0.205), (0.014, 0.215), (0, 0.215)], (0.143, 0.1075, 0.014), "leather", 18, (90, 0, 0))
    leather.tube([(0.128, 0.05, 0.004), (0.138, 0.05, 0.03), (0.158, 0.05, 0.016), (0.146, 0.05, 0.001)], 0.0022, "rope", 6)
    leather.done()
    gauge = kit.Part("Gauge")
    gauge.box((0.176, 0.126, 0.007), (0, -0.022, 0.0035), "case", 0.002)
    gauge.box((0.166, 0.116, 0.0008), (0, -0.022, 0.0074), "paper", 0.0003, segments=1)
    gauge.tube([(math.cos(a) * 0.078, 0.018 - math.sin(a) * 0.078, 0.008) for a in (math.pi * s / 30 for s in range(31))], 0.0011, "ink", 6)
    gauge.done()
    for name, r in (("GaugeOuter", 0.066), ("GaugeMiddle", 0.041)):
        arc = kit.Part(name)
        arc.tube([(math.cos(a) * r, -math.sin(a) * r, 0.0085) for a in (math.pi * s / 28 for s in range(29))], 0.0042, "brass", 8)
        arc.done()
    core = kit.Part("GaugeCore")
    core.lathe([(0, 0.0), (0.0135, 0.0), (0.012, 0.005), (0, 0.007)], (0, -0.012, 0.008), "brass", 20)
    core.done()
    plate = kit.Part("GaugePlate")
    plate.box((0.15, 0.006, 0.005), (0, 0.018, 0.0095), "brass", 0.0012)
    plate.done()
    wheel = kit.Part("Wheel")
    wheel.lathe([(0, 0), (0.05, 0), (0.052, 0.003), (0.05, 0.008), (0.045, 0.009), (0.043, 0.0065), (0.022, 0.0065), (0.02, 0.01), (0, 0.01)], (0, 0, 0), "brass", 48)
    for turn in range(24):
        a = turn * math.pi / 12
        wheel.box((0.005, 0.003, 0.006), (math.cos(a) * 0.0525, math.sin(a) * 0.0525, 0.004), "brass", 0.0008, (0, 0, turn * 15), 1)
    wheel.done()
