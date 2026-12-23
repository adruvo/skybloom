class_name Person
extends Node3D
## A customer as an actor: breathes, blinks, looks about, talks with the whole face and
## shows what a bloom did to them.

const MODEL: PackedScene = preload("res://assets/models/people.glb")
const IDS: PackedStringArray = [
	"marta",
	"twins",
	"edvin",
	"ada",
	"anselm",
	"ines",
	"signe",
	"holm",
	"rasmus",
	"birgit",
	"casimir",
	"torvald",
	"lene",
	"oda",
]
## Behind the counter on the step, in workshop space. Children stand on crates.
const AT_HATCH: Vector3 = Vector3(0.0, 0.1, -1.2)
const CRATE: float = 0.4
## Parts of the clothes that move with the breath.
const BREATHING: PackedStringArray = [
	"Dress",
	"Apron",
	"Jumper",
	"Dungarees",
	"Oilskin",
	"Coat",
	"Jacket",
	"Vest",
	"Shirt",
	"Cardigan"
]
## Eyes jump from one thing to the next and rest in between.
const GLANCE_SECONDS: Vector2 = Vector2(0.7, 2.6)
const GLANCE_TURN: Vector2 = Vector2(0.24, 0.1)
## Everyone stands so that their face is near this height in the hatch; differences stay.
const FACE_HEIGHT: float = 1.4
## What people hold, and what townspeople in other clothes leave at home.
const PROPS: PackedStringArray = [
	"Loaf",
	"Flag",
	"ToyBoat",
	"Lantern",
	"Books",
	"Watch",
	"Binoculars",
	"Crate",
	"Level",
	"Minutes",
	"Cane",
	"Cat",
	"CatFace",
	"Chain",
	"Soup",
	"Gauge",
	"Trumpet",
]
## So far a head turns to follow somebody, and this share of the way the head does; the eyes do
## the rest.
const MOST_TURN: Vector2 = Vector2(0.75, 0.35)
## From the neck to between the eyes.
const EYES: Vector3 = Vector3(0.0, 0.17, 0.08)
const HEAD_SHARE: float = 0.62
## Clothes and hair for the crowd, so that nobody meets their own double.
const WARDROBE: PackedStringArray = [
	"cloth_teal", "cloth_grey", "cloth_plum", "cloth_navy", "cloth_rust", "cloth_denim", "tweed"
]
const HAIR: PackedStringArray = ["hair_black", "hair_copper", "hair_grey", "hair_silver"]
const TALK_PACE: float = 11.0


## One face with its moving parts. The twins are two.
class Face:
	extends RefCounted
	var head: Node3D
	## The skin: its shape keys are the expressions.
	var skin: MeshInstance3D
	var keys: Dictionary[StringName, int] = {}
	var eyes: Array[Node3D] = []
	var gaze: Vector2 = Vector2.ZERO
	var glance: Vector2 = Vector2.ZERO
	var next_glance: float = 0.0
	var brows: Array[Node3D] = []
	var brow_rest: Array[float] = []
	var arm: Node3D
	var fore: Node3D
	## The free hand when it holds something that has to stay upright, like a flag.
	var carrying: Node3D
	var carry_rest: Vector3
	## The arm at rest from joint to joint.
	var upper: Vector3
	var lower: Vector3
	## Clothes and arms, lifted a little by every breath.
	var chest: Array[Node3D] = []
	var next_blink: float = 1.0
	var blinking: float = 0.0
	var offset: float = 0.0

	func press(key: StringName, amount: float) -> void:
		skin.set_blend_shape_value(keys[key], amount)


var id: String

var _own_way: Gesture
var _faces: Array[Face] = []
var _time: float = 0.0
var _talking: bool = false
var _smile: float = 0.2
var _sad: float = 0.0
var _lift: float = 0.0
var _wave: float = 0.0
var _gesture: float = 0.0
var _wanted: Dictionary[StringName, float] = {
	&"smile": 0.2, &"sad": 0.0, &"lift": 0.0, &"wave": 0.0, &"up": 0.0
}
var _up: float = 0.0
var _seen: Vector3 = Vector3.INF


