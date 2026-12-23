"""Edvin the fisherman, Ada the teacher, Anselm the clockmaker, Ines the ferry captain."""

import math

from mathutils import Vector

import kit
from figures import props
from figures.arms import arm
from figures.body import bust, finish, legs, person
from figures.clay import shade
from figures.cloth import Garment, collar, drape, lapel, roll
from figures.face import Head, Look
from figures.hair import brows
from figures.styles import bob, curls, sea_beard, tufts


def edvin():
    """Broad as a door: pea coat, thick roll neck, a beard that has seen weather, a lantern."""
    root = person("edvin")
    tall = 1.43
    coat = Garment([(0.56, 0.262, 0.2, 0, 2.3), (0.75, 0.265, 0.205, 0, 2.3), (0.98, 0.272, 0.21, -0.01, 2.4), (tall - 0.25, 0.288, 0.212, -0.018, 2.5)] + bust(tall, 0.292, 0.2, 0.02, 0.082), drape(0.013, 2.0, 0.5, 1.4, 0.8))
    jumper = Garment([(1.0, 0.235, 0.17, -0.01, 2.4)] + bust(tall, 0.255, 0.178, 0.02, 0.079))
    knit = kit.Part("Jumper")
    ribs = lambda a, z: 0.0045 * abs(math.sin(math.radians(a * 20)))  # noqa: E731
    jumper.lay(knit, "cloth_wool", tall - 0.33, None, -60, 60, ribs, 0.004, 1.6)
    roll(knit, "cloth_wool", (0, -0.02, tall + 0.022), (0.077, 0.075), 0.027, 0.006, 2, 3.0)
    finish(knit, root)
    part = kit.Part("Coat")
    top = tall - 0.24
    opening = lambda z: 0.0 if z < top else coat.angle_of(0.085 * min((z - top) / 0.2, 1.0) + 0.001, min(z, tall - 0.02))  # noqa: E731
    coat.lay(part, "cloth_navy", None, None, opening, lambda z: 360 - opening(z), 0, 0.014)
    # Double breasted: the left front lies over the right one.
    coat.lay(part, "cloth_navy", 0.58, top + 0.02, lambda z: -coat.angle_of(0.1, z), 4, 0.01, 0.012)
    for side in (-1, 1):
        lapel(coat, part, "cloth_navy", side, top - 0.015, tall + 0.012, opening, 34)
        coat.pocket(part, "cloth_navy", side * 0.17, 0.92, 0.13, 0.02, 0.05)
        for row in range(3):
            z = top - 0.045 - row * 0.12
            coat.button(part, side * coat.angle_of(0.077, z), z, "brass", 0.0165, 0.014)
    collar(part, "cloth_navy", (0, -0.018, tall + 0.022), (0.1, 0.098), 0.05, 0.055, 42, 0.03, 0.05)
    finish(part, root)
    legs(root, 0.72, "cloth_grey", 0.11, 0.105, 1.15)
    look = Look(wide=0.093, high=0.104, jaw=0.074, jaw_low=-0.044, chin=0.024, chin_at=(-0.07, -0.088), cheek=0.032, nose=0.0158, nose_wide=0.0105, nose_out=0.021, nose_tip=-0.024, bridge=0.0085, brow_bone=0.007, eye=0.0222, eye_at=(0.0365, 0.002), open_up=0.0112, open_low=0.0092, eye_wide=0.0195, eye_tilt=-0.001, mouth=0.025, mouth_at=-0.06, lip_up=0.0036, lip_low=0.0055, age=0.75)
    head = Head(root, (0, -0.035, tall + 0.2), 1.12, "skin_tan", (0, -0.02, tall), look, "lip_dark", "iris_blue", 0.064)
    brows(head, "hair_white", 0.0066, 0.0185, 0.0005, 0.002, -0.001, 0.0025)
    sea_beard(head, "hair_white")
    cap = kit.Part("Cap")
    crown = Garment([(0.06, 0.102, 0.114, 0.014, 2.0), (0.1, 0.106, 0.118, 0.016, 2.0), (0.145, 0.084, 0.094, 0.022, 2.0), (0.172, 0.045, 0.05, 0.028, 2.0), (0.18, 0.004, 0.004, 0.03, 2.0)])
    crown.lay(cap, "cloth_rust", lift=lambda a, z: 0.0022 * math.sin(math.radians(a * 34)), thick=0.004, grain=2.0)
    crown.lay(cap, "cloth_rust", 0.062, 0.1, lift=lambda a, z: 0.009 + 0.0025 * math.sin(math.radians(a * 34)), thick=0.01, grain=2.0)
    head.part(cap)
    cuff = [(0.02, "cloth_navy", 0.055)]
    arm("ArmFree", root, (-0.245, -0.02, tall - 0.06), (-0.225, -0.27, tall - 0.27), (-0.7, 0.4, -1), 0.265, (0.078, 0.068, 0.053), "cloth_navy", "skin_tan", {"ahead": (0.45, -0.75, 0.15), "palm": (0.5, 0.1, -0.7), "thumb": 1, "curl": 0.35, "size": 1.18}, cuff=cuff, seed=3)
    hold = arm("ArmHold", root, (0.245, -0.02, tall - 0.06), (0.265, -0.285, tall - 0.06), (0.8, 0.3, -1), 0.265, (0.078, 0.068, 0.053), "cloth_navy", "skin_tan", {"ahead": (-0.35, -0.8, 0.12), "palm": (-0.2, 0.1, -1), "thumb": -1, "curl": 0.86, "size": 1.18}, cuff=cuff, seed=9)
    props.lantern(hold, (0.225, -0.385, tall - 0.068))
    shade(root, head.blushes)


