"""Marta the baker, and Pim and Tove, nine years old."""

import math

from mathutils import Vector

import kit
from figures import props
from figures.arms import arm
from figures.body import bust, finish, legs, person, scarf
from figures.clay import ball, bow, limb, lock, shade
from figures.cloth import Garment, collar, drape, roll
from figures.face import Head, Look
from figures.hair import brows
from figures.styles import braids, bun_and_band, spikes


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
    look = Look(wide=0.096, high=0.098, jaw=0.068, cheek=0.036, cheek_at=(0.043, -0.055, -0.028), chin=0.018, nose=0.0128, nose_wide=0.008, nose_out=0.0135, nose_tip=-0.024, eye=0.0245, open_up=0.0138, open_low=0.0112, eye_wide=0.021, mouth=0.0255, age=0.55, rest_smile=0.4)
    head = Head(root, (0, -0.03, tall + 0.185), 1.12, "skin_rosy", (0, -0.012, tall), look, "lip_rose", "iris_brown", 0.056)
    brows(head, "hair_grey", 0.0046, 0.0165, 0.0, 0.004)
    # Combed back into a bun, held by a red kerchief with a knot above the forehead.
    bun_and_band(head, "hair_grey")
    band = []
    for index in range(15):
        a, b = (math.radians(-105 + 210 * k / 15) for k in (index, index + 1))
        place = lambda r: (math.sin(r) * 0.101, 0.012 - math.cos(r) * 0.108, 0.093 - 0.03 * abs(math.sin(r)) ** 2)  # noqa: E731
        band.append(limb(place(a), place(b), 0.0165, 0.0165))
    band += [ball((0, -0.105, 0.105), (0.019, 0.015, 0.017))]
    band += lock(bow((0.008, -0.106, 0.11), (0.03, -0.112, 0.136), (0.055, -0.1, 0.139)), 0.012, 0.007) + lock(bow((-0.008, -0.106, 0.11), (-0.026, -0.112, 0.14), (-0.05, -0.1, 0.15)), 0.012, 0.007)
    head.clay("Kerchief", band, "cloth_red")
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
        part.sheet(jumper.rows(v0, v1, 180, 540, 0.0, 0.001), "knit_cream" if index % 2 else "knit_red")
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
    head = Head(root, (0, -0.012, tall + 0.165), 1.05, "skin_fair", (0, 0, tall), child_look(eye_tilt=0.0, ear=1.15, ear_out=14), "lip_rose", "iris_green", 0.038)
    brows(head, "hair_copper", 0.0042, 0.0155, 0.003, 0.0045, -0.0012, 0.0012)
    spikes(head, "hair_copper")
    freckles(head)
    cuff = [(0.012, "knit_red", 0.03)]
    arm("ArmHold", root, (0.132, -0.004, tall - 0.045), (0.12, -0.2, tall - 0.2), (0.7, 0.3, -1), 0.17, (0.046, 0.042, 0.034), "knit_red", "skin_fair", {"ahead": (-0.8, -0.35, 0.3), "palm": (-0.1, 0.8, 0.3), "thumb": 1, "curl": 0.5, "size": 0.8}, cuff=cuff, seed=1)
    free = arm("ArmFree", root, (-0.132, -0.004, tall - 0.045), (-0.215, -0.185, tall - 0.1), (-0.8, 0.2, -1), 0.17, (0.046, 0.042, 0.034), "knit_red", "skin_fair", {"ahead": (0.35, -0.75, 0.4), "palm": (0.7, 0.3, 0.1), "thumb": 1, "curl": 0.95, "size": 0.8}, cuff=cuff, seed=3)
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
    # Down the inside again, so that its edge is shut.
    hood += [[(x * 0.86, y * 0.86, z + 0.004) for x, y, z in row] for row in hood[::-1]]
    part.sheet([row[::-1] for row in hood], "oilskin")
    finish(part, root)
    legs(root, 0.5, "cloth_navy", 0.068, 0.066, 0.86)
    head = Head(root, (0, -0.012, tall + 0.17), 1.05, "skin_fair", (0, 0, tall), child_look(lash=0.0016, eye_tilt=0.0025, jaw=0.054), "lip_rose", "iris_green", 0.036)
    brows(head, "hair_copper", 0.0034, 0.015, 0.002, 0.005)
    braids(head, "hair_copper")
    bands = kit.Part("Ribbons")
    for side in (-1, 1):
        roll(bands, "cloth_red", (side * 0.13, -0.034, -0.25), (0.0085, 0.0085), 0.005)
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


def child_look(**more):
    """Round, big eyes, hardly a nose."""
    measures = dict(wide=0.094, high=0.098, jaw=0.057, jaw_low=-0.034, chin=0.013, chin_at=(-0.061, -0.072), cheek=0.032, cheek_at=(0.043, -0.055, -0.026), nose=0.0092, nose_wide=0.0055, nose_out=0.0095, nose_tip=-0.0235, bridge=0.0045, brow_bone=0.0, eye=0.029, eye_at=(0.0395, -0.002), open_up=0.0182, open_low=0.0145, eye_wide=0.0238, mouth=0.0205, mouth_at=-0.0505, lip_up=0.0038, lip_low=0.005, lip_out=0.0028, rest_smile=0.25)
    return Look(**{**measures, **more})


def freckles(head):
    for index in range(16):
        side = 1 if index % 2 else -1
        x = side * (0.017 + 0.0045 * (index // 2))
        z = -0.024 - 0.0085 * math.sin(index * 2.1)
        head.blushes.append((head.spot(head.before(x, z)), 0.0072, (0.7, 0.4, 0.28), 0.8))
