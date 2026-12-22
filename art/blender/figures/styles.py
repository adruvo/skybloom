"""One hairstyle for each person. Places are (turn, up, height over the skin) in degrees and
head measures, or a Vector for hair that hangs free."""

import math

import numpy as np
from mathutils import Vector

from figures.hair import Hair


def sway(index, much=1.0):
    """A small repeatable difference between neighbours."""
    return much * math.sin(index * 2.399 + 0.7)


def bun_and_band(head, surface):
    """Combed back over the ears into a bun."""
    hair = Hair(head, "Hair", surface)
    hair.cap(lambda t: 44 - abs(t) * 0.24 if abs(t) < 100 else -20)
    knot = Vector((0, 0.105, 0.148))
    for index in range(31):
        turn = -150 + index * 10
        low = 44 - abs(turn) * 0.24 if abs(turn) < 100 else -18
        end = knot + Vector((math.sin(math.radians(turn)) * 0.026, -0.012, sway(index, 0.008)))
        hair.lock([(turn, low, 0.0), (turn * 1.06, low + 14, 0.009), (turn + (180 - abs(turn)) * 0.36 * (1 if turn >= 0 else -1), 58, 0.012), end], 0.0125, 0.006, root=0.45, tip=0.4)
    for ring in range(3):
        for index in range(9):
            a = 2 * math.pi * index / 9 + ring * 0.35
            wide = (0.047, 0.036, 0.018)[ring]
            line = [knot + Vector((math.cos(b) * wide, 0.004 + ring * 0.017, math.sin(b) * wide)) for b in (a, a + 0.5, a + 1.0, a + 1.5)]
            hair.lock(line, 0.017 - ring * 0.002, 0.011, middle=knot - Vector((0, 0.03, 0)), root=0.5, tip=0.3)
    for side in (-1, 1):
        hair.lock([(side * 62, 30, 0.004), (side * 70, 8, 0.009), (side * 64, -14, 0.012), (side * 70, -24, 0.01)], 0.006, 0.0035)
    hair.done()


def spikes(head, surface):
    """Combed once, on Sunday."""
    hair = Hair(head, "Hair", surface)
    hair.cap(lambda t: 40 - abs(t) * 0.3 if abs(t) < 100 else -12)
    count = 0
    for up, number, long, lean in ((80, 5, 0.052, 6), (62, 11, 0.056, 14), (44, 16, 0.05, 20), (26, 15, 0.036, 26), (8, 11, 0.026, 26)):
        for index in range(number):
            count += 1
            turn = -180 + 360 * (index + 0.5 * (up % 4 == 0)) / number
            if up < 40 and abs(turn) < 62 or up < 12 and abs(turn) < 100:
                continue
            drift = sway(count, 24)
            hair.lock([(turn, up, -0.002), (turn + drift * 0.3, up - lean * 0.5, long * 0.45), (turn + drift, up - lean + sway(count + 3, 12), long * (1 + sway(count + 1, 0.2)))], 0.0175, 0.0085, root=0.9, tip=0.04)
    for index in range(8):
        turn = -44 + index * 12.5
        hair.lock([(turn * 0.8, 60, 0.004), (turn, 48, 0.02), (turn + sway(index, 14), 31 + sway(index + 2, 5), 0.016)], 0.014, 0.0065, root=0.8)
    hair.done()


