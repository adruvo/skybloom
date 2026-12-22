"""Ilse's bench: the worn top, the slate the shell stands on, the case with a place for every
kind of star, the standing slate that shows the bloom, and the telephone to the store."""

import math

import kit

TOP = 0.95
SLATE = 0.009  # the slate lies on the bench, the turntable on the slate
CASE = (4, 5)  # columns and rows of the star case, as in src/bench/star_case.gd
PITCH = (0.066, 0.076)


def build_bench():
    part = kit.Part("Bench")
    for index in range(4):
        part.box((2.9, 0.262, 0.07), (0, -0.36 + index * 0.265, TOP - 0.0353), "dark_oak", 0.008)
    part.picture((2.9, 1.06), "benchtop", (0, 0.035, TOP))
    part.box((2.8, 0.05, 0.14), (0, -0.44, TOP - 0.14), "dark_oak", 0.01)
    for x in (-1.3, 1.3):
        for y in (-0.38, 0.42):
            part.box((0.11, 0.11, TOP - 0.07), (x, y, (TOP - 0.07) / 2), "dark_oak", 0.015)
    part.box((2.8, 0.03, 0.075), (0, 0.55, TOP + 0.037), "dark_oak", 0.008)
    # A drawer that does not close any more, with paper sticking out of it.
    part.box((0.5, 0.04, 0.11), (0.62, -0.5, TOP - 0.14), "bench", 0.006)
    part.lathe([(0, 0), (0.014, 0), (0.018, 0.012), (0.01, 0.022), (0, 0.024)], (0.62, -0.52, TOP - 0.14), "brass", 16, (90, 0, 0))
    # The slate, broken at one corner.
    a, b, c = 0.335, 0.295, 0.05
    outline = [(-a, -b), (a - c, -b), (a, -b + c * 0.8), (a, b), (-a + c * 0.4, b), (-a, b - c * 0.7)]
    part.prism(outline, SLATE - 0.0006, (0, 0.0, TOP + SLATE / 2 - 0.0004), "work_slate_edge", 0.0015, (-90, 0, 0))
    part.picture((0.655, 0.575), "work_slate", (0, 0, TOP + SLATE), part=(0.02, 0.077, 0.98, 0.923))
    part.done()
    table = kit.Part("Turntable")
    table.lathe([(0, 0), (0.105, 0), (0.112, 0.006), (0.112, 0.014), (0.06, 0.024), (0.055, 0.034), (0.0, 0.034)], (0, 0, 0), "brass", 48)
    table.lathe([(0.082, 0.036), (0.093, 0.041), (0.096, 0.052), (0.087, 0.056), (0.078, 0.05), (0.082, 0.036)], (0, 0, 0), "rope", 40)
    table.done((0, 0, TOP + SLATE))


def build_case():
    """Origin: middle of the floor. Every place has a rail in front for its label."""
    case = kit.Part("StarCase")
    wide, deep = CASE[0] * PITCH[0], CASE[1] * PITCH[1]
    case.box((wide + 0.022, deep + 0.022, 0.006), (0, 0, 0.003), "bench", 0.001, segments=1)
    for side in (-1, 1):
        case.box((0.011, deep + 0.022, 0.034), (side * (wide / 2 + 0.0055), 0, 0.017), "case", 0.002)
        case.box((wide, 0.011, 0.034), (0, side * (deep / 2 + 0.0055), 0.017), "case", 0.002)
    for column in range(1, CASE[0]):
        case.box((0.004, deep, 0.025), (column * PITCH[0] - wide / 2, 0, 0.0145), "case", 0.001, segments=1)
    for row in range(CASE[1]):
        front = deep / 2 - (row + 1) * PITCH[1]
        case.box((wide, 0.004, 0.022), (0, front + 0.0195, 0.013), "case", 0.001, segments=1)
        case.box((wide, 0.018, 0.012), (0, front + 0.0095, 0.009), "case", 0.001, segments=1)
        for column in range(CASE[0]):
            x = (column + 0.5) * PITCH[0] - wide / 2
            case.box((0.056, 0.0155, 0.001), (x, front + 0.0095, 0.0157), "paper", 0.0002, (14, 0, 0), 1)
    for side in (-1, 1):
        case.box((0.03, 0.004, 0.02), (side * (wide / 2 - 0.012), -deep / 2 - 0.0125, 0.018), "brass", 0.001)
    case.done()
    frame = kit.Part("CaseFrame")
    w, d = PITCH[0] / 2 - 0.0005, PITCH[1] / 2 - 0.0105
    frame.tube([(-w, -d, 0), (w, -d, 0), (w, d, 0), (-w, d, 0), (-w, -d, 0)], 0.0019, "chosen_bead", 6)
    frame.done()
    pull = kit.Part("CasePull")
    pull.tube([(-0.028, 0, 0), (-0.028, -0.014, 0.001), (-0.02, -0.02, 0.001), (0.02, -0.02, 0.001), (0.028, -0.014, 0.001), (0.028, 0, 0)], 0.0032, "brass", 10)
    pull.done()