def ada():
    """Upright and slim, a great cloud of hair, round glasses, books held to the heart."""
    root = person("ada")
    tall = 1.36
    dress = Garment([(0.22, 0.29, 0.26, 0.01, 2.0), (0.5, 0.255, 0.225, 0.008, 2.0), (0.8, 0.205, 0.17, 0.0, 2.1), (0.98, 0.16, 0.122, -0.002, 2.1), (tall - 0.27, 0.17, 0.13, -0.008, 2.2)] + bust(tall, 0.192, 0.137, 0.004, 0.052), drape(0.02, 6.0, 0.2, 0.98))
    part = kit.Part("Dress")
    dress.lay(part, "cloth_plum")
    dress.lay(part, "leather", 0.955, 0.995, lift=0.008, thick=0.008)
    dress.lay(part, "brass", 0.957, 0.993, -9, 9, 0.013, 0.006)
    dress.lay(part, "cloth_plum", 1.0, tall + 0.01, -5, 5, 0.004, 0.005)
    for index in range(5):
        dress.button(part, 0, tall - 0.02 - index * 0.058, "cloth_cream", 0.0085, 0.008)
    collar(part, "cloth_cream", (0, -0.004, tall + 0.024), (0.055, 0.053), 0.034, 0.034, 7, 0.022, 0.034)
    finish(part, root)
    shawl = kit.Part("Cardigan")
    wool = lambda a, z: 0.012 + 0.0018 * math.sin(math.radians(a * 52))  # noqa: E731
    front = lambda z: dress.angle_of(0.085 + 0.05 * max(tall - 0.05 - z, 0), min(z, tall - 0.02))  # noqa: E731
    dress.lay(shawl, "cloth_mustard", 0.78, tall + 0.034, front, lambda z: 360 - front(z), wool, 0.012, 1.6)
    finish(shawl, root)
    legs(root, 0.5, "cloth_navy", 0.07, 0.06, 0.95)
    look = Look(wide=0.087, high=0.104, jaw=0.054, chin=0.0145, chin_at=(-0.067, -0.083), cheek=0.0275, cheek_at=(0.043, -0.056, -0.02), nose=0.0112, nose_wide=0.009, nose_out=0.0125, bridge=0.0055, eye=0.0265, eye_at=(0.038, 0.0), open_up=0.0158, open_low=0.0118, eye_wide=0.0228, eye_tilt=0.003, mouth=0.0245, lip_up=0.0066, lip_low=0.0082, lip_out=0.0052, lash=0.0018, rest_smile=0.2)
    head = Head(root, (0, -0.012, tall + 0.205), 1.1, "skin_deep", (0, -0.002, tall), look, "lip_plum", "iris_brown", 0.041)
    brows(head, "hair_black", 0.0036, 0.0175, 0.003, 0.0055)
    curls(head, "hair_black")
    glasses = kit.Part("Glasses")
    for side in (-1, 1):
        rim = [(side * 0.0405 + math.cos(a) * 0.0315, -0.116 + 0.36 * (side * 0.0405 + math.cos(a) * 0.0315) ** 2 / 0.06, -0.001 + math.sin(a) * 0.0295) for a in (2 * math.pi * s / 28 for s in range(29))]
        glasses.tube(rim, 0.0025, "brass", 7)
        glasses.tube([(side * 0.0715, -0.085, 0.004), (side * 0.092, -0.03, 0.008), (side * 0.095, 0.012, 0.008)], 0.0021, "brass", 6)
    glasses.tube([(-0.0098, -0.1155, 0.004), (0, -0.1185, 0.0075), (0.0098, -0.1155, 0.004)], 0.0025, "brass", 6)
    head.part(glasses)
    drops = kit.Part("Earrings")
    for side in (-1, 1):
        drops.lathe([(0, -0.012), (0.0055, -0.008), (0.0045, 0.0), (0, 0.004)], (side * 0.095, 0.004, -0.052), "brass", 12)
    head.part(drops)
    cuff = [(0.006, "cloth_mustard", 0.035)]
    hold = arm("ArmHold", root, (0.158, -0.004, tall - 0.052), (0.02, -0.225, tall - 0.265), (0.8, 0.3, -1), 0.235, (0.06, 0.05, 0.042), "cloth_mustard", "skin_deep", {"ahead": (-0.9, -0.1, 0.25), "palm": (0, 1, 0.1), "thumb": 1, "curl": 0.28, "size": 0.95}, cuff=cuff, seed=4)
    props.books(hold, (0.055, -0.185, tall - 0.215), (-6, 0, 6))
    arm("ArmFree", root, (-0.158, -0.004, tall - 0.052), (-0.2, -0.2, tall - 0.24), (-0.8, 0.3, -1), 0.235, (0.06, 0.05, 0.042), "cloth_mustard", "skin_deep", {"ahead": (0.15, -0.55, 0.8), "palm": (0.85, -0.1, 0.3), "thumb": -1, "curl": 0.22, "size": 0.95}, cuff=cuff, seed=7)
    shade(root, head.blushes)


