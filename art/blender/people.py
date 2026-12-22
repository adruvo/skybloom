"""The people of Lantern Bay. Everyone is designed as a silhouette first: round Marta, broad
Edvin, bent Anselm. Clothes are surfaces with real collars, pockets and folds (figures.cloth),
heads are smooth forms with a planned mesh (figures.face), hair is combed locks (figures.hair),
hands are melted clay (figures.clay), and each holds the thing that is theirs.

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
from figures.late_guests import lene, oda, torvald  # noqa: E402
from figures.marta_and_twins import marta, twins  # noqa: E402
from figures.newcomers import birgit, casimir, holm, rasmus, signe  # noqa: E402


# Share of the faces that stay. Nobody sees legs and boots from near.
SLIM = {"Legs": 0.3, "Boots": 0.4}
CLOTH_KEPT = 0.65
DENSE = 5000


def slim(item):
    """Fewer faces where they do not show. Heads keep theirs for the shape keys, hair for
    its strands."""
    if item.type != "MESH" or item.data.shape_keys or item.name.startswith("Hair"):
        return
    kept = SLIM.get(item.name.split(".")[0], CLOTH_KEPT if len(item.data.polygons) > DENSE else 1.0)
    if kept < 1.0:
        item.modifiers.new("slim", "DECIMATE").ratio = kept


def main():
    kit.begin()
    for make in (marta, twins, edvin, ada, anselm, ines, signe, holm, rasmus, birgit, casimir, torvald, lene, oda):
        make()
    for item in bpy.data.objects:
        slim(item)
        if "origin" in item:
            del item["origin"]
    kit.export("people")


main()
