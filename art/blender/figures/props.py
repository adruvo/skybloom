"""What people hold: each one thing that tells who they are. Every prop is modelled around
its grip and hangs on the hand."""

import math

from mathutils import Vector

import kit
from figures.clay import attach, ball, bow, clay, limb, lock


def give(part, hand, at, turn=(0, 0, 0)):
    """Puts a finished part into a hand at a world place."""
    item = attach(part.name, part.mesh_data(), at, hand)
    item.rotation_euler = [math.radians(a) for a in turn]
    return item


def loaf(hand, at, turn):
    """A round country loaf in a cloth."""
    part = kit.Part("Loaf")
    rows = []
    for r in range(25):
        up = math.pi * (r / 24 - 0.5)
        row = []
        for c in range(65):
            a = 2 * math.pi * c / 64
            wide = math.cos(up) * 0.128
            x, y = math.cos(a) * wide, math.sin(a) * wide
            score = 0.0
            for slash in (-0.052, 0.0, 0.052):
                across = abs(x * 0.8 + y * 0.6 - slash)
                along = abs(y * 0.8 - x * 0.6)
                if up > 0 and along < 0.085:
                    score = max(score, 0.013 * max(1 - across / 0.013, 0.0) * min((0.085 - along) / 0.02, 1.0))
            row.append((math.cos(a) * wide, math.sin(a) * wide, math.sin(up) * (0.088 if up > 0 else 0.05) - score))
        rows.append(row)
    part.sheet(rows, "crust")
    cloth = []
    for level, (out, high) in enumerate(((0.05, -0.062), (0.118, -0.042), (0.142, 0.0), (0.15, 0.022), (0.144, 0.02))):
        row = []
        for s in range(49):
            a = 2 * math.pi * s / 48
            reach = out + 0.012 * math.sin(a * 5 + 1) * level / 3
            row.append((math.cos(a) * reach, math.sin(a) * reach, high + 0.016 * math.sin(a * 7) * level / 3))
        cloth.append(row)
    part.sheet(cloth, "cloth_white")
    part.sheet([[(x * 0.98, y * 0.98, z + 0.002) for x, y, z in row[::-1]] for row in cloth], "cloth_white")
    return give(part, hand, at, turn)


def flour(item):
    """Pale cuts and a dusting on the crust, as blushes for figures.clay.shade."""
    turn = item.rotation_euler.to_matrix()
    marks = []
    for slash in (-0.052, 0.0, 0.052):
        for step in range(13):
            along = -0.078 + 0.013 * step
            x, y = slash * 0.8 - along * 0.6, slash * 0.6 + along * 0.8
            high = 0.088 * math.sqrt(max(1 - (x * x + y * y) / 0.128**2, 0)) - 0.01
            marks.append((Vector(item["origin"]) + turn @ Vector((x, y, high)), 0.021, (1.6, 2.5, 4.4), 0.95, "crust"))
    return marks


def lantern(hand, at):
    """A storm lantern; `at` is the top of its handle."""
    part = kit.Part("Lantern")
    part.tube([(math.cos(a) * 0.055, 0, -0.06 + math.sin(a) * 0.058) for a in (math.pi * s / 14 for s in range(15))], 0.0035, "iron", 6)
    part.lathe([(0, -0.29), (0.062, -0.29), (0.066, -0.275), (0.066, -0.245), (0.045, -0.23), (0.04, -0.222)], (0, 0, 0), "paint_red", 22)
    part.lathe([(0.036, -0.222), (0.05, -0.19), (0.05, -0.15), (0.034, -0.115)], (0, 0, 0), "glass", 22)
    part.lathe([(0.0, -0.215), (0.013, -0.2), (0.015, -0.18), (0.006, -0.155), (0, -0.145)], (0, 0, 0), "lamp", 12)
    part.lathe([(0.04, -0.118), (0.052, -0.11), (0.05, -0.095), (0.028, -0.075), (0.03, -0.058), (0.016, -0.05), (0, -0.048)], (0, 0, 0), "paint_red", 22)
    for side in (-1, 1):
        part.tube([(side * 0.06, 0, -0.26), (side * 0.064, 0, -0.17), (side * 0.055, 0, -0.06)], 0.0045, "paint_red", 6)
    return give(part, hand, at)


