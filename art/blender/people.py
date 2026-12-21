"""The people of Lantern Bay. Bodies are modelled like clay: rounded lumps melted together,
smoothed, one material each. Faces are separate pieces so the game can act with them:
Head (turns), LidL/LidR (blink), BrowL/BrowR (move), Mouth (shape keys Smile, Open, Sad),
ArmL/ArmR (swing from the shoulder).

Usage: blender -b --factory-startup -P art/blender/people.py -- assets/models
Everyone stands at the origin and looks along -y (towards the hatch). Metres.
"""

import math
import os
import sys

import bpy
from mathutils import Matrix, Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit  # noqa: E402

FINE, COARSE = 0.0065, 0.013


def ball(at, size, turn=(0, 0, 0)):
    """An ellipsoid: centre and three radii."""
    return ("ball", at, size, turn)


def limb(start, end, r0, r1):
    """A tapered capsule."""
    return ("limb", start, end, r0, r1)


def clay(name, lumps, material, voxel=COARSE, smooth=6, origin=(0, 0, 0), parent=None):
    """Melts the lumps into one smooth mesh."""
    vertices, faces = [], []

    def add_sphere(centre, matrix, radius):
        first = len(vertices)
        rings, sides = 14, 20
        for r in range(rings + 1):
            for s in range(sides):
                a, b = math.pi * r / rings, 2 * math.pi * s / sides
                point = Vector((math.sin(a) * math.cos(b), math.sin(a) * math.sin(b), math.cos(a)))
                vertices.append(centre + matrix @ Vector((point.x * radius[0], point.y * radius[1], point.z * radius[2])))
        for r in range(rings):
            for s in range(sides):
                n = (s + 1) % sides
                faces.append((first + r * sides + s, first + (r + 1) * sides + s, first + (r + 1) * sides + n, first + r * sides + n))

    for lump in lumps:
        if lump[0] == "ball":
            _, at, size, turn = lump
            add_sphere(Vector(at), kit.placed((0, 0, 0), turn).to_3x3(), size if isinstance(size, tuple) else (size,) * 3)
        else:
            _, start, end, r0, r1 = lump
            start, end = Vector(start), Vector(end)
            steps = max(int((end - start).length / (min(r0, r1) * 0.45)), 2)
            for step in range(steps + 1):
                t = step / steps
                add_sphere(start.lerp(end, t), Matrix.Identity(3), (r0 + (r1 - r0) * t,) * 3)
    data = bpy.data.meshes.new(name)
    data.from_pydata(vertices, [], faces)
    item = bpy.data.objects.new(name, data)
    bpy.context.scene.collection.objects.link(item)
    bpy.context.view_layer.objects.active = item
    melt = item.modifiers.new("melt", "REMESH")
    melt.mode, melt.voxel_size, melt.use_smooth_shade = "VOXEL", voxel, True
    soft = item.modifiers.new("soft", "SMOOTH")
    soft.factor, soft.iterations = 0.6, smooth * (5 if voxel >= COARSE else 2)
    slim = item.modifiers.new("slim", "DECIMATE")
    slim.ratio = 0.16
    depsgraph = bpy.context.evaluated_depsgraph_get()
    result = bpy.data.meshes.new_from_object(item.evaluated_get(depsgraph))
    bpy.data.objects.remove(item)
    result.name = name
    result.transform(Matrix.Translation(-Vector(origin)))
    layer = result.uv_layers.new(name="UVMap")
    for loop in result.loops:
        spot = result.vertices[loop.vertex_index].co
        layer.data[loop.index].uv = (spot.x + spot.y * 0.7, spot.z)
    for polygon in result.polygons:
        polygon.use_smooth = True
    result.materials.clear()
    result.materials.append(kit.material(material))
    base = Vector(parent["origin"]) if parent else Vector((0, 0, 0))
    made = kit.instance(name, result, Vector(origin) - base, parent=parent)
    made["origin"] = tuple(origin)
    return made


