"""Torvald who came ashore for soup, Lene who came to buy the place, Oda from the lighthouse."""

import math

import kit
from figures import props
from figures.arms import arm
from figures.body import bust, finish, legs, person, scarf
from figures.clay import shade
from figures.cloth import Garment, collar, drape, roll
from figures.face import Head, Look
from figures.hair import brows
from figures.styles import bob, long_braid, stubble_beard


def torvald():
    """His brother with the air let out: long, thin, bibbed oilskins, and a bowl held in both
    hands as if somebody might want it back."""
    root = person("torvald")
    tall = 1.5
    jumper = Garment([(0.6, 0.18, 0.145, 0, 2.2), (0.95, 0.176, 0.14, -0.004, 2.2), (tall - 0.27, 0.188, 0.142, -0.02, 2.3)] + bust(tall, 0.215, 0.146, 0.034, 0.06), drape(0.01, 5.0, 0.6, 1.5, 0.8))
    knit = kit.Part("Jumper")
    jumper.lay(knit, "knit_slate")
    roll(knit, "knit_slate", (0, -0.034, tall + 0.03), (0.061, 0.06), 0.021, 0.005, 2, 6.0)
    finish(knit, root)
    bib = kit.Part("Dungarees")
    jumper.lay(bib, "oilskin_rust", 0.6, 1.08, lift=0.012, thick=0.008)
    jumper.lay(bib, "oilskin_rust", 1.06, tall - 0.12, lambda z: -jumper.angle_of(0.115, z), lambda z: jumper.angle_of(0.115, z), 0.013, 0.008)
    for side in (-1, 1):
        jumper.lay(bib, "leather", tall - 0.15, tall + 0.022, lambda z, s=side: s * 36 - 7, lambda z, s=side: s * 36 + 7, 0.014, 0.006)
        jumper.button(bib, side * jumper.angle_of(0.09, tall - 0.14), tall - 0.14, "brass", 0.013, 0.022)
    jumper.pocket(bib, "oilskin_rust", 0.0, tall - 0.21, 0.13, 0.1, 0.0, 0.02)
    finish(bib, root)
    legs(root, 0.74, "oilskin_rust", 0.085, 0.085, 1.15)
    look = Look(wide=0.084, high=0.108, jaw=0.058, jaw_low=-0.05, chin=0.02, chin_at=(-0.07, -0.096), cheek=0.024, cheek_at=(0.044, -0.055, -0.018), nose=0.0145, nose_wide=0.0085, nose_out=0.026, nose_tip=-0.03, bridge=0.0085, brow_bone=0.007, eye=0.0222, eye_at=(0.0355, 0.004), open_up=0.0108, open_low=0.0094, eye_wide=0.0195, eye_tilt=-0.0022, mouth=0.0245, mouth_at=-0.063, lip_up=0.0032, lip_low=0.005, age=0.7)
    head = Head(root, (0, -0.052, tall + 0.205), 1.1, "skin_tan", (0, -0.034, tall), look, "lip_dark", "iris_grey", 0.05)
    brows(head, "hair_sand", 0.0056, 0.0185, -0.001, 0.0012, 0.0016, 0.002)
    stubble_beard(head, "hair_sand")
    hat = kit.Part("Cap")
    crown = Garment([(0.05, 0.096, 0.112, 0.014, 2.0), (0.1, 0.1, 0.115, 0.018, 2.0), (0.15, 0.082, 0.096, 0.032, 2.0), (0.185, 0.05, 0.058, 0.05, 2.0), (0.205, 0.022, 0.026, 0.066, 2.0), (0.212, 0.003, 0.003, 0.07, 2.0)], drape(0.004, 3.0, 0.05, 0.2))
    crown.lay(hat, "knit_navy", lift=lambda a, z: 0.0018 * math.sin(math.radians(a * 30)), thick=0.004, grain=2.0)
    crown.lay(hat, "knit_navy", 0.052, 0.084, lift=lambda a, z: 0.008 + 0.002 * math.sin(math.radians(a * 30)), thick=0.009, grain=2.0)
    head.part(hat)
    cuff = [(0.014, "knit_slate", 0.04)]
    hold = arm("ArmHold", root, (0.178, -0.03, tall - 0.058), (0.105, -0.29, tall - 0.27), (0.9, 0.3, -1), 0.275, (0.06, 0.052, 0.043), "knit_slate", "skin_tan", {"ahead": (-0.75, -0.55, 0.12), "palm": (-0.1, 0.35, 0.95), "thumb": -1, "curl": 0.42, "size": 1.1}, cuff=cuff, seed=4)
    props.soup(hold, (0.0, -0.345, tall - 0.2), (0, 0, 0))
    arm("ArmFree", root, (-0.178, -0.03, tall - 0.058), (-0.125, -0.29, tall - 0.26), (-0.9, 0.3, -1), 0.275, (0.06, 0.052, 0.043), "knit_slate", "skin_tan", {"ahead": (0.72, -0.6, 0.12), "palm": (0.15, 0.3, 0.95), "thumb": 1, "curl": 0.4, "size": 1.1}, cuff=cuff, seed=7)
    shade(root, head.blushes)


