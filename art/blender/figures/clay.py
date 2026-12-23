"""Rounded lumps melted together like clay: heads, hair, hands. Plus the shading that is
baked into the vertex colours of a finished person (contact shadows and blush)."""

import math

import bpy
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree

import kit

SHADE_REACH = 0.13
SHADE_RAYS = 40
# Hair is thousands of small faces close together: fewer rays do.
HAIR_RAYS = 36
CLOTH_SHADE = (0.16, 0.13, 0.2)
# Vertex colours only darken, so a surface with pale marks is tinted here and the marks lift it.
TINTED = {"crust": (0.6, 0.36, 0.17)}
SKIN_SHADE = (0.45, 0.25, 0.2)


def ball(at, size, turn=(0, 0, 0)):
    """An ellipsoid: centre and three radii."""
    return ("ball", at, size, turn)


def limb(start, end, r0, r1):
    """A tapered capsule."""
    return ("limb", start, end, r0, r1)


def lock(points, r0, r1, flat=1.0):
    """A strand of hair or cloth: a tapered capsule through several points."""
    points = [Vector(p) for p in points]
    parts = []
    count = len(points) - 1
    for index in range(count):
        a, b = index / count, (index + 1) / count
        parts.append(("limb", points[index], points[index + 1], r0 + (r1 - r0) * a, r0 + (r1 - r0) * b, flat))
    return parts


def bow(start, middle, end, steps=6):
    """Points on a bent line through three points."""
    start, middle, end = Vector(start), Vector(middle), Vector(end)
    pull = middle * 2 - (start + end) * 0.5
    return [start * (1 - t) ** 2 + pull * 2 * t * (1 - t) + end * t * t for t in (s / steps for s in range(steps + 1))]


def clay(name, lumps, material, voxel, smooth=4, origin=(0, 0, 0), parent=None, keep=0.3):
    """Melts the lumps into one smooth mesh with its pivot at `origin` (world)."""
    vertices, faces = [], []
    for lump in lumps:
        if lump[0] == "ball":
            _, at, size, turn = lump
            _sphere(vertices, faces, Vector(at), kit.placed((0, 0, 0), turn).to_3x3(), size if isinstance(size, tuple) else (size,) * 3)
            continue
        start, end, r0, r1 = Vector(lump[1]), Vector(lump[2]), lump[3], lump[4]
        flat = lump[5] if len(lump) > 5 else 1.0
        steps = max(int((end - start).length / (min(r0, r1) * 0.45)), 2)
        for step in range(steps + 1):
            t = step / steps
            r = r0 + (r1 - r0) * t
            _sphere(vertices, faces, start.lerp(end, t), Matrix.Identity(3), (r, r * flat, r))
    data = bpy.data.meshes.new(name)
    data.from_pydata(vertices, [], faces)
    item = bpy.data.objects.new(name, data)
    bpy.context.scene.collection.objects.link(item)
    melt = item.modifiers.new("melt", "REMESH")
    melt.mode, melt.voxel_size, melt.use_smooth_shade = "VOXEL", voxel, True
    soft = item.modifiers.new("soft", "SMOOTH")
    soft.factor, soft.iterations = 0.6, smooth
    slim = item.modifiers.new("slim", "DECIMATE")
    slim.ratio = keep
    result = bpy.data.meshes.new_from_object(item.evaluated_get(bpy.context.evaluated_depsgraph_get()))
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
    return attach(name, result, origin, parent)


def attach(name, data, origin, parent):
    """An object with its pivot at a world place, below another one."""
    base = Vector(parent["origin"]) if parent else Vector((0, 0, 0))
    made = kit.instance(name, data, Vector(origin) - base, parent=parent)
    made["origin"] = tuple(origin)
    return made


def _sphere(vertices, faces, centre, matrix, radius):
    first = len(vertices)
    rings, sides = 14, 20
    for r in range(rings + 1):
        for s in range(sides):
            a, b = math.pi * r / rings, 2 * math.pi * s / sides
            point = Vector((math.sin(a) * math.cos(b) * radius[0], math.sin(a) * math.sin(b) * radius[1], math.cos(a) * radius[2]))
            vertices.append(centre + matrix @ point)
    for r in range(rings):
        for s in range(sides):
            n = (s + 1) % sides
            faces.append((first + r * sides + s, first + (r + 1) * sides + s, first + (r + 1) * sides + n, first + r * sides + n))


# The free arm goes anywhere, so it leaves no shadow on the body and takes along only a little.
MOVING = ("ArmFree", "ForeFree", "CuffFree")
MOVING_SHADE = 0.2


def shade(root, blushes=()):
    """Writes contact shadow and blush into the vertex colours of everything below root.
    A blush is (place, radius, colour, strength) and touches skin, or what a fifth value
    names, like the flour in the cuts of a loaf."""
    bpy.context.view_layer.update()
    pieces = [item for item in root.children_recursive if item.type == "MESH"]
    points, faces = [], []
    for item in pieces:
        if item.name.startswith(MOVING):
            continue
        first = len(points)
        points += [item.matrix_world @ v.co for v in item.data.vertices]
        faces += [[first + i for i in p.vertices] for p in item.data.polygons]
    tree = BVHTree.FromPolygons(points, faces)
    many, few = _rays(SHADE_RAYS), _rays(HAIR_RAYS)
    for item in pieces:
        is_hair = item.data.materials[0].name.startswith("hair_")
        _shade_piece(item, tree, few if is_hair else many, blushes)


def _rays(count):
    """Directions over a half ball."""
    rays = []
    for index in range(count):
        up = 1 - (index + 0.5) / count
        turn = index * 2.399963
        flat = math.sqrt(1 - up * up)
        rays.append(Vector((math.cos(turn) * flat, math.sin(turn) * flat, up)))
    return rays


def _shade_piece(item, tree, rays, blushes):
    data = item.data
    surface = {}
    for polygon in data.polygons:
        for index in polygon.vertices:
            surface[index] = data.materials[polygon.material_index].name
    colours = data.color_attributes.new("Shade", "FLOAT_COLOR", "POINT")
    data.color_attributes.active_color = colours
    turn = item.matrix_world.to_3x3()
    depth = MOVING_SHADE if item.name.startswith(MOVING) else 1.0
    for vertex in data.vertices:
        spot = item.matrix_world @ vertex.co
        normal = (turn @ vertex.normal).normalized()
        frame = normal.to_track_quat("Z", "Y").to_matrix()
        dark = weight = 0.0
        for ray in rays:
            weight += ray.z
            hit = tree.ray_cast(spot + normal * 0.003, frame @ ray, SHADE_REACH)
            if hit[0] is not None:
                dark += ray.z * (1 - hit[3] / SHADE_REACH) ** 0.7
        dark = min(dark / weight * 1.25, 1.0) ** 1.15 * depth
        material = surface.get(vertex.index, "")
        tint = SKIN_SHADE if material.startswith("skin_") else CLOTH_SHADE
        colour = [base * (1 + (c - 1) * dark) for base, c in zip(TINTED.get(material, (1, 1, 1)), tint)]
        for place, radius, hue, strength, *only in blushes:
            if not material.startswith(only[0] if only else "skin_"):
                continue
            near = max(1 - (spot - Vector(place)).length / radius, 0.0)
            near = near * near * (3 - 2 * near) * strength
            colour = [c * (1 + (h - 1) * near) for c, h in zip(colour, hue)]
        colours.data[vertex.index].color = (*colour, 1.0)