def face_mouth(head, at, wide, material):
    """A soft line for a mouth with three shape keys."""
    origin = Vector(head["origin"])
    steps, sides = 14, 8

    def points(smile, opened, narrow):
        ring = []
        for s in range(steps + 1):
            t = s / steps * 2 - 1
            curve = smile * (t * t - 0.35)
            thick = 0.0042 * (1 - 0.75 * t * t)
            gape = opened * (1 - t * t)
            back = 0.36 * (t * wide * narrow) ** 2 / 0.05
            for k in range(sides):
                a = 2 * math.pi * k / sides
                up = math.sin(a)
                ring.append(Vector((t * wide * narrow, back + math.cos(a) * 0.004, curve + up * thick + (up * gape))))
        return ring

    base = points(0.002, 0.0, 1.0)
    faces = []
    for s in range(steps):
        for k in range(sides):
            n = (k + 1) % sides
            faces.append((s * sides + k, s * sides + n, (s + 1) * sides + n, (s + 1) * sides + k))
    data = bpy.data.meshes.new("Mouth")
    data.from_pydata(base, [], faces)
    data.materials.append(kit.material(material))
    for polygon in data.polygons:
        polygon.use_smooth = True
    item = kit.instance("Mouth", data, Vector(at) - origin, parent=head)
    item.shape_key_add(name="Basis")
    for name, shape in (("Smile", points(0.017, 0.002, 1.12)), ("Open", points(0.003, 0.013, 0.8)), ("Sad", points(-0.011, 0.0, 0.92))):
        key = item.shape_key_add(name=name)
        for index, spot in enumerate(shape):
            key.data[index].co = spot


def eyes(head, at_y, height, apart, size, iris, skin, brow, brow_thick=0.008):
    origin = Vector(head["origin"])
    for side, tag in ((-1, "R"), (1, "L")):
        spot = Vector((side * apart, at_y, height))
        eye = kit.Part("Eye" + tag)
        eye.lathe([(0, -size)] + [(math.cos(a) * size, math.sin(a) * size) for a in (math.pi * (s / 10 - 0.5) for s in range(1, 10))] + [(0, size)], (0, 0, 0), "eye_white", 16)
        eye.lathe([(0.0, 0.0012), (size * 0.7, -0.0022), (size * 0.72, -0.0042)][::-1], (0, -size * 0.985 + 0.001, 0), iris, 18, (90, 0, 0))
        eye.lathe([(0.0, 0.0022), (size * 0.4, 0.0009)][::-1], (0, -size * 0.99, 0), "eye_pupil", 14, (90, 0, 0))
        eye.lathe([(0.0, 0.0034), (size * 0.15, 0.0024)][::-1], (-size * 0.2, -size * 0.985, size * 0.22), "eye_spark", 10, (90, 0, 0))
        eye.done(spot - origin, parent=head)
        lid = kit.Part("Lid" + tag)
        r = size * 1.09
        lid.lathe([(math.cos(a) * r, math.sin(a) * r) for a in (math.pi * 0.5 * s / 8 for s in range(8))] + [(0, r)], (0, 0, 0), skin, 18)
        lid.done(spot - origin, (28, 0, 0), parent=head)
        ridge = kit.Part("Brow" + tag)
        ridge.tube([(side * (t * 0.034 - 0.017), 0.012 * t * t, 0.006 * math.sin(math.pi * t)) for t in (s / 6 for s in range(7))], brow_thick, brow, 8, 0.55)
        ridge.done(spot + Vector((0, -size * 0.9, size + 0.014)) - origin, parent=head)


def arm(name, side, shoulder, elbow, hand, thick, sleeve, skin, body):
    """An arm that swings around the shoulder."""
    fingers = Vector(hand)
    down = (fingers - Vector(elbow)).normalized()
    piece = clay(name, [limb(shoulder, elbow, thick, thick * 0.86), limb(elbow, fingers - down * 0.05, thick * 0.84, thick * 0.66)], sleeve, COARSE, 5, shoulder, body)
    clay(name + "Hand", [
        limb(fingers - down * 0.06, fingers, 0.024, 0.026), ball(fingers + down * 0.025, (0.032, 0.022, 0.034)),
        limb(fingers + down * 0.03 + Vector((-0.018, 0, 0)), fingers + down * 0.085 + Vector((-0.016, -0.012, 0)), 0.0105, 0.009),
        limb(fingers + down * 0.03, fingers + down * 0.095 + Vector((0, -0.012, 0)), 0.0105, 0.009),
        limb(fingers + down * 0.03 + Vector((0.018, 0, 0)), fingers + down * 0.085 + Vector((0.017, -0.012, 0)), 0.0105, 0.009),
        limb(fingers + Vector((-side * 0.02, -0.01, 0)), fingers + down * 0.045 + Vector((-side * 0.042, -0.02, 0)), 0.011, 0.009),
    ], skin, FINE, 4, fingers, piece)


