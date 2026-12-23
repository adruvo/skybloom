"""Clothes as surfaces: a garment is a stack of rings, and everything on it (placket, pocket,
belt, lapel, button) is laid on that surface, so it follows the body."""

import math

from mathutils import Vector, noise

import kit
from figures.clay import attach


def _spline(values, t):
    """Catmull-Rom through a list of tuples, t from 0 to len - 1."""
    last = len(values) - 1
    index = min(int(t), last - 1)
    f = t - index
    a, b, c, d = (values[min(max(index + k, 0), last)] for k in (-1, 0, 1, 2))
    return tuple(
        0.5 * (2 * q + (r - p) * f + (2 * p - 5 * q + 4 * r - s) * f * f + (3 * q - p - 3 * r + s) * f**3)
        for p, q, r, s in zip(a, b, c, d))


def drape(amount, seed, low, high, coarse=1.0):
    """Hanging folds: strong at the hem (low), gone at the chest (high)."""

    def fold(angle, z):
        a = math.radians(angle)
        share = min(max((high - z) / (high - low), 0.0), 1.0)
        spot = Vector((math.sin(a) * 2.6 * coarse, math.cos(a) * 2.6 * coarse, z * 1.1 + seed))
        ridge = 1 - abs(noise.noise(spot)) * 2.4
        small = noise.noise(Vector((spot.x * 2.2, spot.y * 2.2, z * 5 + seed))) * 0.35
        return amount * (share**0.8 * ridge + small * (0.35 + share))

    return fold


class Garment:
    """Rings from hem to neck: (height, half width, half depth, y shift, squareness)."""

    def __init__(self, rings, fold=None):
        self.rings = [tuple(r) + (0.0,) * (6 - len(r)) for r in rings]
        self.fold = fold or (lambda angle, z: 0.0)

    def along(self, z):
        """Ring number at a height."""
        low, high = 0.0, len(self.rings) - 1.0
        for _ in range(26):
            middle = (low + high) / 2
            if _spline(self.rings, middle)[0] < z:
                low = middle
            else:
                high = middle
        return (low + high) / 2

    def _base(self, angle, v):
        z, wide, deep, shift, square, side = _spline(self.rings, v)
        a = math.radians(angle)
        s, c = math.sin(a), math.cos(a)
        power = 2 / max(square, 1.5)
        return Vector((side + wide * math.copysign(abs(s) ** power, s), shift - deep * math.copysign(abs(c) ** power, c), z))

    def spot(self, angle, v, lift=0.0):
        """A place on the cloth. Angle 0 is the front, 90 the left side of the wearer."""
        last = len(self.rings) - 1
        here = self._base(angle, v)
        around = self._base(angle + 1.5, v) - self._base(angle - 1.5, v)
        up = self._base(angle, min(v + 0.03, last)) - self._base(angle, max(v - 0.03, 0))
        normal = around.cross(up)
        normal = normal.normalized() if normal.length > 1e-9 else Vector((0, 0, 1))
        return here + normal * (self.fold(angle, here.z) + lift)

    def at(self, angle, z, lift=0.0):
        return self.spot(angle, self.along(z), lift)

    def rows(self, v0, v1, start, end, lift, thick, grain=5.0):
        """Grid over a part of the surface with turned edges. start, end: angle as a number or
        as a function of the height; lift the same with (angle, height). grain: degrees per column."""
        edge = lambda side, z: side(z) if callable(side) else side  # noqa: E731
        raise_by = lift if callable(lift) else (lambda angle, z: lift)
        count = max(int((v1 - v0) * 7), 3)
        steps = [v0 + (v1 - v0) * r / count for r in range(count + 1)]
        widest = max(abs(edge(end, h) - edge(start, h)) for h in (_spline(self.rings, v)[0] for v in steps))
        columns = max(int(widest / grain), 4)
        grid = []
        for v in [steps[0]] + steps + [steps[-1]]:
            z = _spline(self.rings, v)[0]
            a0, a1 = edge(start, z), edge(end, z)
            row = [self.spot(a0 + (a1 - a0) * c / columns, v, raise_by(a0 + (a1 - a0) * c / columns, z)) for c in range(columns + 1)]
            full = a1 - a0 > 359
            if not full:
                row = [self.spot(a0, v, raise_by(a0, z) - thick)] + row + [self.spot(a1, v, raise_by(a1, z) - thick)]
            grid.append(row)
        for index, inner in ((0, 1), (-1, -2)):
            v = steps[index]
            z = _spline(self.rings, v)[0]
            a0, a1 = edge(start, z), edge(end, z)
            centre = self._base(0, v) * 0.5 + self._base(180, v) * 0.5
            grid[index] = [p + (centre - p).normalized() * thick for p in grid[inner]]
        return grid

    def lay(self, part, material, z0=None, z1=None, start=180.0, end=540.0, lift=0.0, thick=0.012, grain=5.0):
        """Adds a part of this surface: the whole garment or a belt, placket or pocket."""
        v0 = 0.0 if z0 is None else self.along(z0)
        v1 = len(self.rings) - 1.0 if z1 is None else self.along(z1)
        part.sheet(self.rows(v0, v1, start, end, lift, thick, grain), material)

    def angle_of(self, x, z):
        """The angle in the front half at which the cloth is x metres from the middle."""
        v, low, high = self.along(z), 0.0, 90.0
        for _ in range(18):
            middle = (low + high) / 2
            if self._base(middle, v).x - self.rings[0][5] < abs(x):
                low = middle
            else:
                high = middle
        return math.copysign(low, x)

    def pocket(self, part, material, x, z, wide, high, flap=0.0, lift=0.004):
        """A patch pocket with its middle at x, its upper edge at z."""
        side = lambda way: lambda level: self.angle_of(x + way * wide / 2, level)  # noqa: E731
        self.lay(part, material, z - high, z, side(-1), side(1), lift, 0.006)
        if flap:
            self.lay(part, material, z - flap, z + 0.012, side(-1.08), side(1.08), lift + 0.006, 0.008)

    def button(self, part, angle, z, material, size=0.012, lift=0.004):
        self.stud(part, angle, z, [(0, 0.0035), (size * 0.6, 0.003), (size * 0.75, 0.0055), (size, 0.004), (size, 0)][::-1], material, 14, lift)

    def stud(self, part, angle, z, profile, material, sides, lift):
        """Something round that lies flat on the cloth, whichever way the cloth faces there."""
        spot = self.at(angle, z, lift)
        ahead = (self.at(angle, z, lift + 0.01) - spot).normalized()
        turn = ahead.to_track_quat("Z", "Y").to_euler()
        part.lathe(profile, spot, material, sides, [math.degrees(t) for t in turn])