func _init(who: String) -> void:
	id = who
	_own_way = Gesture.new(who)
	var everyone: Node3D = MODEL.instantiate()
	var body: Node3D = everyone.get_node(id)
	body.owner = null
	for child: Node in body.find_children("*", "", true, false):
		child.owner = null
	everyone.remove_child(body)
	everyone.free()
	Materials.dress(body)
	add_child(body)
	if id == "twins":
		_add_face(body.get_node("Pim"), 0.0)
		_add_face(body.get_node("Tove"), 1.7)
	else:
		_add_face(body, 0.0)


## A townsperson of the same build in other clothes, without the thing in the hand.
func disguise(look: int) -> void:
	for node: Node in find_children("*", "MeshInstance3D", true, false):
		var piece: MeshInstance3D = node
		if PROPS.has(String(piece.name).rstrip("_0123456789")):
			piece.visible = false
			continue
		for surface: int in piece.mesh.get_surface_count():
			var worn: String = piece.mesh.surface_get_material(surface).resource_name
			var choice: PackedStringArray = PackedStringArray()
			if worn.begins_with("cloth_") or worn == "oilskin":
				choice = WARDROBE
			elif worn.begins_with("hair_"):
				choice = HAIR
			if not choice.is_empty():
				var pick: int = posmod(hash(worn) + look, choice.size())
				piece.set_surface_override_material(surface, Materials.named(choice[pick]))


## Where the hair or the hat ends, in the world.
func crown() -> float:
	var result: float = -INF
	for face: Face in _faces:
		for node: Node in face.head.find_children("*", "MeshInstance3D", true, false):
			var piece: MeshInstance3D = node
			result = maxf(result, (piece.global_transform * piece.get_aabb()).end.y)
	return result


func stand_at_hatch() -> void:
	position = Workshop.PLACE + AT_HATCH
	if id != "twins":
		position.y += (FACE_HEIGHT - _faces[0].head.position.y) * 0.7
	if id == "twins":
		position.y += CRATE
	rotation.y = 0.0


## True for a line that begins with the name of this person, like "Holm: I have made a hook."
func says(line: String) -> bool:
	var speaker: String = line.get_slice(":", 0)
	return speaker != line and tr("PERSON_%s" % id.to_upper()).contains(speaker)


func talk(on: bool) -> void:
	_talking = on


## Shows a mood until the next one.
func feel(mood: Verdict.Mood) -> void:
	_show_cat(mood != Verdict.Mood.PUZZLED)
	match mood:
		Verdict.Mood.MOVED:
			_want(0.8, 0.0, 1.0, 1.0)
		Verdict.Mood.HAPPY:
			_want(1.0, 0.0, 0.6, 0.0)
		Verdict.Mood.KIND:
			_want(0.35, 0.0, 0.3, 0.0)
		Verdict.Mood.PUZZLED:
			_want(0.0, 0.7, -0.5, 0.0)


## An animal that was startled is inside the coat, all of it.
func _show_cat(on: bool) -> void:
	for node: Node in find_children("Cat*", "MeshInstance3D", true, false):
		var piece: MeshInstance3D = node
		piece.visible = on


func relax() -> void:
	_show_cat(true)
	_want(0.25, 0.0, 0.0, 0.0)


## Looks at a place in the world, for example at whoever stands behind the counter. INF: at
## nothing in particular.
func notice(place: Vector3) -> void:
	_seen = place


## Head back, eyes on the sky.
func look_up(on: bool) -> void:
	_wanted[&"up"] = 1.0 if on else 0.0


func _want(smile: float, sad: float, lift: float, wave: float) -> void:
	_wanted[&"smile"] = smile
	_wanted[&"sad"] = sad
	_wanted[&"lift"] = lift
	_wanted[&"wave"] = wave


