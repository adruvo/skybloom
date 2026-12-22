"""A head that can act. Its moving parts are separate objects the game finds by name:
Head (turns), LidL/LidR (blink), BrowL/BrowR (move), Mouth (shape keys Smile, Open, Sad)."""

import math

from mathutils import Vector

import kit
from figures.clay import attach, ball, bow, clay, limb, lock

FINE = 0.0052
RED = (0.93, 0.5, 0.42)
LINE = (0.74, 0.5, 0.42)


class Head:
    """Sizes are given for a head of 0.25 m and scaled by `size`. Local axes: x to the left
    of the wearer, -y forward, z up, 0 at the height of the ears."""

    def __init__(self, body, at, size, skin, neck_at, wide=0.092, high=0.108, nose=0.021, chin=0.02,
                 cheeks=0.036, neck=0.05, jaw=0.86, age=0.0):
        self.at, self.size, self.skin, self.wide = Vector(at), size, skin, wide
        self.pivot = Vector(neck_at) + Vector((0, 0, 0.02))
        lumps = [
            ball((0, 0.012, 0.03), (wide, wide * 1.12, high)),
            ball((0, -0.012, -0.035), (wide * jaw, wide * 0.94, high * 0.82)),
            ball((0, -0.046 - chin * 0.25, -high * 0.8), (0.034 + chin * 0.4, 0.034, 0.027)),
            limb((-0.05, -wide * 0.8, 0.043), (0.05, -wide * 0.8, 0.043), 0.015, 0.015),
            limb((0, -wide * 0.98, 0.03), (0, -wide * 1.13 - nose * 0.2, -0.008), nose * 0.44, nose * 0.62),
            ball((0, -wide * 1.12 - nose * 0.3, -0.014), (nose * 0.78, nose * 0.92, nose * 0.74)),
        ]
        for side in (-1, 1):
            lumps += [
                ball((side * wide * 0.52, -wide * 0.7, -0.03), (cheeks, cheeks * 0.82, cheeks * 0.88)),
                ball((side * nose * 0.74, -wide * 1.04, -0.019), nose * 0.44),
                ball((side * wide * 1.0, 0.014, -0.002), (0.011, 0.021, 0.031), (0, 0, side * 22)),
                ball((side * wide * 1.03, 0.006, -0.03), (0.009, 0.012, 0.013)),
            ]
        placed = [self._lump(lump) for lump in lumps]
        top = self.at + Vector((0, 0.012, -high * 0.55)) * size
        placed.append(limb(Vector(neck_at) - Vector((0, 0, 0.05)), top, neck, neck * 0.94))
        self.item = clay("Head", placed, skin, FINE * size, 5, self.pivot, body, 0.4)
        self.blushes = [(self.spot((s * wide * 0.56, -wide * 0.95, -0.028)), 0.052 * size, RED, 0.55) for s in (-1, 1)]
        self.blushes += [(self.spot((s * wide * 1.05, 0.012, 0)), 0.04 * size, RED, 0.5) for s in (-1, 1)]
        self.blushes.append((self.spot((0, -wide * 1.12 - nose, -0.012)), 0.036 * size, RED, 0.62))
        if age:
            for side in (-1, 1):
                for step in range(7):
                    t = step / 6
                    self.blushes.append((self.spot((side * (0.021 + 0.02 * t), -wide * (1.0 - 0.12 * t), -0.022 - 0.04 * t)), 0.011 * size, LINE, age))
                    self.blushes.append((self.spot((side * (0.018 + 0.036 * t), -wide * (0.98 - 0.16 * t), -0.014 - 0.007 * math.sin(math.pi * t))), 0.01 * size, LINE, age * 0.8))

    def spot(self, place):
        return self.at + Vector(place) * self.size

    def _lump(self, lump):
        s = self.size
        if lump[0] == "ball":
            size = lump[2] if isinstance(lump[2], tuple) else (lump[2],) * 3
            return ball(self.spot(lump[1]), tuple(v * s for v in size), lump[3])
        return (lump[0], self.spot(lump[1]), self.spot(lump[2]), lump[3] * s, lump[4] * s, *lump[5:])

    def clay(self, name, lumps, material, smooth=3, fine=FINE, keep=0.35):
        """Something that belongs to the head, in head measures: hair, beard, cap."""
        return clay(name, [self._lump(lump) for lump in lumps], material, fine * self.size, smooth, self.pivot, self.item, keep)

    def part(self, part):
        """A finished kit.Part in head measures."""
        data = part.mesh_data()
        for vertex in data.vertices:
            vertex.co = self.spot(vertex.co) - self.pivot
        return attach(part.name, data, self.pivot, self.item)

    def _small(self, part, place, turn=(0, 0, 0)):
        data = part.mesh_data()
        for vertex in data.vertices:
            vertex.co *= self.size
        item = attach(part.name, data, self.spot(place), self.item)
        item.rotation_euler = [math.radians(a) for a in turn]
        return item

    def eyes(self, iris, brow, size=0.0195, apart=0.0385, height=0.01, ahead=0.079, brow_thick=0.0075, brow_tilt=0.0, lash=0.0016):
        for side, tag in ((-1, "R"), (1, "L")):
            place = (side * apart, -ahead, height)
            eye = kit.Part("Eye" + tag)
            eye.lathe(_dome(size, -0.5, 0.5), (0, 0, 0), "eye_white", 20)
            front = (0, -size * 0.985 + 0.001, 0)
            eye.lathe([(0, 0.0012), (size * 0.5, -0.0008), (size * 0.7, -0.0036), (size * 0.72, -0.0052)][::-1], front, iris, 22, (90, 0, 0))
            eye.lathe([(0, 0.0024), (size * 0.37, 0.0012), (size * 0.4, 0.0002)][::-1], front, "eye_pupil", 16, (90, 0, 0))
            eye.lathe([(0, 0.0038), (size * 0.14, 0.0026)][::-1], (-size * 0.24, front[1], size * 0.26), "eye_spark", 10, (90, 0, 0))
            eye.lathe(_dome(size * 1.07, -0.5, -0.17), (0, 0, 0), self.skin, 20, (6, 0, 0))
            self._small(eye, place)
            lid = kit.Part("Lid" + tag)
            r = size * 1.1
            lid.lathe(_dome(r, 0.0, 0.5), (0, 0, 0), self.skin, 24)
            rim = [(math.sin(a) * r * 1.01, -math.cos(a) * r * 1.01, 0.0004 + 0.002 * max(side * math.sin(a), 0)) for a in (math.radians(-80 + 8 * s) for s in range(21))]
            lid.tube(rim if side > 0 else rim[::-1], lash * 0.8, "lash", 6, 1.7)
            self._small(lid, place, (28, 0, 0))
            middle = Vector((side * apart * 1.02, -ahead - size * 0.62, height + size + 0.018))
            arch = bow((-side * 0.019, -0.003, -0.002 - brow_tilt), (0, -0.002, 0.005), (side * 0.021, 0.012, -0.004 + brow_tilt))
            clay("Brow" + tag, [self._lump(l) for l in _shifted(lock(arch, brow_thick, brow_thick * 0.5, 0.7), middle)], brow, 0.0032 * self.size, 2, self.spot(middle), self.item, 0.4)

    def mouth(self, lips, height=-0.06, wide=0.031, ahead=0.0955, full=1.0):
        """Two lips, teeth and the dark between them."""
        steps = 16

        def points(smile, opened, narrow):
            rows = []
            for s in range(steps + 1):
                t = s / steps * 2 - 1
                x = t * wide * narrow
                y = 0.36 * x * x / 0.05
                middle = smile * (t * t - 0.35)
                taper = max(1 - t * t, 0.0) ** 0.6
                gap = opened * max(1 - t * t, 0.0) ** 0.7
                upper = 0.0058 * full * taper * (1 - 0.22 * math.exp(-((t / 0.16) ** 2))) + 0.0008
                lower = 0.0072 * full * taper + 0.0008
                rows.append([
                    (x, y + 0.004, middle + gap * 0.45 + upper), (x, y - 0.0034 * taper, middle + gap * 0.45 + upper * 0.5), (x, y + 0.0006, middle + gap * 0.45),
                    (x, y + 0.004, middle + gap * 0.12), (x, y + 0.009, middle - gap * 0.3),
                    (x, y + 0.0006, middle - gap - 0.0002), (x, y - 0.0044 * taper, middle - gap - lower * 0.5), (x, y + 0.004, middle - gap - lower),
                ])
            return rows

        part = kit.Part("Mouth")
        base = points(0.0025, 0.0, 1.0)
        for first, last, material in ((0, 2, lips), (2, 3, "teeth"), (3, 5, "mouth_dark"), (5, 7, lips)):
            part.sheet([row[first:last + 1] for row in base], material)
        # The strips are separate, so every shape is written in the same order.
        order = [(first, last) for first, last in ((0, 2), (2, 3), (3, 5), (5, 7))]
        item = self._small(part, (0, -ahead, height))
        item.shape_key_add(name="Basis")
        for name, shape in (("Smile", points(0.017, 0.0022, 1.14)), ("Open", points(0.003, 0.014, 0.82)), ("Sad", points(-0.0105, 0.0, 0.9))):
            key = item.shape_key_add(name=name)
            flat = [Vector(p) for first, last in order for row in shape for p in row[first:last + 1]]
            for index, spot in enumerate(flat):
                key.data[index].co = spot * self.size
        return item


def _dome(radius, low, high):
    """Profile of a part of a sphere between two latitudes in half turns."""
    points = [(math.cos(math.pi * a) * radius, math.sin(math.pi * a) * radius) for a in (low + (high - low) * s / 10 for s in range(11))]
    return [(0.0 if r < 1e-5 else r, z) for r, z in points]


def _shifted(lumps, way):
    return [(lump[0], Vector(lump[1]) + way, Vector(lump[2]) + way, *lump[3:]) for lump in lumps]