def head_lumps(z, wide, high, nose, chin, cheeks, neck):
    """Skull, jaw, cheeks, nose, ears, neck around the centre height z."""
    lumps = [
        ball((0, 0.012, z + 0.03), (wide, wide * 1.12, high)),
        ball((0, -0.012, z - 0.035), (wide * 0.86, wide * 0.94, high * 0.82)),
        ball((0, -0.045 - chin * 0.2, z - high * 0.8), (0.036 + chin * 0.3, 0.034, 0.028)),
        limb((0, 0.02, z - high * 1.55), (0, 0.012, z - high * 0.5), neck, neck * 0.94),
        ball((0, -wide * 1.1, z - 0.012), (nose * 0.8, nose * 1.0, nose * 0.78)),
        limb((0, -wide * 1.0, z + 0.022), (0, -wide * 1.12, z - 0.008), nose * 0.42, nose * 0.66),
    ]
    for side in (-1, 1):
        lumps.append(ball((side * wide * 0.5, -wide * 0.72, z - 0.03), (cheeks, cheeks * 0.8, cheeks * 0.88)))
        lumps.append(ball((side * wide * 1.0, 0.012, z - 0.002), (0.012, 0.022, 0.031), (0, 0, side * 14)))
        lumps.append(ball((side * nose * 0.72, -wide * 1.02, z - 0.02), nose * 0.42))
    return lumps


def torso(tall, shoulders, belly, cloth, body, long_skirt=False):
    """From hem to collar. tall: height of the shoulders."""
    hip = tall * 0.6
    lumps = [
        limb((-shoulders + 0.05, 0.015, tall - 0.035), (shoulders - 0.05, 0.015, tall - 0.035), 0.062, 0.062),
        ball((0, 0.0, tall - 0.16), (shoulders * 0.86, 0.125, 0.17)),
        ball((0, -belly * 0.35, tall - 0.33), (shoulders * 0.78 + belly * 0.3, 0.13 + belly * 0.5, 0.17)),
        ball((0, 0, hip), (shoulders * 0.82 + belly * 0.2, 0.14 + belly * 0.3, 0.15)),
        limb((0, 0.015, tall - 0.02), (0, 0.012, tall + 0.035), 0.066, 0.058),
    ]
    if long_skirt:
        for step in range(7):
            t = step / 6
            lumps.append(ball((0, 0, hip * (1 - t) + 0.12 * t), (shoulders * 0.82 + 0.05 * t + belly * 0.2, 0.15 + 0.07 * t + belly * 0.3, 0.12)))
    return clay("Coat", lumps, cloth, COARSE, 6, (0, 0, 0), body)


def legs(tall, cloth, body, apart=0.085):
    hip = tall * 0.58
    lumps = []
    for side in (-1, 1):
        lumps.append(limb((side * apart, 0, hip), (side * apart, 0, 0.1), 0.085, 0.06))
    clay("Legs", lumps, cloth, COARSE, 4, (0, 0, 0), body)
    clay("Boots", [part for side in (-1, 1) for part in (limb((side * apart, 0.02, 0.05), (side * apart, -0.1, 0.045), 0.055, 0.048), limb((side * apart, 0.01, 0.05), (side * apart, 0.01, 0.2), 0.058, 0.066))], "boot", COARSE, 3, (0, 0, 0), body)


def buttons(body, tall, front, count, material="brass"):
    part = kit.Part("Buttons")
    for index in range(count):
        z = tall - 0.09 - index * 0.085
        part.lathe([(0, 0.004), (0.009, 0.003), (0.011, 0)][::-1], (0, front(z), z), material, 12, (90, 0, 0))
    part.done(parent=body)