def anselm():
    """Bent over small things for sixty years: tweed a size too wide, a watch in his hand."""
    root = person("anselm")
    tall = 1.33
    bend = 0.055
    rings = [(0.58, 0.195, 0.155, 0.012, 2.2), (0.8, 0.192, 0.152, 0.008, 2.2), (tall - 0.27, 0.196, 0.15, -0.012, 2.3)] + bust(tall, 0.205, 0.142, bend, 0.062)
    jacket = Garment(rings, drape(0.012, 9.0, 0.5, 1.25, 0.9))
    under = Garment([(z, w * 0.93, d * 0.95, y, *more) for z, w, d, y, *more in rings])
    shirt = kit.Part("Shirt")
    under.lay(shirt, "cloth_white", tall - 0.25, None, -52, 52, 0.0, 0.004)
    collar(shirt, "cloth_white", (0, -bend, tall + 0.026), (0.053, 0.052), 0.036, 0.03, 8, 0.024, 0.024)
    finish(shirt, root)
    vest = kit.Part("Vest")
    opening = lambda z: max(under.angle_of(0.075 * min(max((z - tall + 0.2) / 0.17, 0.0), 1.0) + 0.001, min(z, tall - 0.02)), 0.0)  # noqa: E731
    for side in (-1, 1):
        inner, outer = (opening, 66) if side > 0 else (lambda z: -66, lambda z: -opening(z))
        under.lay(vest, "cloth_mustard", 0.74, tall - 0.012, inner, outer, 0.006, 0.006)
    for index in range(4):
        under.button(vest, 0, tall - 0.225 - index * 0.068, "leather", 0.009, 0.011)
    chain = [under.at(a, tall - 0.33 - 0.035 * math.sin(math.pi * (a + 24) / 24), 0.014) for a in range(-24, 1, 2)]
    vest.tube(chain, 0.0024, "brass", 6)
    finish(vest, root)
    part = kit.Part("Jacket")
    gap = lambda z: jacket.angle_of(0.055 + 0.055 * min(max((tall - z) / 0.5, 0), 1), min(z, tall - 0.02))  # noqa: E731
    jacket.lay(part, "tweed", None, None, gap, lambda z: 360 - gap(z), 0.004, 0.014)
    for side in (-1, 1):
        lapel(jacket, part, "tweed", side, tall - 0.3, tall + 0.012, gap, 26)
        jacket.pocket(part, "tweed", side * 0.145, 0.86, 0.105, 0.11, 0.04, 0.011)
    jacket.pocket(part, "tweed", 0.125, tall - 0.125, 0.075, 0.012)
    jacket.lay(part, "cloth_red", tall - 0.128, tall - 0.098, lambda z: jacket.angle_of(0.107, z), lambda z: jacket.angle_of(0.142, z), lambda a, z: 0.005 + 0.003 * math.sin(a * 0.9), 0.006)
    collar(part, "tweed", (0, -bend * 0.9, tall + 0.014), (0.074, 0.072), 0.04, 0.045, 34, 0.014, 0.036)
    finish(part, root)
    tie = kit.Part("Tie")
    for side in (-1, 1):
        wing = []
        for r in range(7):
            t = r / 6
            half = 0.006 + 0.014 * math.sin(math.pi * min(t * 0.72 + 0.02, 1)) ** 0.8
            wing.append([(side * (0.004 + 0.044 * t), -bend - 0.088 - 0.008 * math.cos(math.pi * (c / 5 - 0.5)) + 0.02 * t * t, tall + 0.012 + half * (2 * c / 5 - 1)) for c in range(6)])
        tie.sheet(wing if side < 0 else [row[::-1] for row in wing], "cloth_red")
        tie.sheet([[(x, y + 0.01, z) for x, y, z in row[::-1]] for row in (wing if side < 0 else [row[::-1] for row in wing])], "cloth_red")
    tie.box((0.014, 0.013, 0.018), (0, -bend - 0.093, tall + 0.012), "cloth_red", 0.004)
    finish(tie, root)
    legs(root, 0.68, "cloth_grey", 0.082, 0.075, 1.0, seat=(0.178, 0.138))
    look = Look(wide=0.085, high=0.11, jaw=0.053, jaw_low=-0.046, chin=0.0185, chin_at=(-0.07, -0.094), cheek=0.0235, cheek_at=(0.043, -0.055, -0.024), nose=0.0128, nose_wide=0.0075, nose_out=0.027, nose_tip=-0.03, bridge=0.0072, brow_bone=0.005, eye=0.0232, eye_at=(0.036, 0.002), open_up=0.0128, open_low=0.0102, eye_wide=0.0202, eye_tilt=-0.0022, mouth=0.022, mouth_at=-0.0625, lip_up=0.0032, lip_low=0.0046, ear=1.3, ear_out=10, age=0.95, rest_smile=0.15)
    head = Head(root, (0, -bend - 0.05, tall + 0.18), 1.1, "skin_pale", (0, -bend, tall), look, "lip_dark", "iris_blue", 0.04)
    brows(head, "hair_white", 0.0055, 0.0165, 0.004, 0.0045, 0.002, 0.003)
    tufts(head, "hair_white")
    glasses = kit.Part("Glasses")
    for side in (-1, 1):
        rim = [(side * 0.035 + math.cos(a) * 0.022, -0.1225 + 0.36 * (side * 0.035 + math.cos(a) * 0.022) ** 2 / 0.06, -0.0215 + math.sin(a) * (0.013 if math.sin(a) < 0 else 0.007)) for a in (2 * math.pi * s / 24 for s in range(25))]
        glasses.tube(rim, 0.0019, "brass", 6)
        glasses.tube([(side * 0.057, -0.1025, -0.0185), (side * 0.086, -0.03, 0.002), (side * 0.093, 0.01, 0.01)], 0.0016, "brass", 6)
    glasses.tube([(-0.0132, -0.1218, -0.0185), (0, -0.1245, -0.0155), (0.0132, -0.1218, -0.0185)], 0.0019, "brass", 6)
    head.part(glasses)
    cuff = [(0.0, "cloth_white", 0.02), (0.022, "tweed", 0.03)]
    hold = arm("ArmHold", root, (0.165, -0.04, tall - 0.06), (0.105, -0.285, tall - 0.185), (0.8, 0.3, -1), 0.235, (0.062, 0.054, 0.043), "tweed", "skin_pale", {"ahead": (-0.75, -0.5, 0.05), "palm": (0.05, 0.25, 1.0), "thumb": -1, "curl": 0.3}, cuff=cuff, seed=2)
    props.watch(hold, (0.045, -0.335, tall - 0.115), (-18, 0, 8))
    arm("ArmFree", root, (-0.165, -0.04, tall - 0.06), (-0.12, -0.27, tall - 0.24), (-0.8, 0.3, -1), 0.235, (0.062, 0.054, 0.043), "tweed", "skin_pale", {"ahead": (0.75, -0.45, 0.2), "palm": (0.2, 0.75, -0.3), "thumb": 1, "curl": 0.4}, cuff=cuff, seed=6)
    shade(root, head.blushes)


