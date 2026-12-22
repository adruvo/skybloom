"""Marta the baker, and Pim and Tove, nine years old."""

import math

from mathutils import Vector

import kit
from figures import props
from figures.arms import arm
from figures.body import bust, finish, legs, person, scarf
from figures.clay import ball, bow, clay, limb, lock, shade
from figures.cloth import Garment, collar, drape, roll
from figures.face import Head


def marta():
    """Short, round and warm: rolled sleeves, a floury apron, a loaf in the crook of her arm."""
    root = person("marta")
    tall = 1.25
    dress = Garment([(0.09, 0.32, 0.29, 0.02, 2.0), (0.4, 0.3, 0.27, 0.015, 2.0), (0.68, 0.285, 0.25, 0.0, 2.1), (0.84, 0.255, 0.215, -0.01, 2.2), (tall - 0.27, 0.25, 0.205, -0.025, 2.2)] + bust(tall, 0.25, 0.185, 0.012, 0.068), drape(0.016, 1.0, 0.1, 1.0))
    part = kit.Part("Dress")
    dress.lay(part, "cloth_rust")
    collar(part, "cloth_cream", (0, -0.012, tall + 0.03), (0.07, 0.068), 0.026, 0.03, 9, 0.012, 0.034)
    for index in range(3):
        dress.button(part, 0, tall - 0.028 - index * 0.032, "cloth_cream", 0.009)
    finish(part, root)
    apron = kit.Part("Apron")
    waist = 0.9
    dress.lay(apron, "cloth_cream", 0.2, waist, lambda z: -74 - (waist - z) * 14, lambda z: 74 + (waist - z) * 14, lambda a, z: 0.007 + 0.006 * (waist - z) * math.sin(math.radians(a * 7)), 0.008)
    dress.lay(apron, "cloth_cream", waist - 0.02, tall - 0.095, lambda z: -dress.angle_of(0.135, z), lambda z: dress.angle_of(0.135, z), 0.007, 0.008)
    dress.lay(apron, "cloth_cream", waist - 0.035, waist + 0.012, lift=0.014)
    for side in (-1, 1):
        dress.lay(apron, "cloth_cream", tall - 0.115, tall + 0.02, lambda z, s=side: s * 38 - 9, lambda z, s=side: s * 38 + 9, 0.011, 0.008)
    dress.pocket(apron, "cloth_cream", 0.0, 0.8, 0.2, 0.14, 0.0, 0.016)
    finish(apron, root)
    at = (0, -0.03, tall + 0.185)
    head = Head(root, at, 1.12, "skin_rosy", (0, -0.012, tall), 0.095, 0.104, 0.0215, 0.012, 0.043, 0.056, 0.92, 0.5)
    head.eyes("iris_brown", "hair_grey", 0.019, 0.038, 0.012, 0.08, 0.0075, -0.002)
    head.mouth("lip_rose", -0.056, 0.032, 0.0985)
    # Hair combed back into a bun, held by a red kerchief with a knot above the forehead.
    hair = [ball((0, 0.035, 0.05), (0.098, 0.1, 0.09))]
    for index in range(13):
        a = math.radians(-96 + index * 16)
        hair += lock(bow((math.sin(a) * 0.088, -0.02 - math.cos(a) * 0.066, 0.08 - abs(math.sin(a)) * 0.066), (math.sin(a) * 0.092, 0.03, 0.125 - abs(math.sin(a)) * 0.06), (0, 0.095, 0.135)), 0.0155, 0.012)
    hair.append(ball((0, 0.112, 0.152), (0.05, 0.038, 0.047)))
    for index in range(9):
        a = 2 * math.pi * index / 9
        hair += lock(bow((math.cos(a) * 0.045, 0.1 + math.sin(a) * 0.02, 0.15 + math.sin(a) * 0.036), (math.cos(a + 0.7) * 0.05, 0.125, 0.152 + math.sin(a + 0.7) * 0.042), (math.cos(a + 1.5) * 0.016, 0.145, 0.153 + math.sin(a + 1.5) * 0.016)), 0.018, 0.012)
    head.clay("Hair", hair, "hair_grey", 2)
    band = []
    for index in range(15):
        a, b = (math.radians(-105 + 210 * k / 15) for k in (index, index + 1))
        place = lambda r: (math.sin(r) * 0.101, 0.012 - math.cos(r) * 0.108, 0.093 - 0.03 * abs(math.sin(r)) ** 2)  # noqa: E731
        band.append(limb(place(a), place(b), 0.0165, 0.0165))
    band += [ball((0, -0.105, 0.105), (0.019, 0.015, 0.017))]
    band += lock(bow((0.008, -0.106, 0.11), (0.03, -0.112, 0.136), (0.055, -0.1, 0.139)), 0.012, 0.007) + lock(bow((-0.008, -0.106, 0.11), (-0.026, -0.112, 0.14), (-0.05, -0.1, 0.15)), 0.012, 0.007)
    head.clay("Kerchief", band, "cloth_red", 2)
    hold = arm("ArmHold", root, (0.205, -0.01, tall - 0.055), (0.05, -0.29, tall - 0.215), (0.8, 0.3, -1), 0.235, (0.066, 0.06, 0.056), "cloth_rust", "skin_rosy", {"ahead": (-0.95, -0.3, 0.12), "palm": (0, 0.75, 0.55), "thumb": -1, "curl": 0.3}, True, seed=2)
    bread = props.loaf(hold, (0.12, -0.235, tall - 0.125), (62, 0, 20))
    arm("ArmFree", root, (-0.205, -0.01, tall - 0.055), (-0.2, -0.27, tall - 0.2), (-0.8, 0.3, -1), 0.235, (0.066, 0.06, 0.056), "cloth_rust", "skin_rosy", {"ahead": (0.25, -0.7, 0.55), "palm": (0.75, 0.1, 0.5), "thumb": 1, "curl": 0.28}, True, seed=4)
    shade(root, head.blushes + props.flour(bread))


