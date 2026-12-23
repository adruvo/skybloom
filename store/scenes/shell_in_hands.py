"""Two hands that hold an open shell towards the sky, seen by the one who packed it.

blender -b --factory-startup -P store/scenes/shell_in_hands.py -- OUT.png PATTERN WIDTH HEIGHT SAMPLES [above]
Everything in it comes from the model scripts of the game: casing, plate, stars, arms, cloth.
The picture has no background; store/make.py puts it over the bay.
"""

import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "..", "art", "blender")]

import bpy  # noqa: E402
from mathutils import Matrix, Vector  # noqa: E402

import kit  # noqa: E402
import surfaces  # noqa: E402
import shell_parts  # noqa: E402
from figures.arms import arm  # noqa: E402

RADIUS = 0.135
TILT = 46.0
STAR = 0.0088
GOLD, ROSE, TEAL = (1.0, 0.36, 0.06), (1.0, 0.012, 0.075), (0.05, 0.75, 0.6)


def heart(count):
    """Places on the outline of a heart, evenly spread, in a circle of radius 1."""
    fine = []
    for step in range(2000):
        a = step / 2000 * math.tau
        fine.append(Vector((math.sin(a) ** 3, (13 * math.cos(a) - 5 * math.cos(2 * a) - 2 * math.cos(3 * a) - math.cos(4 * a)) / 16 + 0.1)))
    run = [0.0]
    for a, b in zip(fine, fine[1:] + fine[:1]):
        run.append(run[-1] + (b - a).length)
    places, at = [], 0
    for index in range(count):
        while run[at] < run[-1] * index / count:
            at += 1
        places.append(fine[at] * 0.8)
    return places


def ring(count, wide):
    return [Vector((math.cos(i / count * math.tau), math.sin(i / count * math.tau))) * wide for i in range(count)]


PATTERNS = {
    "heart": lambda: [(heart(36), ROSE)],
    "ring": lambda: [(ring(30, 0.8), GOLD), (ring(20, 0.52), ROSE), (ring(8, 0.22), GOLD)],
}


def build(pattern, tilt=TILT, with_hands=True):
    kit.begin()
    shell_parts.build_shell()
    shell = bpy.data.objects.new("Shell", None)
    bpy.context.scene.collection.objects.link(shell)
    shell.matrix_world = Matrix.Rotation(math.radians(tilt), 4, "X") @ Matrix.Scale(RADIUS, 4)
    for item in list(bpy.data.objects):
        if item.name in ("BowlLower", "Plate"):
            item.parent = shell
        elif item is not shell:
            bpy.data.objects.remove(item)
    bpy.data.objects["Plate"].location = (0, 0, -0.03)
    ball = bpy.data.meshes.new("Star")
    import bmesh
    round_one = bmesh.new()
    bmesh.ops.create_icosphere(round_one, subdivisions=3, radius=STAR / RADIUS)
    round_one.to_mesh(ball)
    for polygon in ball.polygons:
        polygon.use_smooth = True
    for index, (places, colour) in enumerate(PATTERNS[pattern]()):
        mesh = ball.copy()
        mesh.materials.append(surfaces.glowing(f"burning_{index}", colour, 1.5))
        for place in places:
            star = bpy.data.objects.new("Star", mesh)
            star.location, star.parent = (place.x, place.y, 0.03), shell
            bpy.context.scene.collection.objects.link(star)
    if with_hands:
        hands()
    # Fresh pasteboard, so that the stars stand out in a picture of the size of a stamp.
    bpy.data.objects["Plate"].data.materials[0].name = "cloth_wool"
    surfaces.dress()


def hands():
    body = bpy.data.objects.new("Body", None)
    bpy.context.scene.collection.objects.link(body)
    body["origin"] = (0, 0, 0)
    cuff = [(0.02, "cloth_cream", 0.06)]
    for side, name in ((-1, "Left"), (1, "Right")):
        # Thumbs in front, fingers up the far side: from every size it has to read as a grip.
        wrist = (side * (RADIUS - 0.02), -0.06, -0.2)
        shoulder = (side * 0.34, -0.36, -0.5)
        grip = {"ahead": (side * 0.35, 0.3, 1.0), "palm": (-side * 0.8, 0.5, 0.3), "thumb": side, "curl": 0.45, "size": 1.12, "spread": 1.4}
        arm("Arm" + name, body, shoulder, wrist, (side * 0.8, -0.2, -0.6), 0.25, (0.075, 0.064, 0.05), "cloth_rust", "skin_fair", grip, bare=True, cuff=cuff, seed=side * 4)


def lamp(kind, at, colour, power, size):
    data = bpy.data.lights.new("Lamp", kind)
    data.color, data.energy = colour, power
    if kind == "AREA":
        data.size = size
    item = bpy.data.objects.new("Lamp", data)
    item.location = at
    item.rotation_euler = (-Vector(at)).to_track_quat("-Z", "Y").to_euler()
    bpy.context.scene.collection.objects.link(item)


def light():
    """The burst over the bay from above and behind, a workshop lamp from the left, night."""
    lamp("AREA", (0.1, 0.9, 0.75), (1.0, 0.42, 0.45), 40.0, 0.6)
    lamp("AREA", (-0.9, -0.5, 0.35), (1.0, 0.76, 0.52), 30.0, 0.5)
    lamp("AREA", (0.9, -0.6, 0.5), (0.25, 0.55, 0.75), 7.0, 0.9)
    world = bpy.data.worlds.new("Night")
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs["Color"].default_value = (0.03, 0.07, 0.1, 1)
    bpy.context.scene.world = world


def shoot(out, width, height, samples):
    scene = bpy.context.scene
    data = bpy.data.cameras.new("Eye")
    data.lens, data.sensor_width = 60, 36
    eye = bpy.data.objects.new("Eye", data)
    eye.location = (0, -1.05, 0.1)
    eye.rotation_euler = (Vector((0, 0, -0.03)) - eye.location).to_track_quat("-Z", "Y").to_euler()
    scene.collection.objects.link(eye)
    scene.camera = eye
    scene.render.engine = "CYCLES"
    chosen = bpy.context.preferences.addons["cycles"].preferences
    chosen.compute_device_type = "OPTIX"
    chosen.get_devices()
    for device in chosen.devices:
        device.use = device.type == "OPTIX"
    scene.cycles.device = "GPU"
    scene.cycles.samples, scene.cycles.use_denoising = samples, True
    scene.render.film_transparent = True
    scene.view_settings.view_transform = "Khronos PBR Neutral"
    scene.render.resolution_x, scene.render.resolution_y = width, height
    scene.render.image_settings.color_mode = "RGBA"
    scene.render.filepath = out
    bpy.ops.render.render(write_still=True)


if __name__ == "__main__":
    words = sys.argv[sys.argv.index("--") + 1:]
    from_above = words[-1] == "above"
    build(words[1], 90.0 if from_above else TILT, not from_above)
    light()
    shoot(os.path.abspath(words[0]), *(int(word) for word in words[2:5]))
