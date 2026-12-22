"""The people of Lantern Bay. Everyone is designed as a silhouette first: round Marta, broad
Edvin, bent Anselm. Clothes are surfaces with real collars, pockets and folds (figures.cloth),
heads and hands are melted clay (figures.clay), and each holds the thing that is theirs.

Usage: blender -b --factory-startup -P art/blender/people.py -- assets/models
Everyone stands at the origin and looks along -y (towards the hatch). Metres. The game moves
ArmFree (shoulder), Fore (elbow), Head and what figures.face names; ArmHold keeps the prop.
"""

import os
import sys

import bpy

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit  # noqa: E402
from figures.harbour_folk import ada, anselm, edvin, ines  # noqa: E402
from figures.marta_and_twins import marta, twins  # noqa: E402


def main():
    kit.begin()
    for make in (marta, twins, edvin, ada, anselm, ines):
        make()
    for item in bpy.data.objects:
        if "origin" in item:
            del item["origin"]
    kit.export("people")


main()