def braids(head, surface):
    """Parted in the middle, two braids that leave the head behind the ears."""
    hair = Hair(head, "Hair", surface)
    hair.cap(lambda t: 46 - abs(t) * 0.36 if abs(t) < 100 else -24)
    for side in (-1, 1):
        root = Vector((side * 0.098, 0.03, -0.034))
        for index in range(13):
            t = index / 12
            low = 47 + 41 * math.sin(math.pi * min(t * 1.2, 1) * 0.5)
            start = (side * (3 if t < 0.75 else 3 + (t - 0.75) * 40), low, 0.004) if t < 0.62 else (side * (180 - (1 - t) * 300 * 0.02), 90 - (t - 0.62) * 230, 0.004)
            hair.lock([start, (side * (46 + 74 * t), 40 - 8 * t, 0.0125), (side * (84 + 34 * t), 6 - 5 * t, 0.012), root], 0.0145, 0.006, root=0.7, tip=0.5)
        for index in range(5):
            turn = side * (5 + index * 9.5)
            hair.lock([(side * 4, 62 + index * 2, 0.006), (turn * 0.9, 50, 0.015), (turn + side * 3, 27 - index * 1.5 + sway(index, 2), 0.009)], 0.0115, 0.0055, root=0.75)
        path = [root + Vector((side * (0.012 + 0.034 * t - 0.012 * t * t), -0.012 - 0.052 * t, -0.012 - 0.2 * t)) for t in np.linspace(0, 1, 12)]
        for index in range(11):
            for half in (-1, 1):
                a, b = path[index], path[min(index + 1, 11)]
                fat = 1.0 - 0.035 * index
                hair.lock([a + Vector((half * 0.0125 * fat, 0.003, 0.009)), a + Vector((half * 0.0135 * fat, -0.009, -0.002)), b + Vector((-half * 0.004, -0.008, -0.009))], 0.0088 * fat, 0.0088 * fat, middle=tuple(a + Vector((0, 0.05, 0))), root=0.6, tip=0.35, steps=7)
        for index in range(5):
            hair.lock([path[-1] + Vector((0, 0, -0.012)), path[-1] + Vector((side * 0.002 + sway(index, 0.005), sway(index + 1, 0.004), -0.03)), path[-1] + Vector((side * 0.006 + sway(index, 0.011), sway(index + 1, 0.008), -0.055))], 0.0062, 0.004, steps=7)
    hair.done()


def sea_beard(head, surface):
    """A full beard in three rows, a moustache over it, hair that shows below the cap."""
    beard = Hair(head, "Beard", surface)
    count = 0
    for low, wide, long in ((-52, 78, 0.055), (-40, 92, 0.062), (-29, 98, 0.06)):
        number = 17
        for index in range(number):
            count += 1
            turn = -wide + 2 * wide * index / (number - 1)
            if low > -35 and abs(turn) < 24:
                continue
            up = low + 22 * (abs(turn) / 98) ** 1.8
            start = head.on_skin(turn, up, -0.001)
            out = Vector((start.x, start.y - 0.01, 0)).normalized()
            drop = long * (1 + sway(count, 0.12)) * (1.12 - 0.5 * (abs(turn) / 98) ** 1.4)
            inward = -start.x * 0.34
            beard.lock([start, start + out * 0.015 + Vector((inward * 0.25, 0, -drop * 0.42)), start + out * 0.005 + Vector((inward + sway(count, 0.005), 0.006, -drop))], 0.0155, 0.0085, root=0.7, tip=0.08)
    k = head.look
    for side in (-1, 1):
        for index in range(4):
            start = head.before(side * (0.002 + index * 0.0045), k.nose_tip - 0.0145 - index * 0.0006, 0.003)
            reach = head.before(side * (0.024 + index * 0.0075), k.mouth_at + 0.0045 - index * 0.002, 0.0135)
            end = head.before(side * (0.041 + index * 0.006), k.mouth_at - 0.012 + index * 0.0035, 0.008)
            beard.lock([start, reach, end], 0.0088, 0.0062, root=0.65)
    beard.done()
    hair = Hair(head, "Hair", surface)
    hair.cap(lambda t: 30 if abs(t) < 70 else -26)
    for index in range(21):
        turn = 78 + index * 10.2
        hair.lock([(turn, 22, 0.006), (turn, -8, 0.0145), (turn + sway(index, 4), -31 + sway(index, 4), 0.01)], 0.0155, 0.0075, root=0.9)
    hair.done()


def curls(head, surface):
    """A cloud: corkscrews in every direction."""
    hair = Hair(head, "Hair", surface)
    hair.cap(lambda t: 42 - abs(t) * 0.2 if abs(t) < 100 else -22, 0.03)
    count = 380
    for index in range(count):
        up = math.degrees(math.asin(1 - 1.34 * (index + 0.5) / count))
        turn = (index * 137.508) % 360 - 180
        if abs(turn) < 72 and up < 45 - abs(turn) * 0.2 or abs(turn) < 100 and up < 12:
            continue
        long = 0.05 + sway(index, 0.007) + 0.012 * max(up, 0) / 90
        hair.curl((turn, up, -0.002), (turn + sway(index, 9), up - 9 + sway(index + 5, 6), long), 0.0078, 0.0098, 2.5, index * 1.7)
    hair.done()


