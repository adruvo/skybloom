"""Five ideas for the capsule, drawn at any size. See README.md for the choice.

Every function takes a size and gives a picture. `plates` is the folder with the pictures that
the game and Blender made, see make.py.
"""

import os

from PIL import Image

import paint
from logotype import lettering

PLATES = ""


def plate(name):
    return paint.load(os.path.join(PLATES, name + ".png"))


def layer(name):
    return Image.open(os.path.join(PLATES, name + ".png")).convert("RGBA")


def put_word(picture, centre, wide, blur=0.03, dark=0.9, glow=0.6):
    word = lettering(round(wide), glow)
    under, room = paint.shadow(word, max(round(wide * blur), 1), dark)
    corner = (centre[0] - word.width / 2, centre[1] - word.height / 2)
    picture = paint.lay(picture, under, (corner[0] - room, corner[1] - room))
    return paint.lay(picture, word, corner)


def hands_and_heart(size):
    """A: the heart in the shell and the same heart in the sky."""
    w, h = size
    picture = paint.cover(plate("bay_low"), size, (0.5, 0.45), 1.1)
    at = (w * 0.765, h * 0.27)
    picture = paint.add(picture, paint.tint(size, at, h * 0.75, (255, 70, 110), 0.34))
    picture = paint.shine(picture, plate("burst_heart"), at, h * 2.45, 1.7)
    hold = layer("hands_heart")
    wide = h * 1.42
    hold = hold.resize((round(wide), round(hold.height * wide / hold.width)), Image.LANCZOS)
    picture = paint.lay(picture, hold, (at[0] - wide / 2, h * 0.98 - hold.height * 0.62))
    picture = paint.bloom(picture, 0.012, 0.55)
    return put_word(picture, (w * 0.315, h * 0.5), w * 0.58)


def one_circle(size):
    """B: one circle, half of it the packed shell, half of it the burst."""
    w, h = size
    picture = paint.dim(paint.cover(plate("bay_low"), size, (0.5, 0.45), 1.1), 0.8)
    middle, radius = (w * 0.79, h * 0.5), h * 0.46
    picture = paint.add(picture, paint.tint(size, middle, h * 0.8, (255, 150, 60), 0.35))
    burst = paint.shine(Image.new("RGB", size), plate("burst_gold"), middle, radius * 4.5, 1.5)
    right = Image.new("L", size, 0)
    right.paste(255, (round(middle[0]), 0, w, h))
    picture = paint.add(picture, Image.composite(burst, Image.new("RGB", size), right))
    shell = layer("above_ring")
    box = shell.getbbox()
    shell = shell.crop(box).resize((round(radius * 2), round(radius * 2)), Image.LANCZOS)
    shell = shell.crop((0, 0, shell.width // 2, shell.height))
    picture = paint.lay(picture, shell, (middle[0] - radius, middle[1] - radius))
    return put_word(paint.bloom(picture, 0.012, 0.5), (w * 0.29, h * 0.5), w * 0.53)


def under_the_word(size):
    """C: the hands under the word, the burst behind everything."""
    w, h = size
    picture = paint.cover(plate("bay_low"), size, (0.5, 0.45), 1.1)
    at = (w * 0.5, h * 0.42)
    picture = paint.add(picture, paint.tint(size, at, h * 0.9, (255, 140, 60), 0.3))
    picture = paint.shine(picture, plate("burst_gold"), at, h * 3.4, 1.0)
    hold = layer("hands_ring")
    wide = h * 1.15
    hold = hold.resize((round(wide), round(hold.height * wide / hold.width)), Image.LANCZOS)
    picture = paint.lay(picture, hold, (at[0] - wide / 2, h * 1.06 - hold.height * 0.62))
    return put_word(paint.bloom(picture, 0.012, 0.4), (w * 0.5, h * 0.36), w * 0.86, 0.04, 1.6)


def on_the_bench(size):
    """D: the bench of the game from above and a word on it."""
    w, h = size
    picture = paint.cover(plate("bench_heart"), size, (0.33, 0.52), 1.25)
    picture = paint.shade(picture, "left", 0.72, 0.86)
    return put_word(picture, (w * 0.32, h * 0.5), w * 0.58)


def over_the_bay(size):
    """E: only the bay, the pier and a great burst with its reflection."""
    w, h = size
    picture = paint.cover(plate("bay_pier"), size, (0.42, 0.5), 1.15)
    at = (w * 0.72, h * 0.4)
    picture = paint.add(picture, paint.tint(size, at, h * 0.9, (255, 150, 60), 0.35))
    picture = paint.shine(picture, plate("burst_willow"), at, h * 2.7, 1.5)
    return put_word(paint.bloom(picture, 0.012, 0.5), (w * 0.33, h * 0.42), w * 0.58)


ALL = {
    "A hands_and_heart": hands_and_heart,
    "B one_circle": one_circle,
    "C under_the_word": under_the_word,
    "D on_the_bench": on_the_bench,
    "E over_the_bay": over_the_bay,
}
