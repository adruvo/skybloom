"""Paints every tiling surface of the game: colour, normal and roughness maps.

Usage: python art/textures/build_textures.py assets/textures [name ...]
Needs: pip install numpy pillow
"""

import os
import sys

import numpy as np
from PIL import Image

SIZE = 1024


def value_noise(rng, cells_x, cells_y, size=SIZE):
    """Smooth tiling noise with the given number of cells in each direction, 0 to 1."""
    grid = rng.random((cells_y, cells_x))
    ys = np.linspace(0, cells_y, size, endpoint=False)
    xs = np.linspace(0, cells_x, size, endpoint=False)
    y0, x0 = ys.astype(int), xs.astype(int)
    fy, fx = ys - y0, xs - x0
    fy, fx = (fy * fy * (3 - 2 * fy))[:, None], (fx * fx * (3 - 2 * fx))[None, :]
    y1, x1 = (y0 + 1) % cells_y, (x0 + 1) % cells_x
    top = grid[y0][:, x0] * (1 - fx) + grid[y0][:, x1] * fx
    low = grid[y1][:, x0] * (1 - fx) + grid[y1][:, x1] * fx
    return top * (1 - fy) + low * fy


def fractal(rng, cells_x, cells_y, octaves=5, gain=0.55):
    total, weight, amount = np.zeros((SIZE, SIZE)), 0.0, 1.0
    for _ in range(octaves):
        total += value_noise(rng, min(cells_x, SIZE), min(cells_y, SIZE)) * amount
        weight += amount
        amount *= gain
        cells_x, cells_y = cells_x * 2, cells_y * 2
    return total / weight


def mix(low, high, share):
    share = np.clip(share, 0, 1)[..., None]
    return np.array(low) * (1 - share) + np.array(high) * share


def hexa(text):
    return np.array([int(text[i : i + 2], 16) / 255 for i in (0, 2, 4)])


def grid_lines(count, size=SIZE):
    """Index of the strip and distance to its edge (0 edge, 1 middle)."""
    place = np.arange(size) * count / size
    index = place.astype(int)
    inside = place - index
    return index, 1 - np.abs(inside * 2 - 1)


def wood(rng, dark, light, planks, worn=0.35):
    """Boards along x, each with its own tone, grain and knots."""
    index, edge = grid_lines(planks)
    shift = rng.random(planks)
    tone = rng.random(planks)
    y = np.arange(SIZE)[:, None] / SIZE
    x = np.arange(SIZE)[None, :] / SIZE
    warp = fractal(rng, 2, 5, 3)
    # Year rings: light early wood that darkens slowly and stops at a sharp dark line.
    phase = (y * planks * 9.0 + warp * 5.5 + shift[index][:, None] * 40) % 1.0
    rings = 1 - phase**3.2
    rings *= np.clip(phase / 0.07, 0, 1) * 0.7 + 0.3
    fine = fractal(rng, 10, 340, 2)
    # Pores: short dark dashes along the grain.
    pores = np.clip((value_noise(rng, 90, 512) - 0.74) * 5, 0, 1) * np.clip(phase * 1.6, 0.2, 1)
    grain = rings * 0.5 + fine * 0.5 - pores * 0.42
    boards = tone[index][:, None] * 0.45 + 0.1
    share = np.clip(grain * 0.65 + boards * 0.6 - 0.05, 0, 1)
    colour = mix(dark, light, share)
    wear = np.clip(fractal(rng, 4, 4, 5) * 1.8 - 0.95, 0, 1) * worn
    colour = colour * (1 - wear[..., None]) + np.array(light) * 1.12 * wear[..., None]
    gap = np.clip(edge * SIZE / planks / 2 / 5.0, 0, 1)[:, None] * np.ones((1, SIZE))
    colour *= (0.25 + 0.75 * gap)[..., None]
    height = gap * 0.8 + grain * 0.12 + x * 0
    rough = 0.62 + 0.22 * grain - 0.12 * wear
    return colour, height, rough, 5.0


