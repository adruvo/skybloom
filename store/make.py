"""Draws every picture for the Steam pages: python store/make.py

Without options it takes the plates that are there. --plates makes them first: the game films them
(tools\\film.cmd plates and heart) and Blender renders the hands. GODOT_BIN and BLENDER_BIN name the
programs, STORE_WORK the folder for everything large, by default out/store.
"""

import csv
import os
import shutil
import subprocess
import sys

from PIL import Image, ImageDraw

import capsule
import concepts
import paint
from logotype import AMBER, draw, lettering

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
OUT = os.path.join(HERE, "pictures")
WORK = os.environ.get("STORE_WORK", os.path.join(ROOT, "out", "store"))
PLATES = os.path.join(WORK, "plates")
STILLS = os.path.join(ROOT, "out", "film")
RENDERS = (("hands_heart", "heart", "2400", "1920", "128"), ("hands_ring", "ring", "2400", "1920", "96"), ("above_ring", "ring", "2000", "2000", "96", "above"))
NIGHT = (11, 26, 36)
# What a buyer should see first comes first. The names are those of the stills in out/film.
SCREENSHOTS = (
    ("craft_sweep", "stars_in_the_shell"),
    ("ada_heart", "the_heart_over_the_bay"),
    ("midsummer_116", "midsummer_finale"),
    ("anselm_ask", "anselm_asks_for_a_willow"),
    ("board", "the_programme_of_a_night"),
    ("longest_night_084", "the_longest_night_on_the_ice"),
    ("craft_ready", "a_finished_shell"),
    ("craft_test", "test_flight_over_snow"),
    ("store_3", "the_store"),
    ("bay_box", "the_open_bay"),
    ("replay_52", "replay_from_the_water"),
    ("ada_thanks_moved", "he_never_takes_off_his_cap"),
)
# The demo has a page of its own, with nothing on it that is not in the demo.
DEMO_SCREENSHOTS = (
    ("ada_heart", "the_heart_over_the_bay"),
    ("anselm_ask", "anselm_asks_for_a_willow"),
    ("demo_ready", "a_finished_shell"),
    ("demo_store", "the_store"),
    ("demo_board", "the_programme_of_a_night"),
    ("first_light_058", "the_first_night"),
)


def make_plates():
    os.makedirs(PLATES, exist_ok=True)
    film = [os.path.join(ROOT, "tools", "film.cmd")]
    films = os.path.join(WORK, "film")
    subprocess.run(film + ["plates"], check=True, env={**os.environ, "FILM_OUT": films, "FILM_WIDTH": "3840", "FILM_HEIGHT": "2160"})
    subprocess.run(film + ["heart"], check=True, env={**os.environ, "FILM_OUT": films})
    for name in os.listdir(STILLS):
        if name.startswith(("still_bay_", "still_burst_", "still_together", "still_ACH_")) and "bay_box" not in name:
            shutil.copy(os.path.join(STILLS, name), os.path.join(PLATES, name[6:]))
    shutil.copy(os.path.join(STILLS, "still_heart_laid.png"), os.path.join(PLATES, "bench_heart.png"))
    blender = os.environ.get("BLENDER_BIN", "blender")
    script = os.path.join(HERE, "scenes", "shell_in_hands.py")
    for name, *words in RENDERS:
        target = os.path.join(PLATES, name + ".png")
        subprocess.run([blender, "-b", "--factory-startup", "-P", script, "--", target, *words], check=True, stdout=subprocess.DEVNULL)


def keep(picture, name, **options):
    path = os.path.join(OUT, name)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    picture.save(path, **options)
    print(f"{name}: {picture.width}x{picture.height}, {os.path.getsize(path) // 1024} KB")


def store_capsules():
    small = capsule.with_word((924, 348), **capsule.SMALL)
    keep(small.resize((462, 174), Image.LANCZOS), "store/small_capsule_462x174.png")
    keep(capsule.with_word((920, 430), **capsule.HEADER), "store/header_capsule_920x430.png")
    keep(capsule.with_word((1232, 706), **capsule.MAIN), "store/main_capsule_1232x706.png")
    keep(capsule.with_word((748, 896), **capsule.VERTICAL), "store/vertical_capsule_748x896.png")
    keep(page_background((1438, 810)), "store/page_background_1438x810.png")


def page_background(size):
    """The bay at dusk. The page covers its middle, so what is to be seen stands at both sides."""
    wide, high = size
    back = paint.dim(paint.cover(concepts.plate("bay_low"), size), 2.0)
    back = paint.add(back, paint.tint(size, (wide * 0.5, high * 0.62), wide * 0.6, (74, 52, 116), 0.55))
    for name, across, down, large in (("willow", 0.09, 0.3, 0.75), ("teal", 0.92, 0.24, 0.62)):
        back = paint.add(back, paint.tint(size, (wide * across, high * down), high * 0.5, (150, 96, 90), 0.25))
        back = paint.shine(back, concepts.plate("burst_" + name), (wide * across, high * down), high * large * 16 / 9, 0.8)
    return back


def demo():
    """The demo has a page of its own, whose capsules say so in a corner that no word needs."""
    small = capsule.with_word((924, 348), **capsule.SMALL)
    small = capsule.with_ribbon(small, 0.2).resize((462, 174), Image.LANCZOS)
    keep(small, "demo/small_capsule_462x174.png")
    keep(capsule.with_ribbon(capsule.with_word((920, 430), **capsule.HEADER), 0.15), "demo/header_capsule_920x430.png")
    keep(capsule.with_ribbon(capsule.with_word((1232, 706), **capsule.MAIN), 0.1), "demo/main_capsule_1232x706.png")
    keep(capsule.with_ribbon(capsule.with_word((748, 896), **capsule.VERTICAL), 0.085), "demo/vertical_capsule_748x896.png")
    keep(capsule.with_ribbon(capsule.with_word((600, 900), **capsule.TALL), 0.085), "demo/library_capsule_600x900.png")


