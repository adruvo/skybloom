"""The shell itself in its parts, radius 1, and the stars that go into it."""

import math
import random

import bmesh
import kit
from mathutils import Matrix


def half_shell(name, up):
    """Half a casing of radius 1: pressed paper with a rim. up: the lid, opening down."""
    part = kit.Part(name)
    steps, sign = 18, 1 if up else -1
    profile = []
    for s in range(steps + 1):
        a = math.pi / 2 * (1 - s / steps)
        profile.append((math.cos(a) * 1.0 if s else 0.0, sign * math.sin(a) * 1.0))
    outer = profile[:-1] + [(1.0, sign * 0.03), (1.0, 0.0)]
    inner = [(0.955, 0.0)]
    for s in range(1, steps + 1):
        a = math.pi / 2 * s / steps
        inner.append((math.cos(a) * 0.955 if s < steps else 0.0, sign * math.sin(a) * 0.955))
    if up:
        outer, inner = outer[::-1], inner[::-1]
        part.lathe(outer, (0, 0, 0), "kraft", 64)
        part.lathe(inner, (0, 0, 0), "lining", 64)
        part.lathe([(1.0, 0.0), (0.955, 0.0)][::-1], (0, 0, 0), "paper", 64)
    else:
        part.lathe(outer, (0, 0, 0), "kraft", 64)
        part.lathe(inner, (0, 0, 0), "lining", 64)
        part.lathe([(1.0, 0.0), (0.955, 0.0)], (0, 0, 0), "paper", 64)
    part.done()


def build_shell():
    half_shell("BowlLower", False)
    half_shell("BowlUpper", True)
    plate = kit.Part("Plate")
    plate.lathe([(0, -0.012), (0.94, -0.012), (0.95, 0), (0.94, 0.004), (0, 0.0)], (0, 0, 0), "paper", 64)
    plate.done()
    ball = kit.Part("Ball")
    ball.lathe([(0.0 if s in (0, 24) else math.sin(math.pi * s / 24), -math.cos(math.pi * s / 24)) for s in range(25)], (0, 0, 0), "kraft", 48)
    for k in range(3):
        a = k * math.pi / 3
        ball.tube([(math.cos(a) * math.cos(t) * 1.012, math.sin(a) * math.cos(t) * 1.012, math.sin(t) * 1.012) for t in (2 * math.pi * s / 40 for s in range(41))], 0.012, "rope", 6)
    ball.lathe([(0.12, 0.985), (0.12, 1.03), (0.09, 1.04), (0, 1.04)], (0, 0, 0), "paper", 20)
    ball.done()
    strip = kit.Part("Strip")
    rows = []
    for s in range(33):
        a = 2 * math.pi * s / 32
        rows.append([(math.cos(a) * math.cos(w) * 1.0, math.sin(w) * 1.0, math.sin(a) * math.cos(w) * 1.0) for w in (-0.16, -0.08, 0, 0.08, 0.16)])
    strip.sheet(rows, "paper", 1.0)
    strip.done()
    grain = kit.Part("Grain")
    grain.lathe([(0, -0.5), (0.22, -0.25), (0.28, 0), (0.2, 0.28), (0, 0.5)], (0, 0, 0), "hull", 7)
    grain.done()


def _rough(piece, rng, amount):
    for vert in piece.verts:
        vert.co *= 1 + rng.uniform(-amount, amount)


def _solid(name, piece):
    part = kit.Part("Pellet" + name)
    part.solid(piece, "star_white")
    part.done()


def _ball(detail, rng, amount):
    piece = bmesh.new()
    bmesh.ops.create_icosphere(piece, subdivisions=detail, radius=1.0)
    _rough(piece, rng, amount)
    return piece


def _pressed(rng, radius, high, sides, rim=0.12):
    """Powder pressed in a tube and pushed out: straight sides and a crumbled edge."""
    piece = bmesh.new()
    bmesh.ops.create_cone(piece, cap_ends=True, segments=sides, radius1=radius, radius2=radius, depth=high)
    ends = [e for e in piece.edges if abs(e.verts[0].co.z - e.verts[1].co.z) < 1e-5]
    bmesh.ops.bevel(piece, geom=ends, offset=rim, segments=2, profile=0.5, affect="EDGES")
    _rough(piece, rng, 0.022)
    return piece


def build_pellets():
    """The stars before they burn, about as large as a ball of radius 1, y up in the game.
    Shape tells the family apart where colour does not."""
    rng = random.Random(11)
    cube = bmesh.new()
    bmesh.ops.create_cube(cube, size=1.5)
    bmesh.ops.bevel(cube, geom=cube.edges[:], offset=0.15, segments=2, profile=0.6, affect="EDGES")
    _rough(cube, rng, 0.035)
    _solid("Cube", cube)
    _solid("Ball", _ball(3, rng, 0.035))
    lump = _ball(2, rng, 0.17)
    bmesh.ops.scale(lump, vec=(1.05, 0.9, 0.75), verts=lump.verts)
    _solid("Lump", lump)
    _solid("Barrel", _pressed(rng, 0.78, 1.5, 18))
    rod = _pressed(rng, 0.46, 2.3, 12)
    bmesh.ops.rotate(rod, matrix=Matrix.Rotation(math.pi / 2, 3, "X"), verts=rod.verts)
    _solid("Rod", rod)
    chip = _pressed(rng, 1.05, 0.5, 7, 0.1)
    _solid("Chip", chip)
    cross = _pressed(rng, 0.86, 1.35, 20)
    for turn in (0, math.pi / 2):
        for side in (-0.13, 0.13):
            bmesh.ops.bisect_plane(cross, geom=cross.verts[:] + cross.edges[:] + cross.faces[:], plane_co=(math.cos(turn) * side, math.sin(turn) * side, 0), plane_no=(math.cos(turn), math.sin(turn), 0))
    for vert in cross.verts:
        near = min(abs(vert.co.x), abs(vert.co.y))
        if vert.co.z > 0.4 and near < 0.12:
            vert.co.z = 0.28
    _solid("Cross", cross)
    grains = bmesh.new()
    for index in range(26):
        high = 1 - 2 * (index + 0.5) / 26
        a, flat = index * 2.39996, math.sqrt(1 - high * high)
        bit = bmesh.ops.create_icosphere(grains, subdivisions=1, radius=rng.uniform(0.26, 0.36))
        bmesh.ops.translate(grains, vec=(math.cos(a) * flat * 0.72, math.sin(a) * flat * 0.72, high * 0.72), verts=bit["verts"])
    _solid("Grains", grains)
    tube = kit.Part("PelletTube")
    tube.lathe([(0, -1.1), (0.5, -1.1), (0.5, 1.1), (0.34, 1.1), (0.34, 0.5), (0, 0.45)], (0, 0, 0), "star_white", 16, (90, 0, 0))
    tube.done()
    seal = kit.Part("PelletSeal")
    seal.lathe([(0, -0.1), (0.94, -0.1), (1.0, -0.02), (0.94, 0.06), (0, 0.06)], (0, 0, 0), "star_white", 28)
    seal.done()
    # The round bead that counts on the wheel.
    bead = kit.Part("Star")
    bead.lathe([(0.0 if s in (0, 12) else math.sin(math.pi * s / 12), -math.cos(math.pi * s / 12)) for s in range(13)], (0, 0, 0), "star_white", 20)
    bead.done()