def person(name):
    root = bpy.data.objects.new(name, None)
    bpy.context.scene.collection.objects.link(root)
    root["origin"] = (0, 0, 0)
    return root


def make_head(root, z, skin, lumps, pivot):
    head = clay("Head", lumps, skin, FINE, 7, (0, 0.012, pivot), root)
    return head


def marta():
    root = person("marta")
    tall = 1.3
    torso(tall, 0.225, 0.13, "cloth_rust", root, True)
    clay("Apron", [ball((0, -0.075, tall - 0.24), (0.15, 0.13, 0.13)), ball((0, -0.1, tall - 0.42), (0.21, 0.155, 0.17))] + [ball((0, -0.075, tall * 0.55 - 0.1 * s), (0.215 + 0.01 * s, 0.16 + 0.012 * s, 0.12)) for s in range(5)], "cloth_cream", COARSE, 6, (0, 0, 0), root)
    clay("Scarf", [limb((math.cos(a) * 0.082, 0.012 + math.sin(a) * 0.08, tall + 0.03), (math.cos(a + 0.5) * 0.082, 0.012 + math.sin(a + 0.5) * 0.08, tall + 0.026), 0.026, 0.026) for a in (0.5 * s for s in range(13))], "cloth_red", FINE, 5, (0, 0, 0), root)
    z = tall + 0.2
    head = make_head(root, z, "skin_rosy", head_lumps(z, 0.092, 0.108, 0.021, 0.02, 0.04, 0.055), tall + 0.05)
    eyes(head, -0.079, z + 0.012, 0.037, 0.0165, "iris_brown", "skin_rosy", "hair_grey")
    face_mouth(head, (0, -0.0965, z - 0.057), 0.033, "lip_rose")
    hair = [ball((0, 0.03, z + 0.055), (0.098, 0.1, 0.088)), ball((0, 0.075, z + 0.15), (0.05, 0.05, 0.045))]
    hair += [ball((side * 0.082, 0.0, z + 0.05), (0.024, 0.042, 0.055)) for side in (-1, 1)]
    hair += [limb((side * 0.01, -0.076, z + 0.105), (side * 0.085, -0.03, z + 0.07), 0.02, 0.017) for side in (-1, 1)]
    clay("Hair", hair, "hair_grey", FINE, 4, (0, 0.012, tall + 0.05), head)
    for side, tag in ((-1, "R"), (1, "L")):
        arm("Arm" + tag, side, (side * 0.225, 0.015, tall - 0.05), (side * 0.31, -0.03, tall - 0.3), (side * 0.2, -0.24, tall - 0.33), 0.057, "cloth_rust", "skin_rosy", root)


def child(name, x, cloth, hair_name, long_hair, tall):
    """One of the twins, inside the shared root."""
    root = person(name)
    torso(tall, 0.15, 0.04, cloth, root)
    legs(tall, "cloth_navy", root, 0.06)
    z = tall + 0.165
    lumps = head_lumps(z, 0.09, 0.1, 0.013, 0.0, 0.036, 0.038)
    head = make_head(root, z, "skin_fair", lumps, tall + 0.04)
    eyes(head, -0.078, z + 0.004, 0.037, 0.0185, "iris_green", "skin_fair", hair_name, 0.0055)
    face_mouth(head, (0, -0.0935, z - 0.052), 0.027, "lip_rose")
    hair = [ball((0, 0.02, z + 0.05), (0.1, 0.105, 0.088))]
    for index in range(7):
        a = -1.15 + index * 0.38
        hair.append(limb((math.sin(a) * 0.055, -0.045, z + 0.12), (math.sin(a) * 0.092, -0.088 + abs(a) * 0.035, z + 0.066 - abs(a) * 0.012), 0.02, 0.012))
    if long_hair:
        for side in (-1, 1):
            for step in range(6):
                hair.append(ball((side * (0.098 + 0.004 * step), 0.03, z + 0.0 - step * 0.032), (0.024 - step * 0.0016,) * 3))
    else:
        hair += [limb((0, 0.0, z + 0.12), (0.03, -0.03, z + 0.165), 0.018, 0.007), limb((0.02, 0.03, z + 0.12), (0.055, 0.02, z + 0.155), 0.016, 0.007)]
    clay("Hair", hair, hair_name, FINE, 3, (0, 0.012, tall + 0.04), head)
    clay("Scarf", [limb((math.cos(a) * 0.066, 0.012 + math.sin(a) * 0.064, tall + 0.022), (math.cos(a + 0.5) * 0.066, 0.012 + math.sin(a + 0.5) * 0.064, tall + 0.02), 0.024, 0.024) for a in (0.5 * s for s in range(13))] + [limb((0.03, -0.075, tall + 0.01), (0.05, -0.1, tall - 0.14), 0.022, 0.026)], "cloth_mustard" if long_hair else "cloth_teal", FINE, 4, (0, 0, 0), root)
    for side, tag in ((-1, "R"), (1, "L")):
        arm("Arm" + tag, side, (side * 0.145, 0.015, tall - 0.045), (side * 0.2, -0.01, tall - 0.22), (side * 0.16, -0.12, tall - 0.33), 0.04, cloth, "skin_fair", root)
    root.location.x = x
    return root