func _process(delta: float) -> void:
	_time += delta
	var ease_in: float = 1.0 - exp(-delta * 5.0)
	_smile = lerpf(_smile, _wanted[&"smile"], ease_in)
	_sad = lerpf(_sad, _wanted[&"sad"], ease_in)
	_lift = lerpf(_lift, _wanted[&"lift"], ease_in)
	_wave = lerpf(_wave, _wanted[&"wave"], ease_in)
	_gesture = lerpf(_gesture, 1.0 if _talking else 0.0, ease_in)
	_up = lerpf(_up, _wanted[&"up"], 1.0 - exp(-delta * 2.5))
	for face: Face in _faces:
		_act(face, delta)


func _act(face: Face, delta: float) -> void:
	var time: float = _time + face.offset
	var still: float = 0.35 if Juice.reduced_motion else 1.0
	var nod: float = sin(time * 5.2) * 0.035 if _talking else 0.0
	var toward: Vector2 = _turn_to_seen(face) * (1.0 - _up)
	var idle: float = sin(time * 0.43) * 0.09 + sin(time * 0.9 + 1.0) * 0.03
	face.head.rotation = Vector3(
		(
			(sin(time * 1.3) * 0.015 + nod) * still
			- _up * 0.42
			+ _wave * _own_way.nod
			- toward.y * HEAD_SHARE
		),
		idle * still * (1.0 - _up * 0.6) + toward.x * HEAD_SHARE,
		sin(time * 0.31) * 0.035 * still + _sad * 0.09 + _wave * _own_way.tilt
	)
	_open_mouth(face, time)
	_blink(face, time, delta)
	_look(face, time, delta, toward)
	for index: int in face.brows.size():
		var side: float = -1.0 if index == 0 else 1.0
		face.brows[index].position.y = face.brow_rest[index] + _lift * 0.007 + _sad * 0.003
		face.brows[index].rotation.z = side * (-_sad * 0.35 - _lift * 0.06)
	_move_arm(face, time, still)
	var breath: float = 1.0 + (sin(time * 1.35) * 0.5 + 0.5) * 0.011
	for cloth: Node3D in face.chest:
		cloth.scale = Vector3(1.0, 1.0, breath)


## The free hand talks along, hangs or flies up. The other one keeps what it holds.
func _move_arm(face: Face, time: float, still: float) -> void:
	var swing: float = sin(time * 1.35) * 0.018 * still
	var talk: float = _gesture * (0.5 + 0.5 * sin(time * 2.3)) * still
	var beat: float = _gesture * sin(time * 4.1) * 0.12 * still
	var shake: float = _wave * sin(time * 8.0) * 0.16 * still
	var arm: Quaternion = Quaternion.from_euler(Vector3(swing - talk * 0.12, 0.0, 0.0))
	var fore: Quaternion = Quaternion.from_euler(Vector3(-talk * 0.3, talk * 0.18, beat))
	var moved: Array[Quaternion] = _own_way.reach(
		face.arm.position, face.head.position, face.upper, face.lower, time * still
	)
	face.arm.quaternion = arm.slerp(moved[0], _wave)
	face.fore.quaternion = fore.slerp(moved[1], _wave)
	if face.carrying != null:
		face.carrying.rotation = face.carry_rest + Vector3(_wave * 1.2, 0.0, shake)


func _open_mouth(face: Face, time: float) -> void:
	var open: float = 0.0
	var round_lips: float = 0.0
	if _talking:
		var wave: float = sin(time * TALK_PACE) * 0.5 + sin(time * TALK_PACE * 1.71) * 0.35
		open = clampf(wave + 0.35, 0.0, 1.0)
		round_lips = clampf(sin(time * TALK_PACE * 0.43 + 0.8) * 1.4 - 0.5, 0.0, 0.8)
	var amazed: float = _up * 0.45 * _wanted[&"up"]
	face.press(&"Smile", _smile * (1.0 - open * 0.45))
	face.press(&"Open", maxf(open * (1.0 - round_lips), amazed))
	face.press(&"Round", round_lips * minf(open * 1.5, 1.0))
	face.press(&"Sad", _sad)


