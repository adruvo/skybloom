"""What every person is built on: the root, the shape of the upper body, legs, a scarf."""

import math

import bpy

import kit
from figures.clay import attach, ball, clay, limb
from figures.cloth import Garment, drape, roll


def person(name):
    root = bpy.data.objects.new(name, None)
    bpy.context.scene.collection.objects.link(root)
    root["origin"] = (0, 0, 0)
    return root


def bust(tall, shoulder, chest, bend=0.0, neck=0.066):
    """Rings from the ribs up to the neck. bend: how far the back is rounded forward."""
    return [
        (tall - 0.15, shoulder * 0.9, chest, -bend * 0.35, 2.4),
        (tall - 0.075, shoulder * 0.985, chest * 0.9, -bend * 0.6, 2.5),
        (tall - 0.03, shoulder * 0.93, chest * 0.74, -bend * 0.75, 2.4),
        (tall + 0.004, shoulder * 0.68, chest * 0.64, -bend * 0.88, 2.2),
        (tall + 0.032, neck * 1.32, neck * 1.24, -bend, 2.0),
        (tall + 0.056, neck, neck * 0.98, -bend, 2.0),
    ]


def finish(part, body):
    return attach(part.name, part.mesh_data(), (0, 0, 0), body)


def legs(body, hip, cloth, apart, thick, size=1.0, seat=None):
    """Trousers with a crease at the knee, and boots with a sole. seat: half width and depth of the
    trousers at the hip, for whoever wears a coat open."""
    part = kit.Part("Legs")
    for side in (-1, 1):
        x = side * apart
        rings = [(0.1, thick * 0.8, thick * 0.86, 0.01, 2.1, x), (0.2, thick * 0.74, thick * 0.8, 0.01, 2.1, x), (hip * 0.5, thick * 0.84, thick * 0.92, -0.008, 2.1, x), (hip * 0.8, thick, thick * 1.06, 0, 2.1, x), (hip, thick * 1.05, thick * 1.15, 0, 2.2, x * 0.95)]
        Garment(rings, drape(0.007, side * 3.0, 0.05, hip * 1.4, 0.35)).lay(part, cloth)
    if seat:
        wide, deep = seat
        Garment([(hip - 0.075, wide * 0.96, deep * 0.96, 0, 2.4), (hip, wide, deep, 0, 2.4), (hip + 0.12, wide, deep, 0, 2.2)]).lay(part, cloth)
    finish(part, body)
    lumps = []
    for side in (-1, 1):
        x = side * apart
        lumps += [limb((x, 0.03 * size, 0.05), (x * 1.12, -0.12 * size, 0.045), 0.05 * size, 0.047 * size), limb((x, 0.012, 0.06), (x, 0.012, 0.17), 0.052 * size, 0.06 * size), ball((x * 1.06, -0.05 * size, 0.018), (0.054 * size, 0.135 * size, 0.02))]
    clay("Boots", lumps, "boot", 0.009, 3, (0, 0, 0), body)


def scarf(body, material, tall, around, thick, tail, seed, bend=0.0):
    part = kit.Part("Scarf")
    roll(part, material, (0, -bend, tall + 0.012), around, thick, 0.012, 2, seed)
    rows = []
    x, y, z = tail
    for r in range(13):
        t = r / 12
        rows.append([(x + (c / 7 - 0.5) * 0.066 + 0.012 * math.sin(t * 4 + seed), y - 0.016 - 0.012 * math.sin(math.pi * c / 7) - 0.01 * math.sin(t * 5 + c), tall + 0.012 - z * t) for c in range(8)])
    part.sheet([row for row in rows[::-1]], material)
    part.sheet([[(px, py + 0.012, pz) for px, py, pz in row[::-1]] for row in rows[::-1]], material)
    return finish(part, body)