def pim():
    """Striped jumper, dungarees, hair that was combed once. Waves the starting flag."""
    root = person("Pim")
    tall = 0.96
    rings = [(0.44, 0.158, 0.13, 0, 2.2), (0.56, 0.16, 0.135, -0.004, 2.2), (0.7, 0.152, 0.128, -0.008, 2.2)] + bust(tall, 0.165, 0.118, 0.004, 0.05)
    jumper = Garment(rings, drape(0.006, 7.0, 0.4, 1.0))
    part = kit.Part("Jumper")
    bands = 13
    low, high = jumper.along(0.6), len(rings) - 1.0
    for index in range(bands):
        v0, v1 = (low + (high - low) * k / bands for k in (index, index + 1))
        part.sheet(jumper.rows(v0, v1, 180, 540, 0.0, 0.001), "cloth_cream" if index % 2 else "cloth_red")
    finish(part, root)
    overalls = kit.Part("Dungarees")
    jumper.lay(overalls, "cloth_denim", 0.44, 0.72, lift=0.008)
    jumper.lay(overalls, "cloth_denim", 0.7, 0.87, lambda z: -jumper.angle_of(0.085, z), lambda z: jumper.angle_of(0.085, z), 0.009, 0.008)
    jumper.pocket(overalls, "cloth_denim", 0.0, 0.835, 0.088, 0.075, 0.0, 0.014)
    for side in (-1, 1):
        jumper.lay(overalls, "cloth_denim", 0.84, tall + 0.022, lambda z, s=side: s * 34 - 8, lambda z, s=side: s * 34 + 8, 0.012, 0.006)
        jumper.button(overalls, side * jumper.angle_of(0.066, 0.855), 0.855, "brass", 0.012, 0.018)
    finish(overalls, root)
    legs(root, 0.5, "cloth_denim", 0.07, 0.075, 0.82)
    scarf(root, "cloth_mustard", tall, (0.063, 0.06), 0.023, (-0.045, -0.105, 0.17), 1.0)
    head = Head(root, (0, -0.012, tall + 0.165), 1.05, "skin_fair", (0, 0, tall), 0.096, 0.1, 0.0135, 0.0, 0.039, 0.038, 0.9)
    head.eyes("iris_green", "hair_copper", 0.0225, 0.04, 0.002, 0.079, 0.0055, 0.002)
    head.mouth("lip_rose", -0.054, 0.03, 0.0955, 0.8)
    hair = [ball((0, 0.022, 0.05), (0.101, 0.106, 0.09))]
    for ring, (count, up, out, long) in enumerate(((13, 0.055, 0.092, 0.05), (10, 0.105, 0.07, 0.056), (6, 0.135, 0.035, 0.05))):
        for index in range(count):
            a = 2 * math.pi * (index + ring * 0.5) / count
            sway = 0.45 * math.sin(index * 2.7 + ring)
            start = Vector((math.sin(a) * out, 0.02 - math.cos(a) * out * 1.05, up))
            way = Vector((math.sin(a + sway), -math.cos(a + sway), (0.2, 0.55, 1.2)[ring]))
            if ring == 0 and math.cos(a) > 0.2:
                way = Vector((math.sin(a + sway) * 0.7, -0.55, -0.35))
                start.z = 0.088
            hair += lock(bow(start - way * 0.02, start + way * long * 0.5, start + way * long + Vector((0, 0, -0.008))), 0.021, 0.0055)
    head.clay("Hair", hair, "hair_copper", 1)
    freckles(head)
    cuff = [(0.012, "cloth_red", 0.03)]
    arm("ArmHold", root, (0.132, -0.004, tall - 0.045), (0.12, -0.2, tall - 0.2), (0.7, 0.3, -1), 0.17, (0.046, 0.042, 0.034), "cloth_red", "skin_fair", {"ahead": (-0.8, -0.35, 0.3), "palm": (-0.1, 0.8, 0.3), "thumb": 1, "curl": 0.5, "size": 0.8}, cuff=cuff, seed=1)
    free = arm("ArmFree", root, (-0.132, -0.004, tall - 0.045), (-0.215, -0.185, tall - 0.1), (-0.8, 0.2, -1), 0.17, (0.046, 0.042, 0.034), "cloth_red", "skin_fair", {"ahead": (0.35, -0.75, 0.4), "palm": (0.7, 0.3, 0.1), "thumb": 1, "curl": 0.95, "size": 0.8}, cuff=cuff, seed=3)
    props.flag(free, (-0.182, -0.245, tall - 0.075), (8, -14, 0))
    shade(root, head.blushes)
    return root


