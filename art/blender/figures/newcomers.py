"""Signe from the shelter, Mr. Holm who repairs, Rasmus with the crate, the mayor, and the man
from the city."""

import math

import kit
from figures import props
from figures.arms import arm
from figures.body import bust, finish, legs, person, scarf
from figures.clay import shade
from figures.cloth import Garment, collar, drape, lapel, roll
from figures.face import Head, Look
from figures.hair import brows
from figures.styles import city_beard, high_tail, tall_wave, under_cap, walrus


def _flat_cap(head, cloth, wide=1.0, low=0.0):
    """A cap of eight pieces with a short peak."""
    cap = kit.Part("Cap")
    crown = Garment(
        [(0.066 + low, 0.1, 0.112, 0.012, 2.0), (0.082 + low, 0.118 * wide, 0.132 * wide, 0.004, 2.0), (0.11 + low, 0.122 * wide, 0.138 * wide, 0.002, 2.0), (0.134 + low, 0.094 * wide, 0.106 * wide, 0.012, 2.0), (0.146 + low, 0.04, 0.045, 0.02, 2.0), (0.148 + low, 0.004, 0.004, 0.022, 2.0)],
        drape(0.004, 2.0, 0.05, 0.2))
    seams = lambda a, z: -0.003 * math.exp(-(((a % 45) - 22.5) / 3.0) ** 2)  # noqa: E731
    crown.lay(cap, cloth, lift=seams, thick=0.006, grain=3.0)
    rows = []
    for r in range(6):
        t = r / 5
        rows.append([(math.sin(a) * (0.099 + 0.008 * t), 0.012 - math.cos(a) * (0.11 + 0.046 * t * max(math.cos(a), 0) ** 0.7), 0.072 + low - 0.02 * t * max(math.cos(a), 0)) for a in (math.radians(-58 + 116 * c / 18) for c in range(19))])
    cap.sheet([[(x, y, z + 0.006) for x, y, z in row] for row in rows][::-1], cloth)
    cap.sheet(rows, cloth)
    cap.lathe([(0, 0.006), (0.007, 0.004), (0.009, 0)][::-1], (0, 0.022, 0.148 + low), cloth, 12)
    head.part(cap)


def signe():
    """A tent of a poncho, a tail of hair like an exclamation mark, a cat that does not care."""
    root = person("signe")
    tall = 1.38
    jumper = Garment([(0.62, 0.17, 0.135, 0, 2.2), (0.9, 0.165, 0.13, 0, 2.2), (tall - 0.27, 0.18, 0.138, -0.004, 2.2)] + bust(tall, 0.2, 0.14, 0.002, 0.056))
    knit = kit.Part("Jumper")
    jumper.lay(knit, "cloth_wool")
    roll(knit, "cloth_wool", (0, -0.004, tall + 0.03), (0.055, 0.054), 0.019, 0.004, 2, 1.0)
    finish(knit, root)
    poncho = Garment([(0.78, 0.4, 0.32, 0.01, 2.0), (0.92, 0.36, 0.285, 0.005, 2.0), (1.1, 0.332, 0.255, 0, 2.1), (tall - 0.08, 0.268, 0.19, 0, 2.2), (tall - 0.01, 0.182, 0.134, 0, 2.1), (tall + 0.03, 0.092, 0.088, -0.002, 2.0)], drape(0.026, 3.0, 0.8, 1.42, 0.9))
    part = kit.Part("Coat")
    hem = lambda a, z: 0.0  # noqa: E731
    poncho.lay(part, "cloth_moss", lift=hem, thick=0.012)
    for z, cloth in ((0.86, "cloth_mustard"), (0.9, "cloth_cream"), (0.94, "cloth_rust")):
        poncho.lay(part, cloth, z, z + 0.022, lift=0.0035, thick=0.003)
    for index in range(40):
        a = index * 9
        foot = poncho.at(a, 0.785, 0.002)
        part.tube([foot, foot * 1.012 + kit.Vector((0, 0, -0.045))], 0.0045, "cloth_mustard", 5, 0.6)
    finish(part, root)
    legs(root, 0.68, "cloth_denim", 0.08, 0.075, 1.05)
    look = Look(wide=0.087, high=0.101, jaw=0.06, chin=0.0175, chin_at=(-0.067, -0.084), cheek=0.028, cheek_at=(0.045, -0.055, -0.021), nose=0.0106, nose_wide=0.0068, nose_out=0.0145, nose_tip=-0.0215, eye=0.0262, eye_at=(0.0375, 0.0), open_up=0.0148, open_low=0.0114, eye_wide=0.0222, eye_tilt=0.0022, mouth=0.0255, lash=0.0012)
    head = Head(root, (0, -0.012, tall + 0.2), 1.08, "skin_fair", (0, 0, tall), look, "lip_rose", "iris_blue", 0.043)
    brows(head, "hair_sand", 0.0044, 0.0172, -0.001, 0.0028, -0.0015)
    high_tail(head, "hair_sand")
    band = kit.Part("Band")
    roll(band, "cloth_red", (0, 0.066, 0.146), (0.0165, 0.0155), 0.0068)
    head.part(band)
    hold = arm("ArmHold", root, (0.165, 0, tall - 0.058), (0.02, -0.29, tall - 0.245), (0.45, 0.2, -1), 0.245, (0.06, 0.054, 0.045), "cloth_wool", "skin_fair", {"ahead": (-0.95, -0.15, 0.2), "palm": (0, 0.8, 0.5), "thumb": -1, "curl": 0.35}, seed=3)
    pet = props.cat(hold, (0.085, -0.275, tall - 0.165), (0, 6, -14))
    arm("ArmFree", root, (-0.165, 0, tall - 0.058), (-0.2, -0.29, tall - 0.21), (-0.2, 0.2, -1), 0.245, (0.06, 0.054, 0.045), "cloth_wool", "skin_fair", {"ahead": (0.4, -0.7, 0.4), "palm": (0.6, 0.1, -0.5), "thumb": 1, "curl": 0.3}, seed=5)
    shade(root, head.blushes + props.tabby(pet))


