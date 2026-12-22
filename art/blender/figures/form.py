"""Smooth shapes as distance fields. A form is a list of soft solids that flow into each other;
its surface has no seams and no noise, so a mesh laid on it is as clean as its own layout."""

import numpy as np

SAMPLES = 64
REFINE = 14


class Form:
    def __init__(self):
        self.steps = []

    def ball(self, at, size, soft=0.0, dent=False):
        """An ellipsoid. soft: how far it flows into what is there. dent: it is taken away."""
        size = np.array(size if isinstance(size, tuple) else (size,) * 3, float)
        at = np.array(at, float)

        def far(points):
            local = points - at
            one = np.linalg.norm(local / size, axis=1)
            two = np.maximum(np.linalg.norm(local / size**2, axis=1), 1e-9)
            return one * (one - 1.0) / two

        self.steps.append((far, soft, dent))
        return self

    def limb(self, start, end, r0, r1, soft=0.0, dent=False):
        """A tapered capsule."""
        start, way = np.array(start, float), np.array(end, float) - np.array(start, float)
        length = way @ way

        def far(points):
            t = np.clip((points - start) @ way / length, 0.0, 1.0)
            return np.linalg.norm(points - start - t[:, None] * way, axis=1) - (r0 + (r1 - r0) * t)

        self.steps.append((far, soft, dent))
        return self

    def pair(self, add, at, *more, **named):
        """The same solid left and right."""
        for side in (-1, 1):
            add((at[0] * side, at[1], at[2]), *more, **named)
        return self

    def distance(self, points):
        result = None
        for far, soft, dent in self.steps:
            value = far(points)
            if result is None:
                result = value
            elif dent:
                result = -_melt(-result, value, soft)
            else:
                result = _melt(result, value, soft)
        return result

    def out(self, ways, reach=0.24):
        """How far the surface is from the middle in each direction."""
        ways = np.atleast_2d(ways)
        return self._cross(lambda t: ways * t[:, None], len(ways), reach, inside_first=True)

    def front(self, x, z, start=-0.24, end=0.1):
        """y of the surface seen from the front."""
        x, z = np.asarray(x, float), np.asarray(z, float)
        found = self._cross(lambda t: np.stack([x, start + t, z], 1), len(x), end - start, inside_first=False)
        return start + found

    def _cross(self, place, count, reach, inside_first):
        steps = np.linspace(0.0, reach, SAMPLES)
        low, high = np.full(count, reach - reach / (SAMPLES - 1)), np.full(count, reach)
        waiting = np.ones(count, bool)
        for index in range(1, SAMPLES):
            is_out = self.distance(place(np.full(count, steps[index]))) > 0
            now = waiting & (is_out if inside_first else ~is_out)
            low[now], high[now] = steps[index - 1], steps[index]
            waiting &= ~now
            if not waiting.any():
                break
        for _ in range(REFINE):
            middle = (low + high) / 2
            is_out = self.distance(place(middle)) > 0
            beyond = is_out if inside_first else ~is_out
            high = np.where(beyond, middle, high)
            low = np.where(beyond, low, middle)
        return (low + high) / 2


def ways(turn, up):
    """Directions from the middle of a head. turn 0 looks ahead, positive to the wearer's left."""
    turn, up = np.radians(np.asarray(turn, float)), np.radians(np.asarray(up, float))
    return np.stack([np.sin(turn) * np.cos(up), -np.cos(turn) * np.cos(up), np.sin(up) * np.ones_like(turn)], -1)


def angles(points):
    """The directions of points as turn and height in degrees."""
    length = np.linalg.norm(points, axis=1)
    return np.degrees(np.arctan2(points[:, 0], -points[:, 1])), np.degrees(np.arcsin(points[:, 2] / length))


def ease(value):
    value = np.clip(value, 0.0, 1.0)
    return value * value * (3 - 2 * value)


def _melt(a, b, soft):
    if soft <= 0:
        return np.minimum(a, b)
    mix = np.maximum(soft - np.abs(a - b), 0.0) / soft
    return np.minimum(a, b) - mix * mix * soft / 4