def twins():
    root = person("twins")
    # They stand on the crates in front of the hatch, or nobody would see them.
    for name, x, cloth, hair_name, long_hair, tall in (("Pim", -0.2, "cloth_mustard", "hair_copper", False, 1.0), ("Tove", 0.2, "cloth_teal", "hair_copper", True, 1.03)):
        one = child(name, x, cloth, hair_name, long_hair, tall)
        one.parent = root


def edvin():
    root = person("edvin")
    tall = 1.42
    torso(tall, 0.25, 0.05, "cloth_navy", root)
    legs(tall, "cloth_grey", root)
    clay("Collar", [limb((math.cos(a) * 0.088, 0.012 + math.sin(a) * 0.085, tall + 0.045), (math.cos(a + 0.5) * 0.088, 0.012 + math.sin(a + 0.5) * 0.085, tall + 0.045), 0.032, 0.032) for a in (0.5 * s for s in range(13))], "cloth_cream", FINE, 4, (0, 0, 0), root)
    z = tall + 0.215
    head = make_head(root, z, "skin_tan", head_lumps(z, 0.092, 0.115, 0.024, 0.05, 0.032, 0.062), tall + 0.05)
    eyes(head, -0.081, z + 0.012, 0.036, 0.0145, "iris_blue", "skin_tan", "hair_white", 0.0105)
    face_mouth(head, (0, -0.101, z - 0.062), 0.029, "lip_dark")
    beard = [ball((0, -0.035, z - 0.105), (0.068, 0.062, 0.05)), ball((0, -0.03, z - 0.14), (0.05, 0.05, 0.045))]
    beard += [limb((side * 0.088, 0.0, z - 0.02), (side * 0.06, -0.055, z - 0.09), 0.022, 0.028) for side in (-1, 1)]
    beard += [limb((side * 0.006, -0.112, z - 0.043), (side * 0.045, -0.088, z - 0.056), 0.0115, 0.009) for side in (-1, 1)]
    clay("Beard", beard, "hair_white", FINE, 3, (0, 0.012, tall + 0.05), head)
    cap = [ball((0, 0.02, z + 0.085), (0.103, 0.11, 0.07)), limb((-0.09, 0.02, z + 0.055), (0.09, 0.02, z + 0.055), 0.022, 0.022)]
    cap += [limb((math.cos(a) * 0.1, 0.018 + math.sin(a) * 0.105, z + 0.055), (math.cos(a + 0.4) * 0.1, 0.018 + math.sin(a + 0.4) * 0.105, z + 0.055), 0.019, 0.019) for a in (0.4 * s for s in range(16))]
    clay("Cap", cap, "cloth_rust", FINE, 4, (0, 0.012, tall + 0.05), head)
    clay("Hair", [ball((0, 0.055, z + 0.0), (0.092, 0.07, 0.07))], "hair_white", FINE, 3, (0, 0.012, tall + 0.05), head)
    buttons(root, tall - 0.02, lambda h: -0.142 - 0.02 * max(0, tall - 0.2 - h), 4)
    for side, tag in ((-1, "R"), (1, "L")):
        arm("Arm" + tag, side, (side * 0.25, 0.015, tall - 0.05), (side * 0.315, 0.02, tall - 0.33), (side * 0.26, -0.13, tall - 0.55), 0.06, "cloth_navy", "skin_tan", root)