def holm():
    """Square as a cupboard in his grey work coat, everything he needs in the breast pocket."""
    root = person("holm")
    tall = 1.3
    coat = Garment([(0.4, 0.262, 0.215, 0.004, 2.7), (0.7, 0.256, 0.21, 0, 2.7), (tall - 0.27, 0.252, 0.2, -0.012, 2.7)] + bust(tall, 0.252, 0.182, 0.018, 0.07), drape(0.009, 8.0, 0.4, 1.2, 0.8))
    shirt = kit.Part("Shirt")
    under = Garment([(1.0, 0.22, 0.17, -0.01, 2.6)] + bust(tall, 0.222, 0.162, 0.018, 0.066))
    under.lay(shirt, "cloth_white", tall - 0.22, None, -50, 50, 0.0, 0.004)
    collar(shirt, "cloth_white", (0, -0.018, tall + 0.026), (0.066, 0.064), 0.034, 0.034, 6, 0.02, 0.024)
    under.lay(shirt, "cloth_green", tall - 0.2, tall - 0.002, lambda z: -under.angle_of(0.017, z), lambda z: under.angle_of(0.017, z), 0.007, 0.006)
    finish(shirt, root)
    part = kit.Part("Coat")
    top = tall - 0.17
    opening = lambda z: 0.0 if z < top else coat.angle_of(0.055 * min((z - top) / 0.14, 1.0) + 0.001, min(z, tall - 0.02))  # noqa: E731
    coat.lay(part, "cloth_dust", None, None, opening, lambda z: 360 - opening(z), 0, 0.012)
    coat.lay(part, "cloth_dust", 0.42, top + 0.015, lambda z: -coat.angle_of(0.035, z), 3, 0.007, 0.009)
    for side in (-1, 1):
        lapel(coat, part, "cloth_dust", side, top - 0.01, tall + 0.012, opening, 24)
        coat.pocket(part, "cloth_dust", side * 0.15, 0.84, 0.14, 0.15, 0.03)
    for index in range(4):
        coat.button(part, 0, top - 0.03 - index * 0.12, "leather", 0.011, 0.016)
    coat.pocket(part, "cloth_dust", 0.13, tall - 0.12, 0.09, 0.095)
    for x, high, name in ((0.103, 0.05, "oak"), (0.118, 0.035, "paint_red"), (0.137, 0.058, "steel"), (0.153, 0.03, "brass")):
        at = coat.at(coat.angle_of(x, tall - 0.12), tall - 0.12, 0.004)
        part.tube([at + kit.Vector((0, 0, -0.03)), at + kit.Vector((0, 0, high - 0.02))], 0.0045, name, 7)
    finish(part, root)
    legs(root, 0.6, "cloth_navy", 0.095, 0.09, 1.08)
    look = Look(wide=0.096, high=0.098, jaw=0.073, jaw_low=-0.038, chin=0.02, chin_at=(-0.066, -0.079), cheek=0.033, cheek_at=(0.047, -0.054, -0.026), nose=0.0165, nose_wide=0.008, nose_out=0.0185, nose_tip=-0.0235, bridge=0.0075, brow_bone=0.004, eye=0.0222, eye_at=(0.0368, 0.003), open_up=0.0122, open_low=0.0102, eye_wide=0.0192, eye_tilt=-0.0026, mouth=0.024, mouth_at=-0.056, lip_up=0.003, ear=1.25, ear_out=16, age=0.65)
    head = Head(root, (0, -0.028, tall + 0.185), 1.12, "skin_rosy", (0, -0.018, tall), look, "lip_dark", "iris_brown", 0.06)
    brows(head, "hair_grey", 0.006, 0.0165, 0.002, 0.004, 0.0025, 0.0015)
    walrus(head, "hair_grey")
    _flat_cap(head, "cloth_navy", 0.95)
    hold = arm("ArmHold", root, (0.208, -0.018, tall - 0.058), (0.115, -0.3, tall - 0.2), (0.8, 0.3, -1), 0.24, (0.07, 0.06, 0.05), "cloth_dust", "skin_rosy", {"ahead": (-0.7, -0.6, 0.15), "palm": (-0.1, 0.3, 0.9), "thumb": -1, "curl": 0.6, "size": 1.08}, seed=4)
    props.level(hold, (0.06, -0.345, tall - 0.155), (0, 2, 14))
    arm("ArmFree", root, (-0.208, -0.018, tall - 0.058), (-0.2, -0.27, tall - 0.24), (-0.8, 0.3, -1), 0.24, (0.07, 0.06, 0.05), "cloth_dust", "skin_rosy", {"ahead": (0.5, -0.7, 0.2), "palm": (0.5, 0.1, -0.7), "thumb": 1, "curl": 0.35, "size": 1.08}, seed=8)
    shade(root, head.blushes)