def tove():
    """A yellow oilskin a size too big, two braids, and the boat she built herself."""
    root = person("Tove")
    tall = 0.99
    coat = Garment([(0.36, 0.222, 0.2, 0.0, 2.1), (0.5, 0.205, 0.178, 0, 2.1), (0.7, 0.182, 0.152, -0.005, 2.2)] + bust(tall, 0.176, 0.13, 0.004, 0.056), drape(0.013, 4.0, 0.36, 1.02, 0.8))
    part = kit.Part("Oilskin")
    coat.lay(part, "oilskin")
    coat.lay(part, "oilskin", 0.38, tall - 0.01, lambda z: -coat.angle_of(0.03, z), lambda z: coat.angle_of(0.022, z), 0.007, 0.009)
    for index in range(4):
        z = tall - 0.06 - index * 0.105
        coat.lay(part, "leather", z - 0.007, z + 0.007, lambda h: -coat.angle_of(0.036, h), lambda h: coat.angle_of(0.036, h), 0.013, 0.005)
        coat.button(part, 0, z, "brass", 0.011, 0.018)
    for side in (-1, 1):
        coat.pocket(part, "oilskin", side * 0.1, 0.66, 0.095, 0.1, 0.035)
    collar(part, "oilskin", (0, -0.004, tall + 0.02), (0.063, 0.06), 0.034, 0.03, 10, 0.02, 0.036)
    # The hood lies on her back.
    hood = []
    for r in range(9):
        up = r / 8
        hood.append([(math.sin(a) * (0.12 - 0.035 * up), 0.03 + math.cos(a) * (0.085 - 0.03 * up) * (1 if math.cos(a) > 0 else 0.4), tall - 0.075 + 0.125 * up - 0.03 * math.cos(a)) for a in (math.radians(-115 + 230 * c / 22) for c in range(23))])
    part.sheet([row[::-1] for row in hood], "oilskin")
    part.sheet([[(x * 0.86, y * 0.86, z + 0.004) for x, y, z in row] for row in hood], "oilskin")
    finish(part, root)
    legs(root, 0.5, "cloth_navy", 0.068, 0.066, 0.86)
    head = Head(root, (0, -0.012, tall + 0.17), 1.05, "skin_fair", (0, 0, tall), 0.094, 0.1, 0.013, 0.0, 0.037, 0.036, 0.88)
    head.eyes("iris_green", "hair_copper", 0.0225, 0.0395, 0.002, 0.078, 0.005, 0.0, 0.0021)
    head.mouth("lip_rose", -0.054, 0.028, 0.0935, 0.85)
    hair = [ball((0, 0.034, 0.044), (0.092, 0.094, 0.078))]
    for side in (-1, 1):
        for index in range(7):
            t = index / 6
            start = (side * 0.003, -0.082 + 0.15 * t, 0.104 + 0.036 * math.sin(math.pi * (t * 0.8 + 0.2)))
            hair += lock(bow(start, (side * 0.077, -0.07 + 0.12 * t, 0.084 - 0.004 * t), (side * 0.099, 0.002 + 0.045 * t, 0.012 - 0.03 * t)), 0.0128, 0.0105)
        for index in range(5):
            t = index / 4
            start = (side * (0.008 + 0.05 * t), -0.075 + 0.012 * t, 0.112 - 0.008 * t)
            hair += lock(bow(start, (side * (0.012 + 0.066 * t), -0.106 + 0.02 * t, 0.088), (side * (0.014 + 0.074 * t), -0.1035 + 0.034 * t, 0.055 - 0.014 * t)), 0.0135, 0.0065)
        for index in range(9):
            for half in (0, 1):
                bend_out = 0.011 * (1 if (index + half) % 2 else -1)
                z = -0.02 - index * 0.024 - half * 0.01
                hair.append(ball((side * (0.113 + 0.0035 * index) + bend_out, 0.016 - 0.0065 * index, z), (0.0165, 0.017, 0.019), (0, bend_out * 2600, 0)))
        end = (side * 0.148, -0.045, -0.245)
        hair += lock([end, (end[0] + side * 0.004, end[1] - 0.004, end[2] - 0.045)], 0.013, 0.005)
    head.clay("Hair", hair, "hair_copper", 1)
    bands = kit.Part("Ribbons")
    for side in (-1, 1):
        roll(bands, "cloth_red", (side * 0.147, -0.043, -0.236), (0.011, 0.011), 0.0055)
    head.part(bands)
    freckles(head)
    hold = arm("ArmHold", root, (0.14, -0.004, tall - 0.045), (0.055, -0.205, tall - 0.175), (0.8, 0.2, -1), 0.17, (0.052, 0.048, 0.043), "oilskin", "skin_fair", {"ahead": (-0.85, -0.45, 0.1), "palm": (0, 0.1, 1), "thumb": -1, "curl": 0.3, "size": 0.8}, seed=6)
    props.boat(hold, (0.0, -0.235, tall - 0.115), (0, -4, 14))
    arm("ArmFree", root, (-0.14, -0.004, tall - 0.045), (-0.12, -0.215, tall - 0.165), (-0.8, 0.2, -1), 0.17, (0.052, 0.048, 0.043), "oilskin", "skin_fair", {"ahead": (0.7, -0.5, 0.3), "palm": (0.3, 0.2, 0.8), "thumb": 1, "curl": 0.25, "size": 0.8}, seed=8)
    shade(root, head.blushes)
    return root


def twins():
    root = person("twins")
    for one, x in ((pim(), -0.23), (tove(), 0.215)):
        one.location.x = x
        one.parent = root


def freckles(head):
    for index in range(16):
        side = 1 if index % 2 else -1
        x = side * (0.016 + 0.0042 * (index // 2))
        z = -0.014 - 0.011 * math.sin(index * 2.1)
        head.blushes.append((head.spot((x, -0.092 + abs(x) * 0.28, z)), 0.0095, (0.72, 0.42, 0.3), 0.75))