def lapel(garment, part, material, side, low, high, open_at, wide, notch=True):
    """The turned front edge of a jacket from the first button up to the collar."""
    rows = []
    steps = 14
    for index in range(steps + 1):
        t = index / steps
        z = low + (high - low) * t
        inner = open_at(z)
        span = wide * min(t * 1.7, 1.0) ** 0.8
        if notch and t > 0.82:
            span *= 0.72
        reach = [inner + span * c / 5 for c in range(6)]
        row = [garment.at(side * reach[0], z, 0.002)]
        row += [garment.at(side * a, z, 0.009 + 0.005 * math.sin(math.pi * c / 5)) for c, a in enumerate(reach)]
        row.append(garment.at(side * reach[-1], z, 0.001))
        rows.append(row if side > 0 else row[::-1])
    part.sheet(rows, material)


def collar(part, material, centre, around, stand, fall, open_half, point=0.03, flare=0.02):
    """A folded collar: stands up round the neck and falls outward, longer at its points."""
    x, y, z = centre
    wide, deep = around
    rows = []
    for level, (out, up) in enumerate(((0.0, 0.0), (0.001, 0.6), (0.004, 1.0), (0.012, 1.08), (0.02, 0.9), (1.0, 0.0), (0.92, -0.06))):
        row = []
        count = 44
        for c in range(count + 1):
            a = open_half + (360 - 2 * open_half) * c / count
            r = math.radians(a)
            near = max(1 - min(a, 360 - a) / 75, 0.0)
            if level < 5:
                spread, height = out, stand * up
            else:
                spread = flare + 0.4 * flare * near
                height = stand - (fall + point * near) + (-0.006 if level == 6 else 0)
                spread -= 0.008 if level == 6 else 0
            slope = 0.018 * math.cos(r)
            row.append((x + math.sin(r) * (wide + spread), y - math.cos(r) * (deep + spread), z + height - slope))
        rows.append(row)
    part.sheet([row[::-1] for row in rows], material)


