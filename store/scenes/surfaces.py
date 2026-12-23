"""Real surfaces for Cycles from the same table and the same pictures the game uses."""

import os
import re

import bpy

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
TEXTURES = os.path.join(ROOT, "assets", "textures")
ROW = re.compile(r'^\t"(\w+)": \[(NO_TEXTURE|"\w+"), (WHITE|Color\([^)]*\)), ([\d.]+), ([\d.]+), ([\d.]+)\]', re.M)


def _linear(value):
    return value / 12.92 if value <= 0.04045 else ((value + 0.055) / 1.055) ** 2.4


def _colour(text):
    if text == "WHITE":
        return (1.0, 1.0, 1.0)
    inside = text[6:-1]
    if inside.startswith('"'):
        digits = inside.strip('"')
        values = [int(digits[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    else:
        values = [float(v) for v in inside.split(",")[:3]]
    return tuple(_linear(v) for v in values)


def table():
    with open(os.path.join(ROOT, "src", "world", "materials.gd"), encoding="utf-8") as file:
        rows = ROW.findall(file.read())
    return {row[0]: (row[1].strip('"'), _colour(row[2]), *(float(v) for v in row[3:])) for row in rows}


def _picture(nodes, links, where, name, data):
    node = nodes.new("ShaderNodeTexImage")
    node.image = bpy.data.images.load(os.path.join(TEXTURES, name), check_existing=True)
    if data:
        node.image.colorspace_settings.name = "Non-Color"
    links.new(where.outputs["Vector"], node.inputs["Vector"])
    return node


def dress():
    """Gives every named material of the scene its surface."""
    rows = table()
    for material in bpy.data.materials:
        if material.name in rows:
            _dress(material, *rows[material.name])


def _dress(material, texture, tint, metres, metal, _glow):
    material.use_nodes = True
    nodes, links = material.node_tree.nodes, material.node_tree.links
    surface = nodes["Principled BSDF"]
    surface.inputs["Metallic"].default_value = metal
    surface.inputs["Base Color"].default_value = (*tint, 1.0)
    surface.inputs["Roughness"].default_value = 0.6
    if material.name.startswith("skin_"):
        surface.inputs["Subsurface Weight"].default_value = 0.35
        surface.inputs["Subsurface Radius"].default_value = (0.012, 0.005, 0.003)
        surface.inputs["Subsurface Scale"].default_value = 1.0
    if texture == "NO_TEXTURE":
        return
    place = nodes.new("ShaderNodeTexCoord")
    scale = nodes.new("ShaderNodeMapping")
    scale.inputs["Scale"].default_value = (1 / metres,) * 3
    links.new(place.outputs["UV"], scale.inputs["Vector"])
    colour = _picture(nodes, links, scale, texture + "_colour.jpg", False)
    tinted = nodes.new("ShaderNodeMix")
    tinted.data_type, tinted.blend_type = "RGBA", "MULTIPLY"
    tinted.inputs["Factor"].default_value = 1.0
    tinted.inputs["B"].default_value = (*tint, 1.0)
    links.new(colour.outputs["Color"], tinted.inputs["A"])
    links.new(tinted.outputs["Result"], surface.inputs["Base Color"])
    rough = _picture(nodes, links, scale, texture + "_rough.jpg", True)
    links.new(rough.outputs["Color"], surface.inputs["Roughness"])
    relief = _picture(nodes, links, scale, texture + "_normal.png", True)
    bend = nodes.new("ShaderNodeNormalMap")
    links.new(relief.outputs["Color"], bend.inputs["Color"])
    links.new(bend.outputs["Normal"], surface.inputs["Normal"])


def glowing(name, colour, strength):
    """A star that already burns."""
    material = bpy.data.materials.new(name)
    material.use_nodes = True
    surface = material.node_tree.nodes["Principled BSDF"]
    surface.inputs["Base Color"].default_value = (*colour, 1.0)
    surface.inputs["Emission Color"].default_value = (*colour, 1.0)
    surface.inputs["Emission Strength"].default_value = strength
    return material
