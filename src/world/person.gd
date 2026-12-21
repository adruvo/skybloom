class_name Person
extends Node3D
## A customer as an actor: breathes, blinks, looks about, talks with the whole face and
## shows what a bloom did to them.

const MODEL: PackedScene = preload("res://assets/models/people.glb")
const IDS: PackedStringArray = ["marta", "twins", "edvin", "ada", "anselm", "ines"]
## Behind the counter, in workshop space. Children stand on crates.
const AT_HATCH: Vector3 = Vector3(0.0, -0.06, -1.3)
const CRATE: float = 0.4
const TALK_PACE: float = 11.0


## One face with its moving parts. The twins are two.
class Face:
	extends RefCounted
	var head: Node3D
	var mouth: MeshInstance3D
	var lids: Array[Node3D] = []
	var brows: Array[Node3D] = []
	var brow_rest: Array[float] = []
	var arms: Array[Node3D] = []
	var next_blink: float = 1.0
	var blinking: float = 0.0
	var offset: float = 0.0


var id: String

var _faces: Array[Face] = []
var _time: float = 0.0
var _talking: bool = false
var _smile: float = 0.2
var _sad: float = 0.0
var _lift: float = 0.0
var _wave: float = 0.0
var _wanted: Dictionary[StringName, float] = {
	&"smile": 0.2, &"sad": 0.0, &"lift": 0.0, &"wave": 0.0, &"up": 0.0
}
var _up: float = 0.0


func _init(who: String) -> void:
	id = who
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


func stand_at_hatch() -> void:
	position = Workshop.PLACE + AT_HATCH
	if id == "twins":
		position.y += CRATE
	rotation.y = 0.0


func talk(on: bool) -> void:
	_talking = on


## Shows a mood until the next one.
func feel(mood: Verdict.Mood) -> void:
	match mood:
		Verdict.Mood.MOVED:
			_want(0.8, 0.0, 1.0, 1.0)
		Verdict.Mood.HAPPY:
			_want(1.0, 0.0, 0.6, 0.45)
		Verdict.Mood.KIND:
			_want(0.35, 0.0, 0.3, 0.0)
		Verdict.Mood.PUZZLED:
			_want(0.0, 0.7, -0.5, 0.0)


func relax() -> void:
	_want(0.25, 0.0, 0.0, 0.0)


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
	_up = lerpf(_up, _wanted[&"up"], 1.0 - exp(-delta * 2.5))
	for face: Face in _faces:
		_act(face, delta)


func _act(face: Face, delta: float) -> void:
	var time: float = _time + face.offset
	var still: float = 0.35 if Juice.reduced_motion else 1.0
	var nod: float = sin(time * 5.2) * 0.035 if _talking else 0.0
	var idle: float = sin(time * 0.43) * 0.09 + sin(time * 0.9 + 1.0) * 0.03
	face.head.rotation = Vector3(
		(sin(time * 1.3) * 0.015 + nod) * still - _up * 0.42,
		idle * still * (1.0 - _up * 0.6),
		sin(time * 0.31) * 0.035 * still + _sad * 0.09
	)
	_open_mouth(face, time)
	_blink(face, time, delta)
	for index: int in face.brows.size():
		var side: float = -1.0 if index == 0 else 1.0
		face.brows[index].position.y = face.brow_rest[index] + _lift * 0.007 + _sad * 0.003
		face.brows[index].rotation.z = side * (-_sad * 0.35 - _lift * 0.06)
	for index: int in face.arms.size():
		var side: float = -1.0 if index == 0 else 1.0
		var swing: float = sin(time * 1.1 + float(index)) * 0.025
		var gesture: float = sin(time * 2.3 + float(index) * 1.9) * 0.12 if _talking else 0.0
		var up: float = _wave * (0.5 + 0.12 * sin(time * 7.0 + float(index)))
		face.arms[index].rotation = Vector3(
			(swing - gesture) * still - up * 0.9, 0.0, side * up * 0.35
		)


func _open_mouth(face: Face, time: float) -> void:
	var open: float = 0.0
	if _talking:
		var wave: float = sin(time * TALK_PACE) * 0.5 + sin(time * TALK_PACE * 1.71) * 0.35
		open = clampf(wave + 0.35, 0.0, 1.0)
	face.mouth.set_blend_shape_value(0, _smile)
	face.mouth.set_blend_shape_value(1, maxf(open, _up * 0.45 * _wanted[&"up"]))
	face.mouth.set_blend_shape_value(2, _sad)


func _blink(face: Face, time: float, delta: float) -> void:
	if time > face.next_blink:
		face.next_blink = time + 2.2 + fposmod(sin(time * 91.7) * 43.0, 3.4)
		face.blinking = 1.0
	face.blinking = maxf(face.blinking - delta * 7.0, 0.0)
	var closed: float = sin(face.blinking * PI)
	var rest: float = 0.5 - _lift * 0.12 + _smile * 0.06
	for lid: Node3D in face.lids:
		lid.rotation.x = lerpf(rest, 1.55, closed)


func _add_face(root: Node, offset: float) -> void:
	var face: Face = Face.new()
	face.offset = offset
	face.head = _part(root, "Head")
	face.mouth = _part(face.head, "Mouth")
	for side: String in ["R", "L"]:
		var lid: Node3D = _part(face.head, "Lid" + side)
		var brow: Node3D = _part(face.head, "Brow" + side)
		var arm: Node3D = _part(root, "Arm" + side)
		face.lids.append(lid)
		face.brows.append(brow)
		face.brow_rest.append(brow.position.y)
		face.arms.append(arm)
	_faces.append(face)


## Blender numbers repeated names (Head, Head_001), so parts are found by how they begin.
static func _part(root: Node, begins: String) -> Node:
	for child: Node in root.get_children():
		if String(child.name).begins_with(begins):
			return child
	return null