def rasmus():
    """All elbows and cap, behind a crate that is bigger than the job."""
    root = person("rasmus")
    tall = 1.25
    shirt = Garment([(0.56, 0.15, 0.12, 0, 2.2), (0.8, 0.142, 0.112, 0, 2.2), (tall - 0.26, 0.152, 0.115, -0.006, 2.2)] + bust(tall, 0.168, 0.118, 0.01, 0.048), drape(0.007, 5.0, 0.5, 1.2))
    part = kit.Part("Shirt")
    shirt.lay(part, "cloth_cream")
    shirt.lay(part, "cloth_cream", 0.58, tall, lambda z: -shirt.angle_of(0.014, z), lambda z: shirt.angle_of(0.014, z), 0.004, 0.004)
    collar(part, "cloth_cream", (0, -0.01, tall + 0.024), (0.05, 0.048), 0.026, 0.03, 10, 0.018, 0.022)
    finish(part, root)
    vest = kit.Part("Vest")
    gap = lambda z: shirt.angle_of(0.03 + 0.055 * max(z - 0.98, 0) / 0.24, min(z, tall - 0.02))  # noqa: E731
    shirt.lay(vest, "tweed", 0.62, tall - 0.012, gap, lambda z: 360 - gap(z), 0.008, 0.01)
    for index in range(4):
        shirt.button(vest, 13, 0.99 - index * 0.085, "leather", 0.0085, 0.02)
    finish(vest, root)
    scarf(root, "cloth_red", tall, (0.058, 0.055), 0.018, (0.05, -0.1, 0.1), 4.0, 0.01)
    legs(root, 0.6, "cloth_denim", 0.07, 0.062, 1.02)
    look = Look(wide=0.087, high=0.1, jaw=0.054, chin=0.0155, chin_at=(-0.066, -0.084), cheek=0.0255, cheek_at=(0.043, -0.056, -0.022), nose=0.0116, nose_wide=0.0068, nose_out=0.0185, nose_tip=-0.0235, bridge=0.006, brow_bone=0.0, eye=0.0268, eye_at=(0.0375, -0.001), open_up=0.0158, open_low=0.0125, eye_wide=0.0222, mouth=0.0232, mouth_at=-0.0535, ear=1.35, ear_out=22)
    head = Head(root, (0, -0.02, tall + 0.195), 1.05, "skin_fair", (0, -0.01, tall), look, "lip_rose", "iris_brown", 0.036)
    brows(head, "hair_brown", 0.0042, 0.0162, 0.002, 0.004, 0.0018)
    under_cap(head, "hair_brown")
    _flat_cap(head, "tweed", 1.16, 0.004)
    hold = arm("ArmHold", root, (0.138, -0.01, tall - 0.052), (0.185, -0.27, tall - 0.3), (0.9, 0.3, -0.6), 0.235, (0.05, 0.043, 0.036), "cloth_cream", "skin_fair", {"ahead": (-0.35, -0.85, 0.1), "palm": (-0.75, 0.1, 0.65), "thumb": 1, "curl": 0.45, "size": 0.98}, True, seed=2)
    props.crate(hold, (0.0, -0.325, tall - 0.255), (0, 0, 0))
    arm("ArmFree", root, (-0.138, -0.01, tall - 0.052), (-0.2, -0.29, tall - 0.24), (-0.9, 0.3, -0.6), 0.235, (0.05, 0.043, 0.036), "cloth_cream", "skin_fair", {"ahead": (0.35, -0.8, 0.25), "palm": (0.75, 0.1, 0.4), "thumb": -1, "curl": 0.4, "size": 0.98}, True, seed=6)
    shade(root, head.blushes)