def ada():
    root = person("ada")
    tall = 1.36
    torso(tall, 0.19, 0.03, "cloth_plum", root, True)
    clay("Collar", [ball((side * 0.036, -0.082, tall + 0.012), (0.044, 0.016, 0.024), (24, side * 22, side * 20)) for side in (-1, 1)], "cloth_cream", FINE, 3, (0, 0, 0), root)
    z = tall + 0.205
    head = make_head(root, z, "skin_deep", head_lumps(z, 0.086, 0.11, 0.0185, 0.02, 0.03, 0.043), tall + 0.05)
    eyes(head, -0.075, z + 0.01, 0.035, 0.0165, "iris_brown", "skin_deep", "hair_black", 0.006)
    face_mouth(head, (0, -0.0905, z - 0.058), 0.029, "lip_plum")
    hair = [ball((0, 0.03, z + 0.055), (0.102, 0.108, 0.092)), ball((0, 0.09, z + 0.11), (0.066, 0.066, 0.062))]
    for index in range(16):
        a = index * 2.4
        hair.append(ball((math.cos(a) * 0.08, 0.035 + math.sin(a) * 0.075, z + 0.09 + 0.03 * math.sin(index * 1.7)), 0.03))
    clay("Hair", hair, "hair_black", FINE, 2, (0, 0.012, tall + 0.05), head)
    glasses = kit.Part("Glasses")
    for side in (-1, 1):
        glasses.tube([(side * 0.036 + math.cos(a) * 0.026, -0.098 + 0.35 * (side * 0.036 + math.cos(a) * 0.026) ** 2 / 0.06, math.sin(a) * 0.022) for a in (2 * math.pi * s / 24 for s in range(25))], 0.0022, "brass", 6)
        glasses.tube([(side * 0.061, -0.078, 0.004), (side * 0.088, 0.0, 0.008)], 0.002, "brass", 6)
    glasses.tube([(-0.011, -0.0975, 0.004), (0, -0.1, 0.007), (0.011, -0.0975, 0.004)], 0.0022, "brass", 6)
    glasses.done(Vector((0, 0, z + 0.01)) - Vector(head["origin"]), parent=head)
    buttons(root, tall - 0.03, lambda h: -0.137, 4, "cloth_cream")
    for side, tag in ((-1, "R"), (1, "L")):
        arm("Arm" + tag, side, (side * 0.185, 0.015, tall - 0.045), (side * 0.25, -0.0, tall - 0.29), (side * 0.12, -0.21, tall - 0.27), 0.046, "cloth_plum", "skin_deep", root)


def anselm():
    root = person("anselm")
    tall = 1.38
    torso(tall, 0.195, 0.02, "cloth_grey", root)
    legs(tall, "cloth_navy", root)
    clay("Vest", [limb((side * 0.03, -0.075, tall - 0.08), (side * 0.06, -0.09, tall - 0.4), 0.05, 0.068) for side in (-1, 1)], "cloth_mustard", COARSE, 4, (0, 0, 0), root)
    clay("Tie", [ball((side * 0.024, -0.1, tall + 0.012), (0.022, 0.012, 0.015), (0, side * 12, 0)) for side in (-1, 1)] + [ball((0, -0.102, tall + 0.012), 0.009)], "cloth_red", 0.004, 2, (0, 0, 0), root)
    z = tall + 0.21
    head = make_head(root, z, "skin_pale", head_lumps(z, 0.084, 0.118, 0.0235, 0.03, 0.024, 0.045), tall + 0.05)
    eyes(head, -0.074, z + 0.014, 0.034, 0.0145, "iris_blue", "skin_pale", "hair_white", 0.0085)
    face_mouth(head, (0, -0.0905, z - 0.062), 0.027, "lip_dark")
    hair = [ball((0, 0.07, z + 0.02), (0.085, 0.055, 0.075))]
    hair += [ball((side * 0.083, 0.02, z + 0.04), (0.022, 0.045, 0.045)) for side in (-1, 1)]
    hair += [limb((side * 0.004, -0.098, z - 0.043), (side * 0.034, -0.08, z - 0.05), 0.0095, 0.006) for side in (-1, 1)]
    clay("Hair", hair, "hair_white", FINE, 3, (0, 0.012, tall + 0.05), head)
    chain = kit.Part("Chain")
    chain.tube([(-0.02, -0.158, tall - 0.27), (0.03, -0.16, tall - 0.3), (0.075, -0.14, tall - 0.28)], 0.003, "brass", 6)
    chain.lathe([(0, 0.006), (0.018, 0.005), (0.02, 0)][::-1], (0.078, -0.14, tall - 0.285), "brass", 18, (90, 0, 0))
    chain.done(parent=root)
    for side, tag in ((-1, "R"), (1, "L")):
        arm("Arm" + tag, side, (side * 0.19, 0.015, tall - 0.045), (side * 0.25, 0.01, tall - 0.31), (side * 0.07, -0.2, tall - 0.36), 0.048, "cloth_grey", "skin_pale", root)