def library():
    keep(capsule.with_word((600, 900), **capsule.TALL), "library/library_capsule_600x900.png")
    keep(capsule.with_word((920, 430), **capsule.HEADER), "library/library_header_920x430.png")
    hero = paint.cover(concepts.plate("together"), (3840, 1240), (0.5, 0.56), 1.0)
    keep(paint.bloom(hero, 0.004, 0.35), "library/library_hero_3840x1240.png")
    word = lettering(1280, 0.6)
    keep(word.crop(word.getbbox()).resize((1280, round(1280 * _shape(word))), Image.LANCZOS), "library/library_logo_1280.png")


def into_the_game():
    """The menu shows the same word as the store, and the program carries the same sign."""
    corners = Image.new("L", (2048, 2048))
    ImageDraw.Draw(corners).rounded_rectangle((0, 0, 2047, 2047), 410, 255)
    icon = mark(512).convert("RGBA")
    icon.putalpha(corners.resize((512, 512), Image.LANCZOS))
    icon.save(os.path.join(ROOT, "assets", "icon", "icon.png"))
    word = lettering(1100, 0.6)
    word.crop(word.getbbox()).save(os.path.join(ROOT, "assets", "menu", "word.png"))


def _shape(word):
    left, top, right, bottom = word.getbbox()
    return (bottom - top) / (right - left)


def events():
    keep(capsule.scene((800, 450), (0.5, 0.31), 0.5, (0.5, 0.76), 1.05), "events/event_cover_800x450.png")
    keep(paint.cover(concepts.plate("together"), (1920, 622), (0.5, 0.56)), "events/event_header_1920x622.png")


def mark(size):
    """The sign of the game: the burst that stands for the second o of the word."""
    burst = draw(14.0)["bloom"]
    burst = burst.crop(burst.getbbox()).resize((round(size * 0.92),) * 2, Image.LANCZOS)
    picture = Image.new("RGB", (size, size), NIGHT)
    picture = paint.add(picture, paint.tint((size, size), (size / 2, size / 2), size * 0.55, (120, 60, 110), 0.8))
    picture.paste(AMBER, (round(size * 0.04),) * 2, burst)
    return paint.bloom(picture, 0.03, 0.35)


def icons():
    keep(mark(512), "icons/shortcut_icon_512.png")
    sizes = [(side, side) for side in (16, 24, 32, 48, 64, 128, 256)]
    keep(mark(256), "icons/shortcut_icon.ico", sizes=sizes)
    keep(mark(184), "icons/community_icon_184.jpg", quality=95)


def achievements():
    """One for every line of achievements.csv: colour when it is done, slate grey before."""
    folder = os.path.join(OUT, "achievements")
    shutil.rmtree(folder, ignore_errors=True)
    with open(os.path.join(HERE, "achievements.csv"), encoding="utf-8", newline="") as file:
        names = [row["id"] for row in csv.DictReader(file)]
    for name in names:
        picture = paint.cover(concepts.plate(name), (256, 256))
        done = paint.bloom(paint.add(picture, paint.tint((256, 256), (128, 128), 150, (60, 40, 90), 0.8)), 0.03, 0.8)
        keep(done, f"achievements/{name}.png")
        keep(paint.dim(done.convert("L").convert("RGB"), 0.55), f"achievements/{name}_locked.png")


def screenshots():
    """Stills of the takes, untouched, in the order of the page."""
    folder = os.path.join(HERE, "screenshots")
    shutil.rmtree(folder, ignore_errors=True)
    _screenshots_to(folder, SCREENSHOTS)
    _screenshots_to(os.path.join(folder, "demo"), DEMO_SCREENSHOTS)


def _screenshots_to(folder, wanted):
    os.makedirs(folder)
    for index, (still, name) in enumerate(wanted, 1):
        picture = Image.open(os.path.join(STILLS, f"still_{still}.png")).convert("RGB")
        if picture.size != (1920, 1080):
            sys.exit(f"{still} is {picture.size}, a screenshot has to be 1920x1080")
        picture.save(os.path.join(folder, f"{index:02d}_{name}.jpg"), quality=95, subsampling=0)


def compare():
    """All ideas at the size of the best seller list, for the choice in README.md."""
    sheet = Image.new("RGB", (1220, 760), (27, 40, 56))
    chosen = {"chosen": lambda size: capsule.with_word(size, **capsule.SMALL)}
    for index, picture in enumerate({**concepts.ALL, **chosen}.values()):
        large = picture((924, 348))
        column, row = index % 3 * 404 + 8, index // 3 * 370 + 8
        sheet.paste(large.resize((392, 148), Image.LANCZOS), (column, row))
        for side, high, down in ((231, 87, 156), (184, 69, 250), (120, 45, 250)):
            sheet.paste(large.resize((side, high), Image.LANCZOS), (column + (196 if side == 120 else 0), row + down))
    keep(sheet, "concepts.png")


def main():
    concepts.PLATES = PLATES
    if "--plates" in sys.argv:
        make_plates()
    store_capsules()
    library()
    demo()
    events()
    icons()
    into_the_game()
    achievements()
    screenshots()
    compare()


if __name__ == "__main__":
    main()