def lene():
    """Straight lines: a work jacket with too many pockets, goggles pushed up, a gauge in the
    hand that measures to a hundredth."""
    root = person("lene")
    tall = 1.34
    jacket = Garment([(0.66, 0.192, 0.15, 0, 2.4), (0.86, 0.176, 0.136, 0, 2.4), (tall - 0.27, 0.182, 0.138, -0.002, 2.4)] + bust(tall, 0.196, 0.138, 0.0, 0.052), drape(0.009, 9.0, 0.6, 1.3, 0.8))
    under = Garment([(0.9, 0.15, 0.115, 0, 2.2)] + bust(tall, 0.172, 0.122, 0.0, 0.049))
    shirt = kit.Part("Shirt")
    under.lay(shirt, "knit_cream", tall - 0.24, None, -50, 50, 0.0, 0.004)
    roll(shirt, "knit_cream", (0, -0.002, tall + 0.034), (0.05, 0.049), 0.013, 0.003, 2, 4.0)
    finish(shirt, root)
    part = kit.Part("Jacket")
    top = tall - 0.15
    opening = lambda z: 1.5 if z < top else jacket.angle_of(0.05 * min((z - top) / 0.12, 1.0) + 0.004, min(z, tall - 0.02))  # noqa: E731
    jacket.lay(part, "cloth_teal", None, None, opening, lambda z: 360 - opening(z), 0, 0.012)
    for z in [0.72 + 0.022 * index for index in range(22)]:
        part.box((0.012, 0.006, 0.008), jacket.at(0, min(z, top - 0.01), 0.004), "brass", 0.001, segments=1)
    for side in (-1, 1):
        jacket.pocket(part, "cloth_teal", side * 0.095, tall - 0.14, 0.085, 0.09, 0.0)
        jacket.pocket(part, "cloth_teal", side * 0.105, 0.86, 0.11, 0.12, 0.03)
        jacket.button(part, side * jacket.angle_of(0.095, tall - 0.12), tall - 0.12, "steel", 0.009, 0.018)
    for x, high, name in ((-0.118, 0.052, "ink"), (-0.102, 0.045, "steel"), (-0.085, 0.056, "paint_red")):
        at = jacket.at(jacket.angle_of(x, tall - 0.14), tall - 0.14, 0.006)
        part.tube([at + kit.Vector((0, 0, -0.02)), at + kit.Vector((0, 0, high))], 0.004, name, 7)
    collar(part, "cloth_teal", (0, -0.002, tall + 0.014), (0.072, 0.07), 0.042, 0.042, 26, 0.02, 0.036)
    finish(part, root)
    legs(root, 0.7, "cloth_coal", 0.075, 0.07, 1.02)
    look = Look(wide=0.085, high=0.101, jaw=0.053, chin=0.0165, chin_at=(-0.066, -0.084), cheek=0.0265, cheek_at=(0.044, -0.055, -0.018), nose=0.0104, nose_wide=0.0062, nose_out=0.0195, nose_tip=-0.0245, bridge=0.0062, eye=0.0256, eye_at=(0.0372, 0.001), open_up=0.0142, open_low=0.0106, eye_wide=0.0222, eye_tilt=0.0032, mouth=0.0218, lip_up=0.0046, lip_low=0.0062, lash=0.0014)
    head = Head(root, (0, -0.012, tall + 0.2), 1.08, "skin_pale", (0, 0, tall), look, "lip_rose", "iris_grey", 0.04)
    brows(head, "hair_black", 0.0042, 0.0178, 0.0, 0.0024, -0.0012)
    bob(head, "hair_black")
    goggles = kit.Part("Glasses")
    for side in (-1, 1):
        at = (side * 0.036, -0.098, 0.088)
        goggles.lathe([(0.02, 0.0), (0.026, 0.0), (0.028, 0.008), (0.027, 0.018), (0.022, 0.02)], at, "brass", 20, (118, 0, side * 18))
        goggles.lathe([(0, 0.016), (0.0225, 0.0155)][::-1], at, "glaze", 20, (118, 0, side * 18))
    strap = []
    for step in range(33):
        a = math.radians(-180 + 360 * step / 32)
        strap.append((math.sin(a) * 0.104, 0.014 - math.cos(a) * 0.112, 0.082 - 0.016 * (1 - math.cos(a)) / 2))
    goggles.sheet([[(x * (1 + 0.0 * k), y, z + 0.018 * k) for x, y, z in strap] for k in (0, 1)], "leather")
    head.part(goggles)
    cuff = [(0.012, "cloth_teal", 0.045)]
    hold = arm("ArmHold", root, (0.162, -0.002, tall - 0.055), (0.075, -0.285, tall - 0.18), (0.8, 0.3, -1), 0.24, (0.056, 0.05, 0.042), "cloth_teal", "skin_pale", {"ahead": (-0.75, -0.45, 0.4), "palm": (-0.2, 0.6, 0.6), "thumb": -1, "curl": 0.62, "size": 0.95}, cuff=cuff, seed=2)
    props.gauge(hold, (0.02, -0.325, tall - 0.125), (0, -24, 8))
    arm("ArmFree", root, (-0.162, -0.002, tall - 0.055), (-0.185, -0.26, tall - 0.23), (-0.8, 0.3, -1), 0.24, (0.056, 0.05, 0.042), "cloth_teal", "skin_pale", {"ahead": (0.4, -0.7, 0.35), "palm": (0.6, 0.1, -0.4), "thumb": 1, "curl": 0.3, "size": 0.95}, cuff=cuff, seed=5)
    shade(root, head.blushes)