def birgit():
    """Not tall. The hair makes up for it, and the chain does the rest."""
    root = person("birgit")
    tall = 1.17
    dress = Garment([(0.12, 0.235, 0.21, 0.01, 2.0), (0.6, 0.215, 0.18, 0, 2.1), (tall - 0.27, 0.202, 0.16, -0.012, 2.2)] + bust(tall, 0.206, 0.152, 0.006, 0.058), drape(0.012, 6.0, 0.1, 0.9))
    part = kit.Part("Dress")
    dress.lay(part, "cloth_wine")
    roll(part, "cloth_cream", (0, -0.006, tall + 0.03), (0.057, 0.056), 0.011, 0.003, 2, 2.0)
    finish(part, root)
    # As long as the upper arm and wide enough for it: sleeves come out under the hem, not through the cloth.
    cape = Garment([(tall - 0.27, 0.338, 0.262, 0.004, 2.0), (tall - 0.17, 0.312, 0.232, 0.002, 2.1), (tall - 0.07, 0.262, 0.182, 0, 2.2), (tall - 0.01, 0.178, 0.13, -0.002, 2.1), (tall + 0.03, 0.086, 0.084, -0.006, 2.0)], drape(0.014, 1.0, tall - 0.27, tall + 0.05))
    over = kit.Part("Cardigan")
    front = lambda z: cape.angle_of(0.03 + 0.16 * max(tall - z, 0), min(z, tall))  # noqa: E731
    cape.lay(over, "cloth_plum", None, None, front, lambda z: 360 - front(z), 0.0, 0.014)
    cape.lay(over, "fur", tall - 0.03, None, front, lambda z: 360 - front(z), lambda a, z: 0.014 + 0.004 * math.sin(a * 1.3), 0.02, 3.0)
    finish(over, root)
    # The chain of the town lies on the cape and begins under the fur.
    chain = kit.Part("Chain")
    for index in range(23):
        t = index / 22 * 2 - 1
        cape.stud(chain, t * 46, tall - 0.035 - 0.095 * (1 - t * t), [(0, -0.004), (0.012, -0.003), (0.014, 0.0), (0.012, 0.003), (0, 0.004)], "brass", 12, 0.011)
    cape.stud(chain, 0, tall - 0.155, [(0, -0.004), (0.034, -0.003), (0.036, 0.0), (0.034, 0.003), (0.024, 0.004), (0.018, 0.007), (0, 0.008)], "brass", 20, 0.012)
    cape.stud(chain, 0, tall - 0.155, [(0.015, 0.007), (0.013, 0.009), (0, 0.0115)], "glaze", 16, 0.012)
    finish(chain, root)
    legs(root, 0.4, "cloth_coal", 0.07, 0.065, 0.95)
    look = Look(wide=0.091, high=0.096, jaw=0.066, jaw_low=-0.037, chin=0.0165, chin_at=(-0.063, -0.078), cheek=0.035, cheek_at=(0.044, -0.054, -0.028), nose=0.0104, nose_wide=0.0068, nose_out=0.0175, nose_tip=-0.0205, eye=0.0248, eye_at=(0.0372, 0.001), open_up=0.0136, open_low=0.0108, eye_wide=0.021, eye_tilt=0.0012, mouth=0.0215, mouth_at=-0.053, lip_up=0.0052, lash=0.0016, age=0.5)
    head = Head(root, (0, -0.02, tall + 0.19), 1.08, "skin_pale", (0, -0.006, tall), look, "lip_plum", "iris_green", 0.05)
    brows(head, "hair_copper", 0.003, 0.0168, 0.0042, 0.0068)
    tall_wave(head, "hair_copper")
    drops = kit.Part("Earrings")
    for side in (-1, 1):
        drops.lathe([(0, -0.016), (0.0075, -0.011), (0.0055, 0.0), (0, 0.004)], (side * 0.1, 0.004, -0.048), "glaze", 12)
    head.part(drops)
    hold = arm("ArmHold", root, (0.168, -0.006, tall - 0.055), (0.045, -0.32, tall - 0.29), (0.45, 0.3, -1), 0.215, (0.058, 0.05, 0.04), "cloth_wine", "skin_pale", {"ahead": (-0.9, -0.2, 0.2), "palm": (0, 1, 0.1), "thumb": 1, "curl": 0.3, "size": 0.9}, seed=2)
    props.minutes(hold, (0.08, -0.29, tall - 0.23), (-8, 0, 5))
    arm("ArmFree", root, (-0.168, -0.006, tall - 0.055), (-0.17, -0.31, tall - 0.27), (-0.35, 0.3, -1), 0.215, (0.058, 0.05, 0.04), "cloth_wine", "skin_pale", {"ahead": (0.2, -0.6, 0.7), "palm": (0.7, -0.2, 0.2), "thumb": 1, "curl": 0.2, "size": 0.9}, seed=7)
    shade(root, head.blushes)