def tufts(head, surface):
    """What is left above the ears, never yet flattened, and a clipped moustache."""
    hair = Hair(head, "Hair", surface)
    for side in (-1, 1):
        for row, up in enumerate((27, 12, -3)):
            for index in range(9):
                turn = side * (80 + index * 12.5)
                lift = 0.022 if row == 0 else 0.016
                hair.lock([(turn, up, -0.001), (turn + side * 7, up + 3 - row * 3, lift), (turn + side * (17 + sway(index + row, 8)), up - 7 + sway(index * 2 + row, 9), lift + 0.012 + sway(index, 0.007))], 0.0135, 0.0065, root=0.8)
    k = head.look
    for side in (-1, 1):
        for index in range(4):
            start = head.before(side * (0.002 + index * 0.004), k.nose_tip - 0.0155, 0.0015)
            hair.lock([start, head.before(side * (0.012 + index * 0.0045), k.mouth_at + 0.0085 - index * 0.0004, 0.006), head.before(side * (0.021 + index * 0.0052), k.mouth_at + 0.002 + index * 0.0008, 0.0035)], 0.0052, 0.0038, root=0.7, steps=7)
    hair.done()


def bob(head, surface):
    """Cut straight at the jaw, tucked in by the wind and a cap."""
    hair = Hair(head, "Hair", surface)
    hair.cap(lambda t: 40 - abs(t) * 0.25 if abs(t) < 90 else -24)
    for layer in range(2):
        for index in range(27):
            turn = 52 + index * 9.85 + layer * 5
            back = 1 - abs(turn - 180) / 128
            top = head.on_skin(turn, 40, 0.006 + layer * 0.004)
            middle = head.on_skin(turn, 2, 0.021 + layer * 0.004)
            low = head.on_skin(turn, -20, 0.02 + layer * 0.003)
            end = Vector((low.x * 0.83, low.y * 0.83 + 0.002, -0.082 - 0.012 * back + sway(index + layer, 0.004) + layer * 0.008))
            hair.lock([top, middle, low, end], 0.0165, 0.007, root=0.85, tip=0.16)
    for side in (-1, 1):
        for index in range(4):
            hair.lock([(side * (12 + index * 10), 44, 0.006), (side * (30 + index * 9), 36, 0.013), (side * (52 + index * 5), 20 - index * 2, 0.012), (side * (64 + index * 4), -4 - index * 4, 0.014)], 0.0105, 0.0052, root=0.7)
    hair.done()


def high_tail(head, surface):
    """Pulled up out of the way with whatever was in the pocket."""
    hair = Hair(head, "Hair", surface)
    hair.cap(lambda t: 45 - abs(t) * 0.3 if abs(t) < 100 else -20)
    knot = Vector((0, 0.062, 0.142))
    for index in range(29):
        turn = -160 + index * 11.4
        low = 45 - abs(turn) * 0.3 if abs(turn) < 100 else -18
        way = (180 - abs(turn)) * 0.4 * (1 if turn >= 0 else -1)
        hair.lock([(turn, low, 0.0), (turn + way * 0.3, low + 18, 0.008), (turn + way, 66, 0.01), knot], 0.0125, 0.0055, root=0.45, tip=0.45)
    for index in range(15):
        a = 2 * math.pi * index / 15
        out = Vector((math.cos(a) * 0.03, math.sin(a) * 0.022, 0))
        hair.lock([knot + out * 0.3, knot + out * 1.2 + Vector((0, 0.04, 0.034)), knot + out * 1.5 + Vector((0, 0.095, -0.01)), knot + out * 1.1 + Vector((sway(index, 0.012), 0.112 + sway(index + 2, 0.01), -0.105 + sway(index + 1, 0.022)))], 0.013, 0.0075, root=0.5)
    for side, turn in ((-1, 58), (1, 50)):
        hair.lock([(side * turn, 32, 0.004), (side * (turn + 6), 8, 0.012), (side * (turn - 2), -20, 0.014)], 0.0055, 0.0032)
    hair.done()