def ines():
    root = person("ines")
    tall = 1.41
    torso(tall, 0.215, 0.05, "cloth_white", root)
    legs(tall, "cloth_navy", root)
    clay("Scarf", [limb((math.cos(a) * 0.078, 0.012 + math.sin(a) * 0.076, tall + 0.03), (math.cos(a + 0.5) * 0.078, 0.012 + math.sin(a + 0.5) * 0.076, tall + 0.03), 0.026, 0.026) for a in (0.5 * s for s in range(13))], "cloth_navy", FINE, 4, (0, 0, 0), root)
    z = tall + 0.21
    head = make_head(root, z, "skin_olive", head_lumps(z, 0.089, 0.111, 0.0195, 0.035, 0.032, 0.05), tall + 0.05)
    eyes(head, -0.077, z + 0.01, 0.036, 0.016, "iris_brown", "skin_olive", "hair_black", 0.0075)
    face_mouth(head, (0, -0.094, z - 0.06), 0.032, "lip_rose")
    hair = [ball((0, 0.045, z + 0.02), (0.098, 0.082, 0.1))]
    hair += [ball((side * 0.09, 0.01, z - 0.03), (0.026, 0.045, 0.07)) for side in (-1, 1)]
    hair += [limb((side * 0.03, -0.08, z + 0.09), (side * 0.09, -0.025, z + 0.03), 0.017, 0.02) for side in (-1, 1)]
    clay("Hair", hair, "hair_silver", FINE, 3, (0, 0.012, tall + 0.05), head)
    clay("Cap", [ball((0, 0.012, z + 0.118), (0.112, 0.118, 0.034)), ball((0, 0.01, z + 0.092), (0.095, 0.1, 0.03))], "cloth_white", FINE, 3, (0, 0.012, tall + 0.05), head)
    clay("CapBand", [limb((math.cos(a) * 0.094, 0.012 + math.sin(a) * 0.1, z + 0.088), (math.cos(a + 0.4) * 0.094, 0.012 + math.sin(a + 0.4) * 0.1, z + 0.088), 0.013, 0.013) for a in (0.4 * s for s in range(16))] + [ball((0, -0.105, z + 0.078), (0.066, 0.036, 0.008), (16, 0, 0))], "cloth_navy", 0.005, 3, (0, 0.012, tall + 0.05), head)
    buttons(root, tall - 0.02, lambda h: -0.139 - 0.03 * max(0, tall - 0.2 - h), 5)
    for side, tag in ((-1, "R"), (1, "L")):
        arm("Arm" + tag, side, (side * 0.215, 0.015, tall - 0.045), (side * 0.3, 0.01, tall - 0.3), (side * 0.24, -0.15, tall - 0.46), 0.053, "cloth_white", "skin_olive", root)


def main():
    kit.begin()
    for make in (marta, twins, edvin, ada, anselm, ines):
        make()
    for item in bpy.data.objects:
        if "origin" in item:
            del item["origin"]
    kit.export("people")


main()