def casimir():
    """Tall, narrow and pressed. A hat, a fur collar, and gloves he does not take off."""
    root = person("casimir")
    tall = 1.41
    coat = Garment([(0.32, 0.215, 0.18, 0.006, 2.1), (0.66, 0.186, 0.15, 0, 2.2), (1.02, 0.16, 0.124, 0, 2.2), (tall - 0.27, 0.182, 0.14, -0.004, 2.3)] + bust(tall, 0.212, 0.146, 0.002, 0.056), drape(0.013, 4.0, 0.3, 1.05, 0.7))
    under = Garment([(1.05, 0.15, 0.118, 0, 2.2)] + bust(tall, 0.186, 0.128, 0.002, 0.052))
    shirt = kit.Part("Shirt")
    under.lay(shirt, "cloth_white", tall - 0.24, None, -50, 50, 0.0, 0.004)
    roll(shirt, "cloth_wine", (0, -0.008, tall + 0.022), (0.053, 0.052), 0.0135, 0.004, 2, 5.0)
    under.lay(shirt, "cloth_wine", tall - 0.17, tall + 0.004, lambda z: -under.angle_of(0.03, z), lambda z: under.angle_of(0.03, z), lambda a, z: 0.014 + 0.004 * math.sin(a * 0.5), 0.01)
    shirt.lathe([(0, 0.006), (0.006, 0.004), (0.008, 0)][::-1], under.at(0, tall - 0.05, 0.024), "brass", 12, (80, 0, 0))
    finish(shirt, root)
    part = kit.Part("Coat")
    top = tall - 0.24
    opening = lambda z: 0.0 if z < top else coat.angle_of(0.06 * min((z - top) / 0.2, 1.0) + 0.001, min(z, tall - 0.02))  # noqa: E731
    coat.lay(part, "cloth_coal", None, None, opening, lambda z: 360 - opening(z), 0, 0.012)
    coat.lay(part, "cloth_coal", 0.36, top + 0.02, lambda z: -coat.angle_of(0.06, z), 4, 0.008, 0.01)
    fur = lambda a, z: 0.018 + 0.004 * math.sin(a * 1.1 + z * 90)  # noqa: E731
    for side in (-1, 1):
        inner, outer = (opening, lambda z: opening(z) + 30 * min(max(z - top, 0) / 0.12, 1.0) + 2) if side > 0 else (lambda z: -opening(z) - 30 * min(max(z - top, 0) / 0.12, 1.0) - 2, lambda z: -opening(z))
        coat.lay(part, "fur", top - 0.01, tall + 0.01, inner, outer, fur, 0.016, 3.0)
        for row in range(3):
            coat.button(part, side * coat.angle_of(0.043, top - 0.05), top - 0.05 - row * 0.1, "ink", 0.0125, 0.014)
    collar(part, "fur", (0, -0.002, tall + 0.012), (0.078, 0.076), 0.052, 0.06, 40, 0.02, 0.045)
    finish(part, root)
    legs(root, 0.7, "cloth_grey", 0.075, 0.066, 1.02)
    look = Look(wide=0.083, high=0.107, jaw=0.05, jaw_low=-0.046, chin=0.0165, chin_at=(-0.07, -0.092), cheek=0.0235, cheek_at=(0.045, -0.055, -0.017), nose=0.0108, nose_wide=0.0062, nose_out=0.0245, nose_tip=-0.0285, bridge=0.0072, brow_bone=0.0045, eye=0.0232, eye_at=(0.0358, 0.002), open_up=0.0114, open_low=0.0092, eye_wide=0.0205, eye_tilt=0.0028, mouth=0.0225, mouth_at=-0.061, lip_up=0.0034, age=0.7)
    head = Head(root, (0, -0.014, tall + 0.205), 1.08, "skin_pale", (0, 0, tall), look, "lip_dark", "iris_grey", 0.039)
    brows(head, "hair_black", 0.004, 0.0185, 0.003, 0.0062, -0.0016)
    city_beard(head, "hair_silver")
    hat = kit.Part("Cap")
    crown = Garment([(0.082, 0.101, 0.116, 0.014, 2.0), (0.13, 0.098, 0.113, 0.016, 2.0), (0.17, 0.093, 0.108, 0.018, 2.0), (0.188, 0.08, 0.094, 0.018, 2.0), (0.18, 0.04, 0.058, 0.018, 2.0), (0.175, 0.003, 0.004, 0.018, 2.0)])
    crown.lay(hat, "cloth_coal", thick=0.003)
    crown.lay(hat, "cloth_wine", 0.084, 0.112, lift=0.003, thick=0.004)
    brim = []
    for t in range(6):
        out = 0.098 + 0.05 * t / 5
        brim.append([(math.sin(a) * out, 0.014 - math.cos(a) * out * 1.12, 0.083 + 0.013 * (t / 5) ** 2 * abs(math.sin(a)) ** 1.5 - 0.004 * t / 5) for a in (2 * math.pi * c / 48 for c in range(49))])
    hat.sheet([[(x, y, z + 0.005) for x, y, z in row] for row in brim][::-1], "cloth_coal")
    hat.sheet(brim, "cloth_coal")
    head.part(hat)
    hold = arm("ArmHold", root, (0.172, 0, tall - 0.06), (0.19, -0.25, tall - 0.235), (0.8, 0.3, -1), 0.265, (0.06, 0.05, 0.041), "cloth_coal", "leather", {"ahead": (-0.4, -0.75, -0.35), "palm": (-0.2, 0.2, -1), "thumb": -1, "curl": 0.7}, seed=3)
    props.cane(hold, (0.16, -0.315, tall - 0.2), (4, 3, 0))
    arm("ArmFree", root, (-0.172, 0, tall - 0.06), (-0.2, -0.27, tall - 0.24), (-0.8, 0.3, -1), 0.265, (0.06, 0.05, 0.041), "cloth_coal", "leather", {"ahead": (0.35, -0.7, 0.5), "palm": (0.4, 0.2, 0.8), "thumb": 1, "curl": 0.22}, seed=9)
    shade(root, head.blushes)