def boat(hand, at, turn):
    """The twins' racing boat, all of 22 centimetres."""
    part = kit.Part("ToyBoat")
    rows = []
    for s in range(13):
        t = s / 12
        beam = 0.034 * math.sin(math.pi * min(0.18 + t * 0.82, 1.0)) ** 0.7 + 0.001
        rows.append([(-0.11 + 0.23 * t, math.cos(math.pi * k / 8) * beam, 0.012 * t * t - math.sin(math.pi * k / 8) ** 0.8 * 0.034 * (1 - 0.5 * t**4)) for k in range(9)])
    part.sheet([row[::-1] for row in rows], "paint_red")
    part.sheet([[(row[0][0], row[0][1] * (1 - 2 * k / 4), row[0][2] - 0.003) for k in range(5)] for row in rows], "oak")
    part.tube([(0.0, 0, 0), (0.0, 0, 0.21)], 0.0035, "oak", 7)
    for front, tip, low in ((0.1, 0.0, 0.03), (-0.085, -0.004, 0.022)):
        sail = []
        for r in range(8):
            t = r / 7
            reach = [Vector((tip * 0.05, 0, low)).lerp(Vector((front, 0, low)), c / 6) for c in range(7)]
            sail.append([(p.x * (1 - t), 0.02 * math.sin(math.pi * c / 6) * (1 - t) + 0.002, p.z + (0.195 - low) * t) for c, p in enumerate(reach)])
        part.sheet(sail, "cloth_white")
        part.sheet([[(x, y - 0.0015, z) for x, y, z in row[::-1]] for row in sail], "cloth_white")
    part.prism([(0, 0.21), (0.04, 0.2), (0, 0.19)], 0.002, (0, 0, 0), "cloth_red")
    return give(part, hand, at, turn)


def flag(hand, at, turn):
    """A green starting flag on a stick, held at its lower end. The wind blows it away from the face."""
    part = kit.Part("Flag")
    part.tube([(0, 0, -0.09), (0, 0, 0.36)], 0.0065, "oak", 8, 0.8)
    rows = []
    for c in range(15):
        t = c / 14
        rows.append([(-0.005 - 0.2 * t, 0.018 * math.sin(t * 7 + r * 0.25) * t, 0.345 - 0.135 * r / 8 - 0.018 * t * t + 0.004 * math.sin(t * 9)) for r in range(9)])
    part.sheet(rows, "cloth_green")
    part.sheet([[(x, y + 0.0016, z) for x, y, z in row[::-1]] for row in rows], "cloth_green")
    return give(part, hand, at, turn)


def books(hand, at, turn):
    """Three school books and a ruler, carried in the arm. Lying on their long edge."""
    part = kit.Part("Books")
    depth = -0.045
    for thick, high, wide, cover in ((0.034, 0.235, 0.17, "book_blue"), (0.026, 0.215, 0.155, "book_red"), (0.03, 0.2, 0.15, "leather")):
        middle = depth + thick / 2
        for side in (-1, 1):
            part.box((wide, 0.0045, high), (0, middle + side * (thick / 2 - 0.002), 0), cover, 0.0015, segments=1)
        part.box((0.006, thick, high), (-wide / 2, middle, 0), cover, 0.002, segments=1)
        part.box((wide - 0.012, thick - 0.007, high - 0.012), (0.001, middle, 0), "paper", 0.001, segments=1)
        depth += thick + 0.001
    part.box((0.03, 0.004, 0.3), (0.045, -0.049, 0.02), "oak", 0.001, (0, 9, 0), 1)
    return give(part, hand, at, turn)


def watch(hand, at, turn):
    """An open pocket watch; its face looks along -y."""
    part = kit.Part("Watch")
    part.lathe([(0, -0.009), (0.03, -0.008), (0.037, 0.0), (0.036, 0.006), (0.031, 0.008)], (0, 0, 0), "brass", 28, (90, 0, 0))
    part.lathe([(0, 0.0064), (0.032, 0.0064)][::-1], (0, 0, 0), "enamel", 28, (90, 0, 0))
    for index in range(12):
        a = math.pi * index / 6
        part.box((0.0022, 0.001, 0.006), (math.sin(a) * 0.026, -0.0068, math.cos(a) * 0.026), "ink", 0, (0, math.degrees(a), 0))
    part.box((0.0024, 0.001, 0.019), (0.004, -0.0074, 0.007), "ink", 0, (0, 30, 0))
    part.box((0.0018, 0.001, 0.025), (-0.008, -0.0078, 0.008), "ink", 0, (0, -45, 0))
    part.lathe([(0, 0), (0.006, 0), (0.007, 0.006), (0.005, 0.012), (0, 0.012)], (0, 0, 0.036), "brass", 10)
    part.tube([(math.cos(a) * 0.011, 0, 0.056 + math.sin(a) * 0.011) for a in (math.pi * s / 8 for s in range(17))], 0.0016, "brass", 6)
    return give(part, hand, at, turn)