def roll(part, material, centre, around, thick, waves=0.0, turns=1, seed=0.0):
    """A soft ring of cloth: turtleneck, scarf, cap rim."""
    x, y, z = centre
    for turn in range(turns):
        rows = []
        for c in range(57):
            a = 2 * math.pi * c / 56
            wave = noise.noise(Vector((math.cos(a) * 1.7, math.sin(a) * 1.7, seed + turn * 3))) * waves
            row = []
            for k in range(13):
                b = 2 * math.pi * k / 12
                size = thick * (1 + 0.16 * math.sin(a * 9 + b * 2 + seed) * (1 if waves else 0))
                out = math.cos(b) * size
                row.append((x + math.cos(a) * (around[0] + out), y + math.sin(a) * (around[1] + out), z + turn * thick * 1.45 + wave + math.sin(b) * size * 1.15))
            rows.append(row[::-1])
        part.sheet(rows, material)


def sleeve(name, points, radii, material, parent, seed=0.0, bunch=0.006, cuff=None, closed=0.5, dome=False):
    """A tube of cloth along points with creases where the arm bends. Pivot at the start.
    dome: the far end is round and shut, for a sleeve that is pushed up over an elbow."""
    points = [Vector(p) for p in points]
    path = [Vector(_spline([tuple(p) for p in points], t * (len(points) - 1) / 34)) for t in range(35)]
    part = kit.Part(name)
    origin = points[0]
    side = None
    rows = []
    for index, spot in enumerate(path):
        t = index / 34
        ahead = (path[min(index + 1, 34)] - path[max(index - 1, 0)]).normalized()
        side = (side if side is not None else ahead.orthogonal()).normalized()
        side = (side - ahead * side.dot(ahead)).normalized()
        other = ahead.cross(side)
        size = _spline([(r,) for r in radii], t * (len(radii) - 1))[0]
        size *= min(1.0, math.sqrt(max(1 - (1 - min(t / 0.12, 1.0)) ** 2, 0.0)) + 0.02)
        if dome:
            size *= math.sqrt(max(1 - max((t - 0.8) / 0.2, 0.0) ** 2, 0.0)) + 0.01
        row = []
        for k in range(25):
            a = 2 * math.pi * k / 24
            way = side * math.cos(a) + other * math.sin(a)
            crease = noise.noise(Vector((math.cos(a) * 0.9, math.sin(a) * 0.9, t * 9 + seed)))
            row.append(spot - origin + way * (size + bunch * crease * (0.6 + t)))
        rows.append(row)
    end = path[-1] - origin
    # The edge turns in and lies on the arm, so that no sleeve is an open pipe.
    ahead = (path[-1] - path[-2]).normalized()
    for share, back in ((0.9, -0.002), (0.72, 0.006), (closed, 0.018)):
        rows.append([end + (p - end) * share - ahead * back for p in rows[-1 if share == 0.9 else 35]])
    part.sheet(rows, material)
    if cuff:
        ahead = (path[-1] - path[-4]).normalized()
        turn = [math.degrees(v) for v in ahead.to_track_quat("Z", "Y").to_euler()]
        for along, name_of, high in cuff:
            r = radii[-1] + 0.004
            edge = r * 0.9
            # The mouth of the cuff turns in deep and close to the wrist.
            mouth = [(r * 0.5, high - 0.016), (r * 0.66, high - 0.005), (edge * 0.86, high), (edge, high - 0.002)]
            part.lathe((mouth + [(r + 0.004, high * 0.45), (r + 0.002, 0), (r * 0.8, 0)])[::-1], end - ahead * along, name_of, 24, turn)
    return attach(name, part.mesh_data(), origin, parent)
