"""Cuts the Chinese and Japanese typefaces down to the signs that the texts use.

    python tools/build_fonts.py FOLDER

FOLDER holds the whole fonts, which are far too large for the repository. They come from
https://github.com/google/fonts (Noto Sans and Serif SC and JP, Klee One) and from
https://github.com/lxgw/LxgwWenKai. All are under the SIL Open Font License, whose texts lie in
assets/fonts. Run it again whenever a Chinese or Japanese text changes: a test finds missing signs.
Digits and Latin letters are left out on purpose, the game takes them from its own faces.
"""

import csv
import glob
import os
import sys

from fontTools import subset

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FACES = {
    "zh_CN": {"Sans": "NotoSansSC-wght.ttf", "Serif": "NotoSerifSC-wght.ttf", "Hand": "LXGWWenKai-Medium.ttf"},
    "ja": {"Sans": "NotoSansJP-wght.ttf", "Serif": "NotoSerifJP-wght.ttf", "Hand": "KleeOne-SemiBold.ttf"},
}
# The names of both languages stand in the settings, whatever language is on.
ALWAYS = {"zh_CN": "简体中文", "ja": "日本語"}
OWN = range(0x20, 0x250)


def texts(locale):
    result = set(ALWAYS[locale])
    for path in glob.glob(os.path.join(ROOT, "locale", "*.csv")):
        with open(path, encoding="utf-8", newline="") as file:
            for row in csv.DictReader(file):
                result.update(row.get(locale) or "")
    return {ord(sign) for sign in result if ord(sign) not in OWN and sign != "\n"}


def cut(source, target, signs, family):
    options = subset.Options()
    options.layout_features = ["kern", "palt", "vert", "locl", "ccmp"]
    options.name_IDs = [0, 1, 2, 3, 4, 5, 6, 13, 14]
    font = subset.load_font(source, options)
    known = set(font.getBestCmap())
    if signs - known:
        print(os.path.basename(target), "lacks", [f"U+{sign:04X}" for sign in sorted(signs - known)])
    cutter = subset.Subsetter(options)
    cutter.populate(unicodes=signs)
    cutter.subset(font)
    # A changed font may not carry the reserved names of the whole one.
    for record in font["name"].names:
        if record.nameID in (1, 3, 4):
            record.string = family
        elif record.nameID == 6:
            record.string = family.replace(" ", "")
    font.save(target)
    print(os.path.basename(target), len(signs), "signs", os.path.getsize(target) // 1024, "kB")


def main():
    folder = sys.argv[1]
    for locale, faces in FACES.items():
        signs = texts(locale)
        for job, name in faces.items():
            target = os.path.join(ROOT, "assets", "fonts", f"{job}-{locale}.ttf")
            cut(os.path.join(folder, name), target, signs, f"Skybloom {job} {locale}")


if __name__ == "__main__":
    main()
