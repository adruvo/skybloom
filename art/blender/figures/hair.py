"""Hair as combed locks. A lock is a flat, grooved strand that tapers to a point; a hairstyle
is where its locks start, over what they lie and where they end."""

import math

import numpy as np
from mathutils import Vector

import kit
from figures.clay import attach
from figures.form import ways

OUTSIDE = 8
AROUND = 10
STEPS = 7
GROOVES = 2


def curve(points, steps=STEPS):
    """A smooth line through all points (Catmull-Rom)."""
    points = [Vector(p) for p in points]
    points = [points[0] * 2 - points[1]] + points + [points[-1] * 2 - points[-2]]
    line = []
    parts = len(points) - 3
    for index in range(steps + 1):
        whole = min(index / steps * parts, parts - 1e-6)
        i = int(whole)
        t = whole - i
        a, b, c, d = points[i:i + 4]
        line.append(0.5 * (b * 2 + (c - a) * t + (a * 2 - b * 5 + c * 4 - d) * t * t + (b * 3 - a - c * 3 + d) * t * t * t))
    return line


def lock(part, points, wide, thick, name, root=0.75, tip=0.06, steps=STEPS, middle=(0, 0.012, 0.02), belly=0.35):
    """wide, thick: half measures at the fullest place, `belly` of the way along. The flat side
    turns to the middle of the head."""
    line = curve(points, steps)
    middle = Vector(middle)
    rows, side = [], None
    for index, spot in enumerate(line):
        ahead = (line[min(index + 1, steps)] - line[max(index - 1, 0)]).normalized()
        out = spot - middle
        out = (out - ahead * out.dot(ahead)).normalized()
        across = ahead.cross(out)
        if side is not None and across.dot(side) < 0:
            across = -across
        side = across
        t = index / steps
        if t < belly:
            full = root + (1 - root) * math.sin(math.pi / 2 * t / belly)
        else:
            full = tip + (1 - tip) * math.cos(math.pi / 2 * (t - belly) / (1 - belly)) ** 0.8
        row = []
        for s in range(AROUND + 1):
            # Eight faces outside, where the grooves are, two below.
            a = math.pi * s / OUTSIDE if s <= OUTSIDE else math.pi + math.pi * (s - OUTSIDE) / (AROUND - OUTSIDE)
            x, y = math.cos(a), math.sin(a)
            groove = 1 + (0.16 * math.cos(x * math.pi * GROOVES) if y > 0 else 0)
            row.append(spot + across * x * wide * full + out * y * thick * full * groove)
        rows.append(row)
    part.sheet([row[::-1] for row in rows], name)
    _run_along(part, len(rows), AROUND, line, wide)


def _run_along(part, rows, columns, line, wide):
    """Texture runs along the lock: strands are in the texture."""
    faces = part.mesh.faces
    faces.ensure_lookup_table()
    start = len(faces) - (rows - 1) * columns
    run = [0.0]
    for a, b in zip(line, line[1:]):
        run.append(run[-1] + (b - a).length)
    for r in range(rows - 1):
        for c in range(columns):
            marks = [(r, c), (r, c + 1), (r + 1, c + 1), (r + 1, c)]
            for loop, (row, column) in zip(faces[start + r * columns + c].loops, marks):
                loop[part.uv].uv = (run[row], column / columns * wide * 4)


class Hair:
    """Collects the locks of one head. Places are (turn, up, height over the skin)."""

    def __init__(self, head, name, surface):
        self.head, self.surface = head, surface
        self.part = kit.Part(name)

    def at(self, place):
        return place if isinstance(place, Vector) else self.head.on_skin(*place)

    def lock(self, places, wide=0.012, thick=0.005, **more):
        lock(self.part, [self.at(p) for p in places], wide, thick, self.surface, **more)

    def cap(self, line, over=0.0035, low=-70, fade=9.0):
        """The scalp under the locks. line(turn): how far down the hair grows."""
        turns = np.array([-180.0 + 6 * c for c in range(61)])
        edge = np.array([max(line(turn), low) for turn in turns])
        rows = []
        for r in range(17):
            t = r / 16
            way = ways(turns, 89 + (edge - 89) * t)
            high = over * min((1 - t) * fade, 1.0) - 0.0012 * (t == 1)
            rows.append([tuple(p) for p in way * (self.head.form.out(way) + high)[:, None]])
        self.part.sheet(rows[::-1], self.surface)

    def curl(self, start, end, around, thick, turns, seed=0.0):
        """A corkscrew."""
        start, end = self.at(start), self.at(end)
        way = end - start
        side = way.orthogonal().normalized()
        other = way.normalized().cross(side)
        steps = int(turns * 7)
        points = []
        for index in range(steps + 1):
            t = index / steps
            a = seed + t * turns * 2 * math.pi
            wide = around * (0.55 + 0.45 * math.sin(math.pi * min(t * 1.15, 1)))
            points.append(start + way * t + (side * math.cos(a) + other * math.sin(a)) * wide)
        self.part.tube(points, thick, self.surface, 5, 0.45)

    def done(self):
        return self.head.part(self.part)


def brows(head, surface, thick=0.0042, long=0.0175, high=0.0, arch=0.0035, tilt=0.0, wild=0.0):
    """Two brows, each a few short locks lying over each other."""
    k = head.look
    for side, tag in ((-1, "R"), (1, "L")):
        part = kit.Part("Brow" + tag)
        middle_x, z = k.eye_at[0] * 1.03, k.eye_at[1] + k.eye + 0.0035 + high
        middle = head.before(side * middle_x, z)
        for piece in range(5):
            line = []
            for step in range(5):
                t = (piece * 0.16 + step / 4 * 0.42) * 2 - 1
                x = middle_x + t * long
                up = arch * (1 - (t - 0.25) ** 2) + tilt * -t + wild * math.sin(piece * 2.4) * step / 4
                line.append(head.before(side * x, z + up, 0.0012 + wild * 0.5 * step / 4))
            size = 1.0 - 0.13 * piece
            lock(part, line, thick * size, 0.0021, surface, 0.8, 0.15, 6)
        data = part.mesh_data()
        for vertex in data.vertices:
            vertex.co = (vertex.co - middle) * head.size
        attach("Brow" + tag, data, head.spot(middle), head.item)


