"""Arms with a shoulder, an elbow and a hand that can hold something."""

import math

from mathutils import Vector

import kit
from figures.clay import attach, ball, clay, limb
from figures.cloth import sleeve

FINE = 0.0042


def bend(shoulder, wrist, length, hint):
    """Where the elbow is when the arm (two parts of equal length) reaches the wrist."""
    shoulder, wrist, hint = Vector(shoulder), Vector(wrist), Vector(hint)
    way = wrist - shoulder
    half = way.length / 2
    out = math.sqrt(max(length * length - half * half, 0.0))
    away = hint - way * (hint.dot(way) / way.length_squared)
    return shoulder + way / 2 + away.normalized() * out


def arm(name, body, shoulder, wrist, elbow_to, length, radii, material, skin, hand, bare=False, cuff=None, seed=0.0):
    """radii: shoulder, elbow, wrist of the sleeve. hand: arguments of make_hand. bare: the
    sleeve is rolled up to the elbow. Returns the hand, props go on it."""
    elbow = bend(shoulder, wrist, length, elbow_to)
    shoulder, wrist = Vector(shoulder), Vector(wrist)
    r0, r1, r2 = radii
    # Round and shut at the elbow, so that an arm bent far shows a joint and not a pipe.
    over = (elbow - shoulder).normalized() * r1 * 0.75
    upper = sleeve(name, [shoulder, shoulder.lerp(elbow, 0.5), elbow + over], [r0, (r0 + r1) / 2 + 0.003, r1, r1 * 0.97], material, body, seed, dome=True)
    if bare:
        # The skin begins inside the rolled edge, or the elbow comes through the cloth.
        begin = elbow + (wrist - elbow).normalized() * 0.028
        lower = clay("Fore" + name[3:], [limb(begin, elbow.lerp(wrist, 0.35), 0.035, 0.042), limb(elbow.lerp(wrist, 0.35), wrist, 0.042, 0.0255)], skin, 0.007, 6, elbow, upper)
        _pushed_up("Cuff" + name[3:], lower, elbow, wrist, material, r1)
    else:
        back = (wrist - elbow).normalized() * r1 * 0.5
        lower = sleeve("Fore" + name[3:], [elbow - back, elbow.lerp(wrist, 0.5), wrist], [r1, r1 * 0.98, r2], material, upper, seed + 5, cuff=cuff)
    return make_hand(name + "Hand", lower, wrist, skin=skin, root=0.006 if bare else 0.04, **hand)


def _pushed_up(name, fore, elbow, wrist, material, thick):
    """The rolled edge of a sleeve. It sits on the forearm and turns with it."""
    ahead = (wrist - elbow).normalized()
    turn = [math.degrees(v) for v in ahead.to_track_quat("Z", "Y").to_euler()]
    part = kit.Part(name)
    for step, (wide, along) in enumerate(((0.95, 0.02), (0.92, 0.042), (0.87, 0.064))):
        r = thick * wide
        part.lathe([(r * 0.7, -0.014), (r * 0.98, -0.012), (r * 1.06, 0.0), (r * 0.98, 0.012), (r * 0.7, 0.014)], ahead * along, material, 26, [turn[0] + 3 * step - 3, turn[1], turn[2]])
    attach(name, part.mesh_data(), elbow, fore)


def make_hand(name, parent, wrist, ahead, palm, thumb, curl=0.4, skin="skin_fair", size=1.0, spread=1.0, root=0.04):
    """ahead: where the fingers point. palm: where the palm looks. thumb: side of the thumb,
    1 or -1. curl: 0 flat, 1 a fist. root: how far the hand goes on into the sleeve; next to
    nothing on a bare arm, where a turned hand would show it."""
    d = Vector(ahead).normalized()
    n = Vector(palm)
    n = (n - d * n.dot(d)).normalized()
    across = d.cross(n)
    wrist = Vector(wrist)

    def spot(along, side, out=0.0):
        return wrist + (d * along + across * side + n * out) * size

    lumps = [limb(spot(-root, 0), spot(0.02, 0), (0.018 if root > 0.02 else 0.0235) * size, 0.026 * size)]
    for index in range(4):
        side = (index - 1.5) * 0.0215
        lumps.append(limb(spot(0.015, side * 0.7), spot(0.075, side), 0.0165 * size, 0.0145 * size))
    lumps.append(ball(spot(0.032, thumb * 0.022, 0.008), (0.021 * size,) * 3))
    for index in range(4):
        side = (index - 1.5) * 0.0215
        long = (0.92, 1.05, 1.0, 0.78)[index if thumb < 0 else 3 - index]
        here = spot(0.078, side)
        angle = 0.12
        for part, (reach, thick) in enumerate(((0.038, 0.0116), (0.029, 0.0105), (0.024, 0.0094))):
            angle += curl * (1.25, 1.35, 0.95)[part]
            way = d * math.cos(angle) + n * math.sin(angle) + across * side * 2.2 * spread * (1 - curl)
            after = here + way.normalized() * reach * long * size
            lumps.append(limb(here, after, thick * size, thick * 0.93 * size))
            here = after
    base = spot(0.028, thumb * 0.03, 0.006)
    way = d * 0.62 + across * thumb * (0.75 - 0.5 * curl) + n * (0.25 + 0.65 * curl)
    middle = base + way.normalized() * 0.036 * size
    way = d * 0.85 + across * thumb * (0.35 - 0.7 * curl) + n * (0.2 + 0.7 * curl)
    lumps += [limb(base, middle, 0.0155 * size, 0.0128 * size), limb(middle, middle + way.normalized() * 0.029 * size, 0.0126 * size, 0.0108 * size)]
    return clay(name, lumps, skin, FINE * size, 5, wrist, parent, 0.22)
