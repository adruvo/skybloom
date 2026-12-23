"""The chosen picture: the heart in the shell and the same heart in the sky, for every shape."""

import os

from PIL import Image, ImageDraw, ImageFont

import paint
from concepts import layer, plate, put_word
from logotype import AMBER

FONT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", "fonts", "Fraunces-Variable.ttf")

ROSE = (255, 74, 118)
DUSK = (110, 58, 140)
LAMPS = (236, 128, 62)
# Where the shell sits in the picture of the hands, as shares of that picture.
SHELL_AT = (0.5, 0.478)


def scene(size, heart_at, heart_high, shell_at, hands_wide, bay=(0.36, 0.55, 1.15), lift=1.75, lamps=(0.25, 0.75)):
    """Bay, burst and hands without a word. Places are shares of the picture, sizes shares of
    its height."""
    w, h = size
    wide = hands_wide * h
    at = (heart_at[0] * w, heart_at[1] * h)
    picture = paint.dim(paint.cover(plate("bay_pier"), size, bay[:2], bay[2]), lift)
    # Lamplight over the harbour, so that the side of the word is evening and not a black wall.
    picture = paint.add(picture, paint.tint(size, (lamps[0] * w, lamps[1] * h), max(w * 0.42, h * 0.5), LAMPS, 0.3))
    picture = paint.add(picture, paint.tint(size, at, h * 1.25, DUSK, 0.2))
    picture = paint.add(picture, paint.tint(size, at, heart_high * h * 1.0, ROSE, 0.2))
    # The heart is a little less than half as high as the picture it was taken in.
    burst_wide = heart_high * h / 0.44 * 16 / 9
    burst = plate("burst_heart")
    picture = paint.shine(picture, burst, at, burst_wide, 2.0)
    picture = paint.shine(picture, burst, at, burst_wide, 1.3)
    hold = layer("hands_heart")
    hold = hold.resize((round(wide), round(hold.height * wide / hold.width)), Image.LANCZOS)
    corner = (shell_at[0] * w - hold.width * SHELL_AT[0], shell_at[1] * h - hold.height * SHELL_AT[1])
    picture = paint.lay(picture, hold, corner)
    return paint.bloom(picture, 0.02 * h / w, 0.5, 0.6)


def with_word(size, word_at, word_wide, **parts):
    picture = scene(size, **parts)
    return put_word(picture, (word_at[0] * size[0], word_at[1] * size[1]), word_wide * size[0])


def with_ribbon(picture, high):
    """A strip of the amber of the word along the lower left with "DEMO" on it. high: a share of
    the height of the picture."""
    tall = round(picture.height * high)
    face = ImageFont.truetype(FONT, round(tall * 0.72))
    face.set_variation_by_axes([700 if axis["name"] == b"Weight" else axis["default"] for axis in face.get_variation_axes()])
    left, top, right, bottom = face.getbbox("DEMO")
    wide = right - left + tall
    strip = Image.new("RGBA", (wide, tall), (*AMBER, 255))
    ImageDraw.Draw(strip).text(((wide - right - left) / 2, (tall - bottom - top) / 2), "DEMO", font=face, fill=(26, 18, 34, 255))
    under, room = paint.shadow(strip, max(tall // 6, 2), 0.7)
    corner = (0, picture.height - tall - round(picture.height * 0.07))
    picture = paint.lay(picture, under, (corner[0] - room, corner[1] - room))
    return paint.lay(picture, strip, corner)


SMALL = dict(word_at=(0.336, 0.42), word_wide=0.645, heart_at=(0.812, 0.275), heart_high=0.56, shell_at=(0.812, 0.7), hands_wide=1.3)
HEADER = dict(word_at=(0.325, 0.42), word_wide=0.61, heart_at=(0.8, 0.275), heart_high=0.53, shell_at=(0.8, 0.7), hands_wide=1.24)
MAIN = dict(word_at=(0.5, 0.15), word_wide=0.6, heart_at=(0.5, 0.465), heart_high=0.42, shell_at=(0.5, 0.79), hands_wide=1.0, bay=(0.5, 0.5, 1.36), lamps=(0.12, 0.75))
TALL = dict(word_at=(0.5, 0.12), word_wide=0.88, heart_at=(0.5, 0.385), heart_high=0.38, shell_at=(0.5, 0.72), hands_wide=0.98, bay=(0.2, 0.55, 1.2))
VERTICAL = dict(word_at=(0.5, 0.125), word_wide=0.86, heart_at=(0.5, 0.405), heart_high=0.41, shell_at=(0.5, 0.755), hands_wide=1.04, bay=(0.2, 0.55, 1.2))