def binoculars(hand, at, turn):
    """Ship's glasses, held at the right barrel; they look along -y."""
    part = kit.Part("Binoculars")
    for side in (-1, 1):
        x = side * 0.034
        part.lathe([(0, 0.0), (0.019, 0.0), (0.021, 0.012), (0.017, 0.02), (0.019, 0.06), (0.027, 0.085), (0.029, 0.125), (0.031, 0.128), (0.031, 0.142), (0.027, 0.143), (0.026, 0.135)], (x, 0.06, 0), "leather", 22, (90, 0, 0))
        part.lathe([(0.0, 0.1345), (0.0262, 0.134)][::-1], (x, 0.06, 0), "glaze", 22, (90, 0, 0))
        for along in (0.013, 0.084, 0.13):
            part.lathe([(0.02, -0.003), (0.0225 if along < 0.05 else 0.031, 0), (0.02, 0.003)], (x, 0.06 - along, 0), "brass", 22, (90, 0, 0))
    part.box((0.036, 0.04, 0.012), (0, 0.005, 0.002), "brass", 0.003)
    part.lathe([(0, -0.02), (0.009, -0.02), (0.009, 0.02), (0, 0.02)], (0, 0.02, 0.012), "brass", 14, (90, 0, 0))
    return give(part, hand, at, turn)


def crate(hand, at, turn):
    """The chandlery crate: slats, straw and the paper bags that somebody ordered."""
    part = kit.Part("Crate")
    wide, deep, high = 0.36, 0.24, 0.17
    for level in range(3):
        z = -high / 2 + 0.028 + level * 0.057
        for side in (-1, 1):
            part.box((wide, 0.011, 0.048), (0, side * deep / 2, z), "oak", 0.003, (0, 0.6 * (level - 1), 0), 1)
            part.box((0.011, deep, 0.048), (side * wide / 2, 0, z), "oak", 0.003, segments=1)
    for sx in (-1, 1):
        for sy in (-1, 1):
            part.box((0.024, 0.024, high), (sx * (wide / 2 - 0.018), sy * (deep / 2 - 0.018), 0), "dark_oak", 0.003, segments=1)
    part.box((wide - 0.01, deep - 0.01, 0.012), (0, 0, -high / 2 + 0.006), "oak", 0, segments=1)
    for index in range(46):
        a = index * 2.4
        x, y = math.cos(a) * 0.15 * math.sqrt(index / 46), math.sin(a) * 0.095 * math.sqrt(index / 46)
        part.tube([(x, y, 0.035), (x + 0.03 * math.sin(a * 3), y + 0.02 * math.cos(a * 5), 0.07 + 0.012 * math.sin(a * 7)), (x + 0.055 * math.sin(a * 3), y + 0.03 * math.cos(a * 5), 0.055)], 0.0016, "crust", 4)
    for x, y, size, cord in ((-0.1, 0.02, 0.055, "cloth_red"), (0.01, 0.03, 0.062, "cloth_teal"), (0.11, -0.01, 0.052, "cloth_mustard"), (-0.03, -0.06, 0.044, "cloth_green")):
        part.lathe([(0, -0.02), (size * 0.8, -0.015), (size, 0.03), (size * 0.82, 0.075), (size * 0.32, 0.092), (size * 0.5, 0.118), (size * 0.42, 0.12)], (x, y, 0.01), "kraft", 14)
        part.lathe([(size * 0.3, 0.088), (size * 0.42, 0.093), (size * 0.3, 0.098)], (x, y, 0.01), cord, 14)
    return give(part, hand, at, turn)


def level(hand, at, turn):
    """A spirit level older than most of the walls it has judged."""
    part = kit.Part("Level")
    part.box((0.36, 0.026, 0.05), (0, 0, 0), "dark_oak", 0.004)
    for x in (-0.182, 0.182):
        part.box((0.008, 0.03, 0.054), (x, 0, 0), "brass", 0.002)
    part.box((0.09, 0.029, 0.02), (0, 0, 0.018), "brass", 0.003)
    part.lathe([(0, -0.03), (0.0075, -0.028), (0.0085, 0), (0.0075, 0.028), (0, 0.03)], (0, -0.008, 0.022), "cloth_green", 12, (0, 90, 0))
    return give(part, hand, at, turn)