def plaster(rng, base, stain, relief=1.0):
    large, small = fractal(rng, 3, 3, 6), fractal(rng, 40, 40, 4)
    colour = mix(base, stain, np.clip(large * 1.7 - 0.55, 0, 1) * 0.6)
    colour *= (0.93 + 0.1 * small)[..., None]
    strokes = fractal(rng, 10, 26, 4)
    return colour, strokes * 0.6 * relief + small * 0.25, 0.86 + 0.08 * small, 3.0


def shingles(rng, dark, light, across=10, down=12):
    """Overlapping roof tiles, rows run along x."""
    y = np.arange(SIZE) * down / SIZE
    row = y.astype(int)
    fall = (y - row)[:, None]
    x = np.arange(SIZE)[None, :] * across / SIZE + (row % 2)[:, None] * 0.5
    column = x.astype(int) % across
    inside = x - np.floor(x)
    tone = rng.random((down, across))[row[:, None], column]
    side = 1 - np.abs(inside * 2 - 1)
    gap = np.clip(side * 9, 0, 1)
    lip = np.clip((1 - fall) * 7, 0, 1)
    noise = fractal(rng, 24, 24, 4)
    colour = mix(dark, light, tone * 0.7 + noise * 0.4)
    colour *= (0.3 + 0.7 * gap * (0.35 + 0.65 * lip))[..., None]
    moss = np.clip(fractal(rng, 5, 5, 5) * 2.4 - 1.5, 0, 1)
    colour = colour * (1 - moss[..., None] * 0.5) + hexa("3f4a35") * moss[..., None] * 0.5
    return colour, fall * 0.8 * gap + noise * 0.1, 0.78 + 0.12 * noise, 7.0


def stone(rng, dark, light, across=5, down=8):
    """Rough blocks in a running bond."""
    y = np.arange(SIZE) * down / SIZE
    row = y.astype(int)
    x = np.arange(SIZE)[None, :] * across / SIZE + (row % 2)[:, None] * 0.5
    warp = (fractal(rng, 12, 12, 4) - 0.5) * 0.16
    column = np.floor(x + warp * 0.4).astype(int) % across
    inside_x = (x + warp * 0.4) % 1
    inside_y = np.clip((y - row)[:, None] + warp * 0.3, 0, 1)
    edge = np.minimum(np.minimum(inside_x, 1 - inside_x) * 2.0, np.minimum(inside_y, 1 - inside_y))
    block = np.clip(edge * 11, 0, 1)
    tone = rng.random((down, across))[row[:, None], column]
    noise = fractal(rng, 22, 22, 5)
    colour = mix(dark, light, tone * 0.55 + noise * 0.6 - 0.1)
    colour *= (0.42 + 0.58 * block)[..., None]
    return colour, block * 0.7 + noise * 0.35, 0.8 + 0.15 * noise, 6.0


def metal(rng, dark, light):
    brushed = fractal(rng, 4, 260, 3)
    patina = np.clip(fractal(rng, 5, 5, 6) * 2.2 - 0.9, 0, 1)
    colour = mix(light, dark, patina * 0.75 + brushed * 0.18)
    return colour, brushed * 0.12 + patina * 0.08, 0.3 + 0.38 * patina + 0.1 * brushed, 1.5


def paper(rng, base, fibre):
    pulp, specks = fractal(rng, 14, 14, 6), fractal(rng, 90, 90, 2)
    colour = mix(base, fibre, np.clip(pulp * 1.4 - 0.45, 0, 1) * 0.55)
    colour = colour * (0.95 + 0.07 * specks)[..., None]
    return colour, pulp * 0.5 + specks * 0.3, 0.88 + 0.06 * specks, 1.8


