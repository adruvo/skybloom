class_name Store
extends Node3D
## The harbour store as a place: a long wall of jars and casings, a counter, a crate that
## fills with what is taken, and Rasmus, who fetches. Knows where goods stand, not what
## they cost.

const MODEL: PackedScene = preload("res://assets/models/store.glb")
## Far below the bay, where no other camera looks.
const PLACE: Vector3 = Vector3(0.0, -60.0, 0.0)
const WIDE: float = 4.6
## Boards for jars from top to bottom, then the one for casings.
const LEVELS: PackedFloat32Array = [1.898, 1.578, 1.258]
const CASING_LEVEL: float = 0.878
const ROWS: int = 3
const FRONT: float = -0.86
## The uprights of the shelves cut them into bays, so nothing stands behind a post.
const BAYS: int = 6
const BAY: float = 0.8067
const FIRST_POST: float = -0.12
const JARS: PackedFloat32Array = [0.153, 0.403, 0.653]
const CASINGS: PackedFloat32Array = [0.22, 0.585]
## Of a jar on the shelf, and of the one in the hand of the eye.
const SIZE: float = 1.25
const CLOSER: Vector3 = Vector3(0.0, 0.035, 0.12)
const CRATE_AT: Vector3 = Vector3(-0.1, 1.02, 0.2)
const BOY_AT: Vector3 = Vector3(-0.98, 0.0, -0.36)
const LAMP_GAP: float = 1.15
const LAMP_COLOUR: Color = Color(1.0, 0.8, 0.56)
## Other goods of a harbour, where no stars are sold yet.
const WARES: PackedStringArray = ["Ware1", "Ware2", "Ware3", "Ware4", "Ware5"]
## A soft light from the side of the buyer, so the boy has a face.
const FRONT_LIGHT: Vector3 = Vector3(-0.5, 1.75, 1.3)
const FLY_SECONDS: float = 0.5

var boy: Person

var _room: Workshop
var _goods: Array[Node3D] = []
var _rest: Array[Vector3] = []
## Paper tags and other goods, put up anew every evening.
var _extras: Array[Node3D] = []
var _chosen: int = -1
var _aim: float = 0.0
var _crate: MeshInstance3D
var _taken: int = 0
var _tag: MeshInstance3D
var _front: OmniLight3D
var _wares: Array[MeshInstance3D] = []


func _init(room: Workshop) -> void:
	_room = room
	position = PLACE
	var model: Node3D = MODEL.instantiate()
	Materials.dress(model)
	add_child(model)
	_crate = model.get_node("StoreCrate")
	_crate.position = CRATE_AT
	_tag = model.get_node("StoreTag")
	_tag.visible = false
	for ware: String in WARES:
		var piece: MeshInstance3D = model.get_node(ware)
		piece.visible = false
		_wares.append(piece)
	var lamp: MeshInstance3D = model.get_node("StoreLamp")
	for index: int in ceili(WIDE / LAMP_GAP) + 1:
		var place: Vector3 = Vector3(float(index) * LAMP_GAP, 2.12, -0.1)
		var shade: MeshInstance3D = lamp.duplicate()
		shade.position = place
		add_child(shade)
		_add_light(place + Vector3(0.0, -0.08, 0.1), 1.1)
	lamp.visible = false
	_front = _add_light(FRONT_LIGHT, 0.55)
	boy = Person.new("rasmus")
	add_child(boy)
	boy.position = BOY_AT


## Puts the goods of an evening on the boards. New ones carry a paper tag.
func stock_up(kinds: Array[int], casings: Array[int], comforts: Array[int], evening: int) -> void:
	for piece: Node3D in _goods + _extras:
		piece.queue_free()
	_goods.clear()
	_extras.clear()
	_rest.clear()
	for index: int in kinds.size():
		var jar: StarJar = StarJar.new(_room, kinds[index])
		jar.scale = Vector3.ONE * SIZE
		_put(jar, place_of(index, false))
		if evening > 0 and not Catalogue.kinds(evening - 1).has(kinds[index]):
			_add_tag(place_of(index, false))
	for index: int in casings.size():
		var ball: MeshInstance3D = _room.copy_of("Ball")
		var radius: float = Furnishing.CASING[casings[index]]
		ball.scale = Vector3.ONE * radius
		_put(ball, place_of(index, true) + Vector3(0.0, radius, 0.0))
		if evening > 0 and not Catalogue.casings(evening - 1).has(casings[index]):
			_add_tag(place_of(index, true))
	for index: int in comforts.size():
		var place: Vector3 = place_of(casings.size() + index, true)
		_put(_room.furnishing.on_shelf(comforts[index]), place)
	_fill_up(kinds.size(), casings.size() + comforts.size())


