class_name Spectator
extends MeshInstance3D
## Somebody in the crowd: the same people as Person, each as one mesh with one material. They
## look at the sky, breathe, blink and show what they feel. The shader moves them, so a crowd
## costs a few draws and no script. tools/import/people_import.gd makes the meshes from the
## people at the counter.

enum Kind { PLAIN, CLOTH, SKIN, EYE }
enum Joint { BODY, HEAD, ARM, FORE, HAND }

const SHADER: Shader = preload("res://src/world/shaders/spectator.gdshader")
## Texture layers. The first one is plain, the second one the creases of worn cloth.
const LAYERS: PackedStringArray = [
	"",
	"creases",
	"linen",
	"twill",
	"knit",
	"cloth",
	"skin",
	"lips",
	"hair",
	"kraft",
	"paper",
	"boards",
	"oak",
	"dark_oak",
	"iron",
	"brass",
]
## A second face counts on from here. As in the shader, like the two below.
const JOINTS_OF_A_FACE: int = 5
const MOST_SURFACES: int = 28
const FACES: int = 2
## What is known about a mesh stands on its node: names of the surfaces in the order of their
## numbers, and for each face neck, shoulder, upper arm, forearm and whether the hand carries.
const SURFACES: StringName = &"surfaces"
const JOINTS: StringName = &"joints"
## Node of people.glb below which they stand.
const CROWD: StringName = &"Crowd"
## Clothes and hair for the crowd, so that nobody meets their own double.
const WARDROBE: PackedStringArray = [
	"cloth_teal", "cloth_grey", "cloth_plum", "cloth_navy", "cloth_rust", "cloth_denim", "tweed"
]
const HAIR: PackedStringArray = ["hair_black", "hair_copper", "hair_grey", "hair_silver"]
## With reduced motion.
const LESS_LIVELY: float = 0.35

static var _pictures: Dictionary[StringName, Texture2DArray] = {}

var _look: ShaderMaterial = ShaderMaterial.new()


## clothes: 0 for their own, any other number for a townsperson of the same build in other clothes
## and without the thing in the hand.
func _init(who: String, clothes: int = 0) -> void:
	var everyone: Node3D = Depot.model(Depot.PEOPLE)
	var model: MeshInstance3D = everyone.get_node("%s/%s" % [CROWD, who])
	mesh = model.mesh
	_look.shader = SHADER
	for map: StringName in OneSurface.MAPS:
		_look.set_shader_parameter(map, _picture(map))
	var surfaces: PackedStringArray = model.get_meta(SURFACES)
	_dress(surfaces, clothes)
	var joints: Array = model.get_meta(JOINTS)
	_joint(joints)
	everyone.free()
	_learn(Gesture.new(who))
	_look.set_shader_parameter(&"without_props", float(clothes > 0))
	material_override = _look
	calm_down(Juice.reduced_motion)


## joy: the smile and the brows. gesture: how far the hand is on its way to it. Both 0 to 1.
func show_feeling(joy: float, gesture: float) -> void:
	_look.set_shader_parameter(&"joy", joy)
	_look.set_shader_parameter(&"wave", gesture)


## So that nobody breathes in step with the one beside them.
func be_out_of_step(seconds: float) -> void:
	_look.set_shader_parameter(&"phase", seconds)


func calm_down(on: bool) -> void:
	_look.set_shader_parameter(&"lively", LESS_LIVELY if on else 1.0)


## What a townsperson wears instead of this.
static func other_clothes(worn: String, clothes: int) -> String:
	var choice: PackedStringArray = PackedStringArray()
	if worn.begins_with("cloth_") or worn == "oilskin":
		choice = WARDROBE
	elif worn.begins_with("hair_"):
		choice = HAIR
	if clothes == 0 or choice.is_empty():
		return worn
	return choice[posmod(hash(worn) + clothes, choice.size())]


static func kind_of(surface: String) -> Kind:
	if surface.begins_with("iris_"):
		return Kind.EYE
	if Materials.is_worn(surface):
		return Kind.CLOTH
	return Kind.SKIN if surface.begins_with("skin_") else Kind.PLAIN


func _dress(surfaces: PackedStringArray, clothes: int) -> void:
	var looks: PackedVector4Array = PackedVector4Array()
	var tints: PackedVector4Array = PackedVector4Array()
	var glows: PackedVector3Array = PackedVector3Array()
	looks.resize(MOST_SURFACES)
	tints.resize(MOST_SURFACES)
	glows.resize(MOST_SURFACES)
	for index: int in surfaces.size():
		var surface: String = other_clothes(surfaces[index], clothes)
		var row: Array = Materials.TABLE[surface]
		var texture: String = row[0]
		var tint: Color = row[1]
		var metres: float = row[2]
		var metal: float = row[3]
		var glow: float = row[4]
		looks[index] = Vector4(
			LAYERS.find(texture), metres, kind_of(surface), Materials.roughness_of(surface)
		)
		if glow > 0.0:
			var light: Color = tint.srgb_to_linear() * glow
			glows[index] = Vector3(light.r, light.g, light.b)
			tint *= Materials.LIT_TINT
		tint = tint.srgb_to_linear()
		tints[index] = Vector4(tint.r, tint.g, tint.b, metal)
	_look.set_shader_parameter(&"looks", looks)
	_look.set_shader_parameter(&"tints", tints)
	_look.set_shader_parameter(&"glows", glows)


## joints: for every face [neck, shoulder, upper arm, forearm, carries].
func _joint(joints: Array) -> void:
	var names: Array[StringName] = [&"necks", &"shoulders", &"uppers", &"lowers"]
	for column: int in names.size():
		var places: PackedVector3Array = PackedVector3Array()
		for face: int in FACES:
			var row: Array = joints[mini(face, joints.size() - 1)]
			var place: Vector3 = row[column]
			places.append(place)
		_look.set_shader_parameter(names[column], places)
	var carries: PackedFloat32Array = PackedFloat32Array()
	for face: int in FACES:
		var row: Array = joints[mini(face, joints.size() - 1)]
		var does: bool = row[names.size()]
		carries.append(float(does))
	_look.set_shader_parameter(&"carries", carries)


func _learn(way: Gesture) -> void:
	var wrist: Vector3 = way.wrist
	var elbow: Vector3 = way.elbow
	_look.set_shader_parameter(&"wrist", Vector4(wrist.x, wrist.y, wrist.z, way.sway))
	_look.set_shader_parameter(&"elbow", Vector4(elbow.x, elbow.y, elbow.z, way.pace))
	_look.set_shader_parameter(&"bow", Vector2(way.nod, way.tilt))


static func _picture(map: StringName) -> Texture2DArray:
	if not _pictures.has(map):
		_pictures[map] = TextureStack.of(LAYERS, OneSurface.MAPS[map], true)
	return _pictures[map]