def tall_wave(head, surface):
    """Built on a Monday, holds until the council rises on Friday."""
    hair = Hair(head, "Hair", surface)
    hair.cap(lambda t: 47 - abs(t) * 0.3 if abs(t) < 100 else -20, 0.02)
    for tier, (up, wide, high, number) in enumerate(((0.08, 0.108, 0.034, 15), (0.12, 0.1, 0.034, 14), (0.157, 0.084, 0.032, 12), (0.19, 0.058, 0.03, 9), (0.213, 0.026, 0.026, 5))):
        for index in range(number):
            a = 2 * math.pi * index / number + tier * 0.4
            line = [Vector((math.sin(b) * wide, 0.026 - math.cos(b) * wide * 1.02, up + drop)) for b, drop in ((a, -0.012), (a + 0.28, 0.006), (a + 0.56, 0.012), (a + 0.84, 0.002))]
            hair.lock(line, high * 0.62, 0.017, middle=(0, 0.026, up), root=0.55, tip=0.35)
    for side in (-1, 1):
        for index in range(7):
            hair.lock([(side * (46 + index * 18), 32 - index * 6, 0.002), (side * (56 + index * 17), 36, 0.014), (side * (70 + index * 15), 52, 0.03)], 0.0145, 0.0075, root=0.5, tip=0.4)
        for twist in (0, 1):
            hair.curl((side * 66, 14, 0.004), (side * 68, -30, 0.012), 0.0055, 0.0042, 3.0, twist * math.pi)
    hair.done()


def under_cap(head, surface):
    """Needs a cut. Has needed one since August."""
    hair = Hair(head, "Hair", surface)
    hair.cap(lambda t: 34 - abs(t) * 0.2 if abs(t) < 90 else -20)
    for index in range(25):
        turn = 60 + index * 10
        hair.lock([(turn, 28, 0.006), (turn + sway(index, 3), 0, 0.015), (turn + sway(index, 9), -20 + sway(index + 1, 6), 0.02 + sway(index, 0.006))], 0.0145, 0.007, root=0.85)
    for index in range(7):
        turn = -40 + index * 12
        hair.lock([(turn, 46, 0.004), (turn + 5, 38, 0.017), (turn + 14 + sway(index, 6), 21 + sway(index, 4), 0.013)], 0.0135, 0.006, root=0.8)
    hair.done()


def walrus(head, surface):
    """A moustache like a broom, side hair cut with a ruler."""
    hair = Hair(head, "Hair", surface)
    hair.cap(lambda t: 34 if abs(t) < 80 else -16)
    for index in range(24):
        turn = 74 + index * 9.2
        hair.lock([(turn, 24, 0.004), (turn, 4, 0.009), (turn, -15, 0.004)], 0.013, 0.005, root=0.9, tip=0.3)
    k = head.look
    for side in (-1, 1):
        for index in range(7):
            start = head.before(side * (0.002 + index * 0.0042), k.nose_tip - 0.0135, 0.004)
            middle = head.before(side * (0.007 + index * 0.0058), k.mouth_at + 0.0065, 0.0145)
            hair.lock([start, middle, head.before(side * (0.009 + index * 0.0066), k.mouth_at - 0.0085 + index * 0.0009, 0.0085)], 0.0072, 0.0058, root=0.8, tip=0.3)
    hair.done()


def city_beard(head, surface):
    """Oiled, parted, pointed. The chin arrives a moment before the man."""
    hair = Hair(head, "Hair", surface)
    hair.cap(lambda t: 42 - abs(t) * 0.14 if abs(t) < 100 else -20, 0.006)
    for side in (-1, 1):
        for index in range(12):
            t = index / 11
            hair.lock([(side * 14, 44 + 36 * t, 0.004), (side * (40 + 60 * t), 44, 0.013), (side * (74 + 72 * t), 18 - 8 * t, 0.011), (side * (92 + 72 * t), -10 - 6 * t, 0.007)], 0.0145, 0.0055, root=0.7, tip=0.25)
    k = head.look
    for index in range(13):
        turn = -36 + index * 6
        start = head.on_skin(turn, -44 + abs(turn) * 0.1, -0.001)
        tip = Vector((start.x * 0.12, k.chin_at[0] - 0.03, k.chin_at[1] - 0.062 + abs(turn) * 0.0004))
        hair.lock([start, (start + tip) / 2 + Vector((start.x * 0.2, -0.012, 0.002)), tip], 0.0098, 0.0065, root=0.7)
    for side in (-1, 1):
        for index in range(3):
            start = head.before(side * (0.002 + index * 0.004), k.nose_tip - 0.0145, 0.002)
            hair.lock([start, head.before(side * (0.019 + index * 0.004), k.mouth_at + 0.008 - index * 0.0015, 0.008), head.before(side * 0.037, k.mouth_at + 0.009, 0.007), head.before(side * 0.043, k.mouth_at + 0.019, 0.006)], 0.0052, 0.0042, root=0.7)
    hair.done()