## No board stays empty: what was not sold yet makes room for the stars later.
func _fill_up(jars: int, low: int) -> void:
	for index: int in range(jars, BAYS * JARS.size() * ROWS):
		_put_ware(place_of(index, false), index)
	for index: int in range(low, BAYS * CASINGS.size()):
		_put_ware(place_of(index, true), index * 3 + 1)


func _put_ware(place: Vector3, number: int) -> void:
	var ware: MeshInstance3D = _wares[(number * 7 + number / 5) % _wares.size()].duplicate()
	ware.visible = true
	ware.position = place
	ware.rotation.y = sin(float(number) * 1.9) * 0.25
	add_child(ware)
	_extras.append(ware)


## Jars stand in columns of three, in the order in which they came. On the low board below
## them lie casings, then what makes a room comfortable.
static func place_of(index: int, is_low: bool) -> Vector3:
	if is_low:
		return Vector3(_along(index, CASINGS), CASING_LEVEL, FRONT)
	return Vector3(_along(index / ROWS, JARS), LEVELS[index % ROWS], FRONT)


static func _along(column: int, places: PackedFloat32Array) -> float:
	var bay: int = column / places.size()
	return FIRST_POST + float(bay) * BAY + places[column % places.size()]


## A good comes a little closer to whoever looks at it.
func choose(index: int) -> void:
	_chosen = index


## The boy and the crate go where the eye goes.
func follow(along: float) -> void:
	_aim = along


## A copy of the good flies into the crate.
func take(index: int) -> void:
	var piece: Node3D = _goods[index].duplicate(0)
	add_child(piece)
	piece.transform = _goods[index].transform
	var spot: Vector3 = Vector3(
		(float(_taken % 4) - 1.5) * 0.085, 0.06, (float(_taken / 4 % 2) - 0.5) * 0.1
	)
	_taken += 1
	boy.feel(Verdict.Mood.HAPPY)
	var tween: Tween = piece.create_tween().set_trans(Tween.TRANS_SINE)
	var seconds: float = 0.01 if Juice.reduced_motion else FLY_SECONDS
	var over: Vector3 = piece.position.lerp(_crate.position, 0.6) + Vector3(0.0, 0.3, 0.0)
	tween.tween_property(piece, "position", over, seconds * 0.55)
	tween.tween_property(piece, "position", _crate.position + spot, seconds * 0.45)
	tween.parallel().tween_property(piece, "scale", piece.scale * 0.8, seconds * 0.45)
	tween.tween_callback(piece.reparent.bind(_crate))


## There was only one of these.
func sell_out(index: int) -> void:
	_goods[index].visible = false


func good(index: int) -> Node3D:
	return _goods[index]


func _process(delta: float) -> void:
	var near: float = 1.0 - exp(-delta * 9.0)
	for index: int in _goods.size():
		var goal: Vector3 = _rest[index] + (CLOSER if index == _chosen else Vector3.ZERO)
		_goods[index].position = _goods[index].position.lerp(goal, near)
		if index == _chosen and not Juice.reduced_motion:
			_goods[index].rotation.y += delta * 0.7
	var slow: float = 1.0 if Juice.reduced_motion else 1.0 - exp(-delta * 3.2)
	_crate.position.x = lerpf(_crate.position.x, _aim + CRATE_AT.x, slow)
	boy.position.x = lerpf(boy.position.x, _aim + BOY_AT.x, slow)
	_front.position.x = _aim + FRONT_LIGHT.x


func _put(piece: Node3D, place: Vector3) -> void:
	piece.position = place
	add_child(piece)
	_goods.append(piece)
	_rest.append(place)


func _add_tag(place: Vector3) -> void:
	var tag: MeshInstance3D = _tag.duplicate()
	tag.visible = true
	tag.position = place + Vector3(0.0, -0.035, 0.135)
	add_child(tag)
	_extras.append(tag)
	var word: Label3D = Label3D.new()
	word.text = tr("SHOP_NEW")
	word.font_size = 60
	word.pixel_size = 0.0004
	word.outline_size = 0
	word.modulate = Palette.INK_RED
	word.position = Vector3(0.0, 0.0, 0.004)
	word.rotation.x = -deg_to_rad(14.0)
	tag.add_child(word)


func _add_light(place: Vector3, energy: float) -> OmniLight3D:
	var light: OmniLight3D = OmniLight3D.new()
	light.position = place
	light.light_color = LAMP_COLOUR
	light.light_energy = energy
	light.omni_range = 2.6
	light.light_specular = 0.5
	add_child(light)
	return light