def minutes(hand, at, turn):
    """The file. It has a ribbon, so it is official."""
    part = kit.Part("Minutes")
    part.box((0.2, 0.006, 0.27), (0, -0.017, 0), "cloth_wine", 0.002, segments=1)
    part.box((0.2, 0.006, 0.27), (0, 0.017, 0), "cloth_wine", 0.002, segments=1)
    for index in range(6):
        part.box((0.186, 0.0045, 0.262 + 0.005 * math.sin(index * 2.0)), (0.004 * math.sin(index), -0.0125 + index * 0.005, 0.006), "paper", 0.0008, (0, 0.8 * math.sin(index * 1.7), 0), 1)
    part.box((0.204, 0.043, 0.012), (0, 0, 0.0), "cloth_mustard", 0.002, segments=1)
    part.lathe([(0, 0.0), (0.016, 0.0), (0.018, 0.004), (0.012, 0.008), (0, 0.008)], (0, -0.022, 0.0), "cloth_red", 16, (90, 0, 0))
    return give(part, hand, at, turn)


def cane(hand, at, turn):
    """Black, silver knob, for pointing rather than leaning."""
    part = kit.Part("Cane")
    part.tube([(0, 0, -0.75), (0, 0, 0.0)], 0.0095, "ink", 10, 1.25)
    part.lathe([(0.013, -0.02), (0.015, -0.012), (0.012, 0.0), (0.021, 0.014), (0.023, 0.028), (0.016, 0.042), (0, 0.047)], (0, 0, 0), "steel", 18)
    return give(part, hand, at, turn)


def cat(hand, at, turn):
    """Three legs, one and a half ears, no interest. Lies in the crook of an arm, head to
    the left, asleep to anybody who is watching."""
    body = [ball((0, 0, 0), (0.125, 0.07, 0.066)), ball((-0.07, 0.0, 0.012), (0.066, 0.066, 0.064)), ball((0.075, 0, -0.004), (0.074, 0.07, 0.066))]
    head = Vector((-0.142, -0.04, 0.052))
    body += [ball(head, (0.054, 0.048, 0.046)), limb((-0.09, 0, 0.02), head, 0.05, 0.042)]
    body += [ball(head + Vector((side * 0.013, -0.04, -0.014)), (0.019, 0.017, 0.0145)) for side in (-1, 1)]
    body += [limb(head + Vector((0.03, 0.0, 0.03)), head + Vector((0.044, 0.004, 0.068)), 0.02, 0.005), limb(head + Vector((-0.03, 0.0, 0.03)), head + Vector((-0.04, 0.004, 0.048)), 0.02, 0.012)]
    body += [limb((-0.09, -0.045, -0.03), (-0.07, -0.085, -0.085), 0.02, 0.015), limb((0.06, -0.05, -0.03), (0.045, -0.085, -0.09), 0.023, 0.016)]
    body += lock(bow((0.13, 0.0, 0.0), (0.2, -0.06, -0.04), (0.16, -0.1, -0.12)), 0.02, 0.013)
    base = Vector(at)
    item = clay("Cat", body, "cat", 0.005, 4, (0, 0, 0), None, 0.4)
    data = item.data
    kit.bpy.data.objects.remove(item)
    made = attach("Cat", data, base, hand)
    made.rotation_euler = [math.radians(a) for a in turn]
    face = kit.Part("CatFace")
    for side in (-1, 1):
        eye = head + Vector((side * 0.024, -0.0445, 0.006))
        face.tube([eye + Vector((-0.012, 0.0015, 0.004)), eye + Vector((-0.006, -0.0015, -0.001)), eye + Vector((0.006, -0.0015, -0.001)), eye + Vector((0.012, 0.0015, 0.004))], 0.0021, "ink", 6)
        face.tube([head + Vector((0, -0.0585, -0.014)), head + Vector((side * 0.006, -0.0585, -0.02)), head + Vector((side * 0.013, -0.056, -0.019))], 0.0013, "ink", 5)
    face.lathe([(0, 0.005), (0.0065, 0.0035), (0.0045, -0.002), (0, -0.004)], head + Vector((0, -0.058, -0.0075)), "lip_rose", 12)
    attach("CatFace", face.mesh_data(), base, made)
    return made


