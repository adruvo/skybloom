"""Chairs for a show. The town brings a few to every one; at Midsummer there are Mr Holm's hundred,
in rows, out of cellars, the school and, two of them, the prison."""

import math

import kit

TOP = 1.55
SEAT = 0.44
FEW = 12


def folding(part, place, wood):
    """The kind that is carried under an arm: crossed legs, slats, and it makes a noise."""
    for side in (-0.19, 0.19):
        part.tube([place @ kit.Vector(p) for p in ((side, -0.2, 0.0), (side, 0.17, 0.5), (side, 0.24, 0.84))], 0.014, wood, 4)
        part.tube([place @ kit.Vector(p) for p in ((side * 0.9, 0.2, 0.0), (side * 0.9, -0.2, SEAT))], 0.013, wood, 4)
    for y in (-0.16, -0.06, 0.04, 0.14):
        _board(part, place, (0.4, 0.075, 0.016), (0, y, SEAT), wood)
    for z in (0.68, 0.79):
        _board(part, place, (0.4, 0.016, 0.07), (0, 0.205 + (z - 0.68) * 0.2, z), wood)


def kitchen(part, place, wood):
    """Four legs, a seat and a back with three bars."""
    for x in (-0.18, 0.18):
        _board(part, place, (0.034, 0.034, SEAT), (x, -0.18, SEAT / 2), wood)
        _board(part, place, (0.034, 0.034, 0.9), (x, 0.18, 0.45), wood)
    _board(part, place, (0.42, 0.42, 0.028), (0, 0, SEAT), wood)
    for z, high in ((0.6, 0.03), (0.72, 0.03), (0.86, 0.075)):
        _board(part, place, (0.36, 0.018, high), (0, 0.18, z), wood)


def _board(part, place, size, at, wood):
    piece = kit.bmesh.new()
    kit.bmesh.ops.create_cube(piece, size=1.0)
    kit.bmesh.ops.scale(piece, vec=size, verts=piece.verts)
    kit.bmesh.ops.translate(piece, vec=at, verts=piece.verts)
    piece.transform(place)
    part.solid(piece, wood)


def row_places():
    """From the end of the pier back to the land, left of where people stand. The aisle along the
    rail stays free."""
    for index in range(100):
        row, seat = divmod(index, 6)
        yield -4.35 + seat * 0.92, 18.4 - row * 1.55


def build(rng):
    """Everybody sits with the back to the town."""
    woods = ("oak", "dark_oak", "boards_white", "paint_blue", "oak", "paint_green")
    parts = {"ChairsFew": [], "ChairsAll": []}
    for index, (x, y) in enumerate(row_places()):
        turn = math.radians(180 + rng.uniform(-7, 7))
        place = kit.Matrix.Translation((x + rng.uniform(-0.05, 0.05), y + rng.uniform(-0.06, 0.06), TOP)) @ kit.Matrix.Rotation(turn, 4, "Z")
        make = folding if index < FEW or rng.random() < 0.45 else kitchen
        chair = (make, place, "oak" if index < FEW else rng.choice(woods))
        parts["ChairsAll"].append(chair)
        if index < FEW:
            parts["ChairsFew"].append(chair)
    for name, chairs in parts.items():
        part = kit.Part(name)
        for make, place, wood in chairs:
            make(part, place, wood)
        part.done()