def ines():
    """Straight as her mast: uniform coat with gold on the shoulders, cap, ship's glasses."""
    root = person("ines")
    tall = 1.42
    coat = Garment([(0.5, 0.222, 0.175, 0.004, 2.2), (0.72, 0.21, 0.165, 0, 2.2), (0.98, 0.188, 0.145, 0, 2.3), (tall - 0.26, 0.205, 0.158, -0.006, 2.4)] + bust(tall, 0.232, 0.155, 0.0, 0.06), drape(0.011, 5.0, 0.45, 1.05, 0.8))
    blouse = Garment([(1.0, 0.17, 0.13, 0, 2.3)] + bust(tall, 0.2, 0.134, 0.0, 0.056))
    shirt = kit.Part("Shirt")
    blouse.lay(shirt, "cloth_white", tall - 0.28, None, -55, 55, 0.0, 0.004)
    collar(shirt, "cloth_white", (0, 0, tall + 0.026), (0.058, 0.056), 0.04, 0.036, 9, 0.026, 0.026)
    finish(shirt, root)
    tie = kit.Part("Tie")
    blouse.lay(tie, "cloth_navy", tall - 0.27, tall - 0.004, lambda z: -blouse.angle_of(0.012 + 0.07 * (tall - z), z), lambda z: blouse.angle_of(0.012 + 0.07 * (tall - z), z), 0.007, 0.006)
    tie.box((0.028, 0.02, 0.03), (0, -0.084, tall + 0.008), "cloth_navy", 0.007)
    finish(tie, root)
    part = kit.Part("Coat")
    top = tall - 0.22
    opening = lambda z: 0.0 if z < top else coat.angle_of(0.07 * min((z - top) / 0.18, 1.0) + 0.001, min(z, tall - 0.02))  # noqa: E731
    coat.lay(part, "cloth_captain", None, None, opening, lambda z: 360 - opening(z), 0, 0.012)
    coat.lay(part, "cloth_captain", 0.52, top + 0.02, lambda z: -coat.angle_of(0.075, z), 4, 0.008, 0.01)
    coat.lay(part, "leather", 0.965, 1.005, lift=0.013, thick=0.009)
    coat.lay(part, "brass", 0.96, 1.01, -11, 11, 0.019, 0.007)
    for side in (-1, 1):
        lapel(coat, part, "cloth_captain", side, top - 0.015, tall + 0.012, opening, 32)
        for row in range(3):
            z = top - 0.035 - row * 0.075
            coat.button(part, side * coat.angle_of(0.058, z), z, "brass", 0.0135, 0.013)
        part.box((0.105, 0.062, 0.009), (side * 0.158, 0.0, tall + 0.002), "cloth_navy", 0.004, (0, side * 21, 0))
        for stripe in range(3):
            part.box((0.009, 0.064, 0.004), (side * (0.138 + 0.022 * stripe), 0.0, tall + 0.0135 - stripe * 0.0085), "brass", 0.001, (0, side * 21, 0), 1)
        coat.pocket(part, "cloth_captain", side * 0.135, 0.86, 0.105, 0.015, 0.045)
    coat.pocket(part, "cloth_captain", 0.115, tall - 0.13, 0.07, 0.012)
    collar(part, "cloth_captain", (0, 0, tall + 0.016), (0.082, 0.08), 0.042, 0.048, 38, 0.02, 0.04)
    finish(part, root)
    legs(root, 0.68, "cloth_navy", 0.085, 0.078, 1.0)
    look = Look(wide=0.088, high=0.102, jaw=0.062, chin=0.0185, chin_at=(-0.069, -0.086), cheek=0.0275, cheek_at=(0.0455, -0.054, -0.018), nose=0.0112, nose_wide=0.007, nose_out=0.0195, nose_tip=-0.026, bridge=0.0072, brow_bone=0.004, eye=0.024, eye_at=(0.0372, 0.0), open_up=0.0128, open_low=0.0102, eye_wide=0.0215, eye_tilt=0.0035, mouth=0.0265, mouth_at=-0.0575, lash=0.0015, age=0.45, rest_smile=0.1)
    head = Head(root, (0, -0.012, tall + 0.205), 1.1, "skin_olive", (0, 0, tall), look, "lip_rose", "iris_brown", 0.044)
    brows(head, "hair_silver", 0.0042, 0.0178, 0.0, 0.004, 0.001)
    bob(head, "hair_silver")
    cap = kit.Part("Cap")
    band = Garment([(0.07, 0.1, 0.113, 0.012, 2.0), (0.112, 0.102, 0.115, 0.012, 2.0)])
    band.lay(cap, "cloth_navy", thick=0.01)
    band.lay(cap, "brass", 0.074, 0.08, -62, 62, 0.003, 0.004)
    crown = Garment([(0.106, 0.102, 0.114, 0.012, 2.0), (0.12, 0.117, 0.127, 0.01, 2.0), (0.134, 0.121, 0.131, 0.012, 2.0), (0.147, 0.1, 0.108, 0.018, 2.0), (0.151, 0.05, 0.055, 0.022, 2.0), (0.152, 0.003, 0.003, 0.022, 2.0)], drape(0.003, 3.0, 0.1, 0.18))
    crown.lay(cap, "cloth_white", thick=0.003)
    peak = []
    for r in range(6):
        t = r / 5
        peak.append([(math.sin(a) * (0.1 + 0.012 * t), 0.012 - math.cos(a) * (0.112 + 0.052 * t * max(math.cos(a), 0) ** 0.6), 0.074 - 0.024 * t * max(math.cos(a), 0)) for a in (math.radians(-66 + 132 * c / 20) for c in range(21))])
    cap.sheet([[(x, y, z + 0.0045) for x, y, z in row] for row in peak][::-1], "leather")
    cap.sheet(peak, "leather")
    cap.lathe([(0, 0.006), (0.012, 0.005), (0.017, 0.0)][::-1], (0, -0.106, 0.102), "brass", 16, (80, 0, 0))
    head.part(cap)
    cuff = [(0.0, "cloth_white", 0.012), (0.016, "cloth_captain", 0.05), (0.03, "brass", 0.006), (0.042, "brass", 0.006), (0.054, "brass", 0.006)]
    arm("ArmFree", root, (-0.19, 0, tall - 0.058), (-0.235, -0.215, tall - 0.265), (-0.8, 0.3, -1), 0.255, (0.066, 0.056, 0.046), "cloth_captain", "skin_olive", {"ahead": (0.6, -0.65, 0.1), "palm": (0.4, 0.1, -0.8), "thumb": 1, "curl": 0.3}, cuff=cuff, seed=2)
    hold = arm("ArmHold", root, (0.19, 0, tall - 0.058), (0.125, -0.27, tall - 0.215), (0.8, 0.3, -1), 0.255, (0.066, 0.056, 0.046), "cloth_captain", "skin_olive", {"ahead": (-0.5, -0.5, 0.65), "palm": (-0.45, 0.6, 0.35), "thumb": -1, "curl": 0.55}, cuff=cuff, seed=8)
    props.binoculars(hold, (0.062, -0.315, tall - 0.145), (28, 0, 24))
    shade(root, head.blushes)