def tabby(item):
    """Dark bars over the back and a pale muzzle, as blushes for figures.clay.shade."""
    turn = item.rotation_euler.to_matrix()
    base = Vector(item["origin"])
    marks = []
    for bar in range(8):
        x = -0.085 + bar * 0.028
        for step in range(7):
            a = math.radians(-75 + step * 27)
            marks.append((base + turn @ Vector((x + 0.006 * math.sin(step * 1.9 + bar), -0.07 * math.cos(a), 0.067 * math.sin(a) + 0.004)), 0.0165, (0.5, 0.34, 0.26), 0.8, "cat"))
    for bar in (-0.014, 0.0, 0.014):
        for step in range(4):
            marks.append((base + turn @ Vector((-0.142 + bar, -0.08 + step * 0.01, 0.079 + step * 0.007)), 0.0085, (0.5, 0.34, 0.26), 0.85, "cat"))
    for side in (-1, 1):
        marks.append((base + turn @ Vector((-0.142 + side * 0.012, -0.094, 0.036)), 0.024, (1.3, 1.55, 2.0), 0.9, "cat"))
    return marks


def soup(hand, at, turn):
    """A blue bowl, too full, with the spoon in it. Fish, potatoes, dill."""
    part = kit.Part("Soup")
    part.lathe([(0, -0.045), (0.034, -0.045), (0.038, -0.038), (0.062, -0.018), (0.078, 0.012), (0.082, 0.026), (0.077, 0.026), (0.07, 0.01), (0.05, -0.012)], (0, 0, 0), "enamel_blue", 28)
    part.lathe([(0, 0.0135), (0.04, 0.013), (0.0735, 0.0125)][::-1], (0, 0, 0), "broth", 24)
    for index in range(7):
        a = index * 2.4
        reach = 0.014 + 0.007 * index
        name = "crockery" if index % 2 else "crust"
        part.box((0.021, 0.018, 0.014), (math.cos(a) * reach, math.sin(a) * reach, 0.014), name, 0.004, (8 * index, 14, 40 * index), 2)
    for index in range(16):
        a = index * 1.9
        reach = 0.012 + 0.0036 * index
        part.box((0.006, 0.0014, 0.0014), (math.cos(a) * reach, math.sin(a) * reach, 0.0175), "leaf", 0, (0, 0, 57 * index), 1)
    part.tube([(0.02, -0.01, 0.012), (0.055, -0.018, 0.034), (0.108, -0.03, 0.068)], 0.0034, "steel", 7)
    return give(part, hand, at, turn)


def gauge(hand, at, turn):
    """A caliper with a clock on it. It has never been wrong and it is a little lonely."""
    part = kit.Part("Gauge")
    part.box((0.2, 0.006, 0.018), (0, 0, 0), "steel", 0.001, segments=1)
    part.prism([(-0.1, 0.009), (-0.084, 0.009), (-0.084, -0.03), (-0.1, -0.052)], 0.006, (0, 0, 0), "steel")
    part.prism([(-0.052, 0.012), (-0.02, 0.012), (-0.02, -0.02), (-0.036, -0.03), (-0.036, -0.05), (-0.052, -0.03)], 0.008, (0, 0, 0), "steel")
    part.lathe([(0, 0.0), (0.021, 0.0), (0.024, 0.004), (0.022, 0.009), (0.018, 0.009)], (-0.03, -0.004, 0.004), "brass", 22, (90, 0, 0))
    part.lathe([(0, 0.0072), (0.019, 0.0072)][::-1], (-0.03, -0.004, 0.004), "enamel", 22, (90, 0, 0))
    part.box((0.0018, 0.001, 0.016), (-0.026, -0.0122, 0.01), "paint_red", 0, (0, 28, 0), 1)
    for index in range(17):
        part.box((0.0008, 0.001, 0.007 if index % 4 else 0.011), (0.006 + index * 0.0053, -0.0034, 0.004), "ink", 0, segments=1)
    return give(part, hand, at, turn)


def trumpet(hand, at, turn):
    """An ear trumpet, brass, dented on the side that has met Torvald."""
    part = kit.Part("Trumpet")
    part.lathe([(0.004, 0.0), (0.0075, 0.0), (0.009, 0.01), (0.009, 0.05), (0.0125, 0.09), (0.021, 0.13), (0.037, 0.165), (0.06, 0.188), (0.066, 0.192), (0.062, 0.189), (0.036, 0.168), (0.018, 0.13)], (0, 0, -0.05), "brass", 26)
    for along in (0.012, 0.055, 0.1):
        part.lathe([(0.009, -0.003), (0.0145 if along < 0.09 else 0.0175, 0), (0.009, 0.003)], (0, 0, -0.05 + along), "dark_oak", 18)
    part.lathe([(0.0, -0.012), (0.0095, -0.01), (0.011, -0.003), (0.0075, 0.002)], (0, 0, -0.05), "ink", 14)
    return give(part, hand, at, turn)