def oda():
    """A lighthouse in a coat: red, tall, a white shawl round the top, and a trumpet for the ear
    that she mostly uses to point."""
    root = person("oda")
    tall = 1.46
    coat = Garment([(0.2, 0.27, 0.235, 0.004, 2.0), (0.6, 0.232, 0.196, 0, 2.1), (1.0, 0.196, 0.156, 0, 2.2), (tall - 0.27, 0.196, 0.15, -0.006, 2.2)] + bust(tall, 0.208, 0.15, 0.006, 0.058), drape(0.014, 2.0, 0.2, 1.1, 0.9))
    part = kit.Part("Coat")
    coat.lay(part, "cloth_signal")
    coat.lay(part, "cloth_signal", 0.24, tall, lambda z: -coat.angle_of(0.045, z), 3, 0.008, 0.01)
    for index in range(6):
        coat.button(part, -coat.angle_of(0.02, tall - 0.16 - index * 0.125), tall - 0.16 - index * 0.125, "enamel", 0.0145, 0.018)
    for side in (-1, 1):
        coat.pocket(part, "cloth_signal", side * 0.13, 0.94, 0.13, 0.14, 0.03)
    finish(part, root)
    shawl = Garment([(tall - 0.25, 0.268, 0.212, 0.004, 2.0), (tall - 0.12, 0.248, 0.182, 0, 2.1), (tall - 0.03, 0.198, 0.142, -0.002, 2.1), (tall + 0.02, 0.11, 0.1, -0.006, 2.0), (tall + 0.045, 0.078, 0.076, -0.006, 2.0)], drape(0.016, 7.0, tall - 0.25, tall + 0.05))
    wrap = kit.Part("Cardigan")
    ribs = lambda a, z: 0.0035 * abs(math.sin(math.radians(a * 12)))  # noqa: E731
    shawl.lay(wrap, "knit_cream", None, None, lambda z: 4 + 40 * max(tall - 0.02 - z, 0), lambda z: 356 - 30 * max(tall - 0.02 - z, 0), ribs, 0.014, 2.0)
    for index in range(30):
        a = 12 + index * 11.6
        foot = shawl.at(a, tall - 0.246, 0.004)
        wrap.tube([foot, foot * 1.008 + kit.Vector((0, 0, -0.04))], 0.0045, "knit_cream", 5, 0.6)
    finish(wrap, root)
    scarf(root, "knit_cream", tall + 0.012, (0.066, 0.064), 0.02, (0.06, -0.11, 0.12), 3.0, 0.006)
    legs(root, 0.5, "cloth_navy", 0.085, 0.08, 1.12)
    look = Look(wide=0.087, high=0.105, jaw=0.06, jaw_low=-0.045, chin=0.0195, chin_at=(-0.069, -0.09), cheek=0.03, cheek_at=(0.046, -0.055, -0.02), nose=0.0128, nose_wide=0.0076, nose_out=0.0225, nose_tip=-0.026, bridge=0.0075, brow_bone=0.002, eye=0.0252, eye_at=(0.0372, 0.002), open_up=0.0144, open_low=0.0112, eye_wide=0.0212, eye_tilt=0.0008, mouth=0.0272, mouth_at=-0.058, lip_up=0.0038, lip_low=0.0056, ear=1.2, ear_out=6, age=0.95, rest_smile=0.3)
    head = Head(root, (0, -0.022, tall + 0.205), 1.12, "skin_rosy", (0, -0.006, tall), look, "lip_rose", "iris_blue", 0.046)
    brows(head, "hair_white", 0.0048, 0.018, 0.003, 0.0055)
    long_braid(head, "hair_white")
    cuff = [(0.012, "knit_cream", 0.05)]
    hold = arm("ArmHold", root, (0.172, -0.004, tall - 0.06), (0.15, -0.26, tall - 0.12), (0.9, 0.2, -1), 0.265, (0.06, 0.053, 0.046), "cloth_signal", "skin_rosy", {"ahead": (-0.35, -0.55, 0.75), "palm": (-0.8, 0.2, 0.2), "thumb": 1, "curl": 0.75}, cuff=cuff, seed=8)
    props.trumpet(hold, (0.13, -0.315, tall - 0.05), (-18, 24, 0))
    arm("ArmFree", root, (-0.172, -0.004, tall - 0.06), (-0.21, -0.27, tall - 0.24), (-0.8, 0.3, -1), 0.265, (0.06, 0.053, 0.046), "cloth_signal", "skin_rosy", {"ahead": (0.4, -0.72, 0.35), "palm": (0.6, 0.1, -0.5), "thumb": 1, "curl": 0.25}, cuff=cuff, seed=3)
    shade(root, head.blushes)