func _blink(face: Face, time: float, delta: float) -> void:
	if time > face.next_blink:
		face.next_blink = time + 2.2 + fposmod(sin(time * 91.7) * 43.0, 3.4)
		face.blinking = 1.0
	face.blinking = maxf(face.blinking - delta * 7.0, 0.0)
	face.press(&"Blink", clampf(sin(face.blinking * PI) + _sad * 0.16, 0.0, 1.0))
	face.press(&"Wide", clampf(_lift * 0.7 + _up * 0.5, 0.0, 1.0))


## Looks at whoever stands at the counter, away for a moment, back again. A jump, then rest.
func _look(face: Face, time: float, delta: float, toward: Vector2) -> void:
	if time > face.next_glance:
		var chance: float = fposmod(sin(time * 57.3) * 917.0, 1.0)
		var wait: float = lerpf(GLANCE_SECONDS.x, GLANCE_SECONDS.y, chance)
		face.next_glance = time + wait
		var away: Vector2 = Vector2(sin(chance * 41.0), cos(chance * 67.0)) * GLANCE_TURN
		face.glance = Vector2.ZERO if chance > 0.45 else away
	face.gaze = face.gaze.lerp(face.glance, 1.0 - exp(-delta * 28.0))
	var level: Vector3 = face.head.rotation
	var turn: float = clampf(face.gaze.x + toward.x - level.y * (1.0 - _up), -0.42, 0.42)
	var rise: float = clampf(
		face.gaze.y + toward.y + level.x * (1.0 - _up) + _up * 0.3 - _sad * 0.16, -0.3, 0.34
	)
	for eye: Node3D in face.eyes:
		eye.rotation = Vector3(-rise, turn, 0.0)


## Turn and rise from straight ahead to the place this person looks at.
func _turn_to_seen(face: Face) -> Vector2:
	if not _seen.is_finite() or not is_inside_tree():
		return Vector2.ZERO
	var body: Node3D = face.head.get_parent_node_3d()
	var way: Vector3 = body.to_local(_seen) - face.head.position - EYES
	var flat: float = Vector2(way.x, way.z).length()
	return Vector2(atan2(way.x, way.z), atan2(way.y, flat)).clamp(-MOST_TURN, MOST_TURN)


func _add_face(root: Node, offset: float) -> void:
	var face: Face = Face.new()
	face.offset = offset
	face.head = _part(root, "Head")
	face.arm = _part(root, "ArmFree")
	face.fore = _part(face.arm, "Fore")
	var hand: Node3D = _part(face.fore, "ArmFreeHand")
	face.upper = face.fore.position
	face.lower = hand.position
	if hand.get_child_count() > 0:
		face.carrying = hand
		face.carry_rest = hand.rotation
	face.skin = face.head
	var mesh: ArrayMesh = face.skin.mesh
	for key: int in mesh.get_blend_shape_count():
		face.keys[mesh.get_blend_shape_name(key)] = key
	for side: String in ["R", "L"]:
		face.eyes.append(_part(face.head, "Eye" + side))
		var brow: Node3D = _part(face.head, "Brow" + side)
		face.brows.append(brow)
		face.brow_rest.append(brow.position.y)
	for child: Node in root.get_children():
		if child is MeshInstance3D and child != face.head and child != face.arm:
			if BREATHING.has(String(child.name).rstrip("_0123456789")):
				face.chest.append(child)
	_faces.append(face)


## Blender numbers repeated names (Head, Head_001), so parts are found by how they begin.
static func _part(root: Node, begins: String) -> Node:
	for child: Node in root.get_children():
		if String(child.name).begins_with(begins):
			return child
	return null