def cloth(rng, base, thread):
    """Felted wool: the threads are wide enough for a face to face picture and blur into the
    nap, because a sharp fine weave turns into rings on a screen."""
    y, x = np.mgrid[0:SIZE, 0:SIZE] / SIZE * 6.283
    weave = np.sin(x * 34) * np.cos(y * 34) * 0.5 + 0.5
    nap = fractal(rng, 90, 90, 3)
    folds = fractal(rng, 5, 5, 4)
    height = weave * 0.35 + nap * 0.45
    colour = mix(base, thread, weave * 0.22 + nap * 0.4 + folds * 0.3)
    return colour, height + folds * 0.3, 0.9 + 0 * weave, 1.3


def hair(rng, dark, light):
    """Strands run along x."""
    strands = fractal(rng, 2, 90, 3, 0.6)
    fine = fractal(rng, 3, 220, 2, 0.6)
    height = strands * 0.6 + fine * 0.4
    return mix(dark, light, height), height, 0.5 + 0.25 * (1 - height), 2.4


def ground(rng, dark, light):
    large, small = fractal(rng, 6, 6, 6), fractal(rng, 60, 60, 4)
    return mix(dark, light, large * 0.7 + small * 0.4), small * 0.7 + large * 0.3, 0.95 + 0 * large, 4.0


RECIPES = {
    "oak": lambda rng: wood(rng, hexa("4a2c18"), hexa("9a6a3c"), 5),
    "dark_oak": lambda rng: wood(rng, hexa("24150d"), hexa("5a3820"), 4),
    "bench": lambda rng: wood(rng, hexa("5a361c"), hexa("b07c48"), 3, 0.7),
    "deck": lambda rng: wood(rng, hexa("3a332c"), hexa("8b7e6c"), 6, 0.6),
    "boards": lambda rng: wood(rng, hexa("a9a49a"), hexa("f2eee4"), 8, 0.25),
    "plaster": lambda rng: plaster(rng, hexa("c9b48e"), hexa("8f7450")),
    "whitewash": lambda rng: plaster(rng, hexa("e6e0d2"), hexa("b8a98c")),
    "shingles": lambda rng: shingles(rng, hexa("4a2a22"), hexa("8a5540")),
    "slate": lambda rng: shingles(rng, hexa("27313a"), hexa("56646e")),
    "stone": lambda rng: stone(rng, hexa("4b4c4a"), hexa("8f8c82")),
    "brass": lambda rng: metal(rng, hexa("5c3f1c"), hexa("d9a552")),
    "iron": lambda rng: metal(rng, hexa("1d2023"), hexa("4d5459")),
    "paper": lambda rng: paper(rng, hexa("d8c39a"), hexa("a8875a")),
    "kraft": lambda rng: paper(rng, hexa("b58d5d"), hexa("7c5a36")),
    "cloth": lambda rng: cloth(rng, hexa("b8b8b8"), hexa("f4f4f4")),
    "hair": lambda rng: hair(rng, hexa("7c7c7c"), hexa("ffffff")),
    "ground": lambda rng: ground(rng, hexa("10201c"), hexa("2c4034")),
}


def normal_map(height, strength):
    dx = (np.roll(height, -1, 1) - np.roll(height, 1, 1)) * strength
    dy = (np.roll(height, -1, 0) - np.roll(height, 1, 0)) * strength
    normal = np.dstack([-dx, dy, np.ones_like(height)])
    normal /= np.linalg.norm(normal, axis=2, keepdims=True)
    return normal * 0.5 + 0.5


def save(path, picture):
    pixels = (np.clip(picture, 0, 1) * 255 + 0.5).astype(np.uint8)
    Image.fromarray(pixels).save(path, quality=92)


def main():
    out, names = sys.argv[1], sys.argv[2:] or list(RECIPES)
    for name in names:
        rng = np.random.default_rng(sum(name.encode()) * 7919)
        colour, height, rough, strength = RECIPES[name](rng)
        save(os.path.join(out, f"{name}_colour.jpg"), colour)
        save(os.path.join(out, f"{name}_normal.png"), normal_map(height, strength))
        save(os.path.join(out, f"{name}_rough.jpg"), rough)
        print("painted", name)


if __name__ == "__main__":
    main()