def build_picture_slate():
    """The small slate that stands at the back. The game draws on Face what the shell on the
    bench would become. Origin: middle of its lower edge."""
    frame = kit.Part("PictureSlate")
    side, rim = 0.25, 0.017
    for x in (-1, 1):
        frame.box((rim, 0.014, side + rim * 2), (x * (side + rim) / 2, 0, side / 2 + rim), "case", 0.003)
    for z in (rim / 2, side + rim * 1.5):
        frame.box((side + rim * 2, 0.0135, rim), (0, 0, z), "case", 0.003)
    frame.box((side, 0.006, side), (0, 0.003, side / 2 + rim), "work_slate_edge", 0.001, segments=1)
    for x in (-0.09, 0.09):
        frame.box((0.014, 0.012, 0.25), (x, 0.055, 0.1), "case", 0.002, (-24, 0, 0))
    # String and a chalk that hangs on it.
    frame.tube([(side / 2 + 0.01, -0.008, side * 0.98), (side / 2 + 0.024, -0.012, side * 0.7), (side / 2 + 0.02, -0.012, side * 0.42)], 0.0011, "rope", 6)
    frame.lathe([(0, 0), (0.0045, 0.001), (0.005, 0.04), (0, 0.042)], (side / 2 + 0.02, -0.012, side * 0.42 - 0.04), "chalk", 10)
    frame.done()
    face = kit.Part("PictureFace")
    face.picture((side, side), "work_slate", (0, -0.0008, side / 2 + rim), (90, 0, 0))
    face.done()


def build_telephone():
    phone = kit.Part("Telephone")
    phone.lathe([(0, 0), (0.05, 0), (0.054, 0.006), (0.05, 0.014), (0.024, 0.024), (0.013, 0.034), (0.011, 0.15), (0.017, 0.158), (0.017, 0.17), (0, 0.172)], (0, 0, 0), "bakelite", 32)
    phone.lathe([(0.0545, 0.004), (0.0565, 0.007), (0.0545, 0.01)], (0, 0, 0), "brass", 32)
    phone.lathe([(0.0125, 0.06), (0.0145, 0.064), (0.0145, 0.07), (0.0125, 0.074)], (0, 0, 0), "brass", 20)
    phone.lathe([(0, 0), (0.012, 0), (0.014, 0.02), (0.031, 0.046), (0.032, 0.05), (0.024, 0.046), (0, 0.03)], (0, -0.006, 0.172), "bakelite", 24, (62, 0, 0))
    phone.lathe([(0.031, 0.044), (0.0335, 0.048), (0.031, 0.052)], (0, -0.006, 0.172), "brass", 24, (62, 0, 0))
    phone.tube([(0.012, 0, 0.128), (0.03, 0, 0.131), (0.045, 0, 0.136)], 0.003, "brass", 8)
    phone.lathe([(0, -0.052), (0.021, -0.05), (0.023, -0.04), (0.013, -0.026), (0.0105, 0.03), (0.013, 0.05), (0, 0.054)], (0.047, 0, 0.122), "bakelite", 20)
    phone.tube([(0.047, 0, 0.176), (0.062, -0.01, 0.12), (0.07, -0.02, 0.03), (0.055, -0.03, 0.004), (0.02, -0.056, 0.004), (-0.03, -0.05, 0.004)], 0.0024, "ink", 6)
    phone.done()


def build_tin():
    """For what goes back: an old biscuit tin, dented."""
    tin = kit.Part("Tin")
    tin.lathe([(0, 0), (0.052, 0), (0.054, 0.004), (0.053, 0.038), (0.0555, 0.041), (0.0535, 0.043), (0.0505, 0.04), (0.0505, 0.006), (0, 0.006)], (0, 0, 0), "tin", 36, squash=(1.18, 0.86))
    tin.lathe([(0.0546, 0.012), (0.0549, 0.014), (0.0546, 0.028)], (0, 0, 0), "paint_red", 36, squash=(1.18, 0.86))
    tin.done()


def build_all():
    build_bench()
    build_case()
    build_picture_slate()
    build_telephone()
    build_tin()
