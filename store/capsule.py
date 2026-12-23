"""The chosen picture: the heart in the shell and the same heart in the sky, for every shape."""

from PIL import Image

import paint
from concepts import layer, plate, put_word

ROSE = (255, 74, 118)
DUSK = (96, 58, 150)
# Where the shell sits in the picture of the hands, as shares of that picture.
SHELL_AT = (0.5, 0.49)


def scene(size, heart_at, heart_high, shell_at, hands_wide, bay=(0.5, 0.45, 1.1), lift=1.7):
    """Bay, burst and hands without a word. Places are shares of the picture, sizes shares of
    its height."""
    w, h = size
    wide = hands_wide * h
    at = (heart_at[0] * w, heart_at[1] * h)
    picture = paint.dim(paint.cover(plate("bay_low"), size, bay[:2], bay[2]), lift)
    picture = paint.add(picture, paint.tint(size, at, h * 1.25, DUSK, 0.34))
    picture = paint.add(picture, paint.tint(size, at, heart_high * h * 1.0, ROSE, 0.24))
    # The heart is a little less than half as high as the picture it was taken in.
    burst_wide = heart_high * h / 0.44 * 16 / 9
    burst = plate("burst_heart")
    picture = paint.shine(picture, burst, at, burst_wide, 2.0)
    picture = paint.shine(picture, burst, at, burst_wide, 0.7)
    hold = layer("hands_heart")
    hold = hold.resize((round(wide), round(hold.height * wide / hold.width)), Image.LANCZOS)
    corner = (shell_at[0] * w - hold.width * SHELL_AT[0], shell_at[1] * h - hold.height * SHELL_AT[1])
    picture = paint.lay(picture, hold, corner)
    return paint.bloom(picture, 0.02 * h / w, 0.5, 0.6)


def with_word(size, word_at, word_wide, **parts):
    picture = scene(size, **parts)
    return put_word(picture, (word_at[0] * size[0], word_at[1] * size[1]), word_wide * size[0])


SMALL = dict(word_at=(0.335, 0.5), word_wide=0.655, heart_at=(0.84, 0.29), heart_high=0.54, shell_at=(0.84, 0.76), hands_wide=1.12)
HEADER = dict(word_at=(0.325, 0.47), word_wide=0.62, heart_at=(0.81, 0.29), heart_high=0.5, shell_at=(0.81, 0.73), hands_wide=1.06)
MAIN = dict(word_at=(0.5, 0.165), word_wide=0.6, heart_at=(0.5, 0.485), heart_high=0.37, shell_at=(0.5, 0.82), hands_wide=0.88)
TALL = dict(word_at=(0.5, 0.13), word_wide=0.88, heart_at=(0.5, 0.4), heart_high=0.33, shell_at=(0.5, 0.73), hands_wide=0.78)
VERTICAL = dict(word_at=(0.5, 0.14), word_wide=0.84, heart_at=(0.5, 0.43), heart_high=0.38, shell_at=(0.5, 0.79), hands_wide=0.86)