def stubble_beard(head, surface):
    """Cut with whatever was in the boat: short, uneven, with a chin that got away."""
    beard = Hair(head, "Beard", surface)
    count = 0
    for low, wide, long in ((-56, 70, 0.034), (-46, 84, 0.034), (-36, 94, 0.031), (-26, 98, 0.027)):
        for index in range(19):
            count += 1
            turn = -wide + 2 * wide * index / 18
            if low > -40 and abs(turn) < 25:
                continue
            up = low + 22 * (abs(turn) / 98) ** 1.8
            start = head.on_skin(turn, up, -0.001)
            out = Vector((start.x, start.y - 0.01, 0)).normalized()
            drop = long * (1 + sway(count, 0.3)) * (1.35 if abs(turn) < 22 else 1.0)
            beard.lock([start, start + out * 0.009 + Vector((0, 0, -drop * 0.45)), start + out * 0.006 + Vector((sway(count, 0.006), 0.003, -drop))], 0.0118, 0.0052, root=0.75, tip=0.1)
    k = head.look
    for side in (-1, 1):
        for index in range(4):
            start = head.before(side * (0.002 + index * 0.0045), k.nose_tip - 0.0145, 0.002)
            end = head.before(side * (0.026 + index * 0.005), k.mouth_at + 0.001 - index * 0.003, 0.005)
            middle = (start + end) / 2 + Vector((0, -0.005, 0.0015))
            beard.lock([start, middle, end], 0.0066, 0.0042, root=0.7)
    beard.done()
    hair = Hair(head, "Hair", surface)
    hair.cap(lambda t: 30 if abs(t) < 72 else -24)
    for index in range(23):
        turn = 80 + index * 9.1
        hair.lock([(turn, 20, 0.006), (turn, -10, 0.013), (turn + sway(index, 9), -38 + sway(index, 7), 0.018)], 0.0148, 0.006, root=0.9)
    hair.done()


def long_braid(head, surface):
    """White, combed back, one braid over the shoulder that was started in another century."""
    hair = Hair(head, "Hair", surface)
    hair.cap(lambda t: 47 - abs(t) * 0.22 if abs(t) < 100 else -26, 0.004)
    for side in (-1, 1):
        for index in range(13):
            turn = side * (4 + index * 8.6)
            up = 46 - abs(turn) * 0.21
            hair.lock([(turn, up, 0.003), (turn + side * 26, up + 14 - index * 1.5, 0.015), (side * (132 + index * 2), 16 - index * 3, 0.016), (side * 172, -22, 0.013)], 0.0135, 0.006, root=0.85, tip=0.3, steps=10)
    path = [Vector((0.02, 0.09, -0.075)), Vector((0.085, 0.045, -0.12)), Vector((0.112, -0.045, -0.165)), Vector((0.104, -0.088, -0.235)), Vector((0.098, -0.105, -0.32)), Vector((0.094, -0.11, -0.4))]
    for strand in range(3):
        for link in range(15):
            t = (link + strand / 3) / 15.6
            at = _along(path, t)
            ahead = (_along(path, min(t + 0.06, 1.0)) - at).normalized()
            across = ahead.cross(Vector((0.3, -1, 0))).normalized()
            swing = (-1 if (link + strand) % 2 else 1) * (0.0135 - 0.004 * t)
            hair.lock([at + across * swing - ahead * 0.014, at - across * swing * 0.4 + Vector((0.002, -0.009, 0)), at - across * swing + ahead * 0.02], 0.0115 - 0.003 * t, 0.0075, root=0.6, tip=0.35, steps=5)
    end = path[-1]
    for index in range(7):
        a = index * 0.9
        hair.lock([end, end + Vector((math.cos(a) * 0.008, math.sin(a) * 0.006, -0.026)), end + Vector((math.cos(a) * 0.012, math.sin(a) * 0.008, -0.056))], 0.0062, 0.0042, root=0.8)
    hair.done()


def _along(path, t):
    """A place on a line of points, t from 0 to 1."""
    spot = min(max(t, 0.0), 1.0) * (len(path) - 1)
    index = min(int(spot), len(path) - 2)
    return path[index].lerp(path[index + 1], spot - index)
