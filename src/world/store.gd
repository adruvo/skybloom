class_name Store
extends Node3D
## The harbour store as a place: a long wall of jars and casings, a counter, a crate that
## fills with what is taken, and Rasmus, who fetches. Knows where goods stand, not what
## they cost.

## Far below the bay, where no other camera looks.
const PLACE: Vector3 = Vector3(0.0, -60.0, 0.0)
## Of a jar on the shelf, and of the one in the hand of the eye.
const SIZE: float = 1.25
## Wares of other people, away from the edge.
const BACK: Vector3 = Vector3(0.0, 0.0, -0.05)
const TICKET: Vector3 = Vector3(0.0, -0.032, 0.165)
## The boards keep the light of the lamps from the tickets, so these are large and pale.
const TICKET_SIZE: float = 1.5
const TICKET_PAPER: Color = Color(0.93, 0.86, 0.7)
const TICKET_GLOW: float = 0.4
const PRICE_HIGH: int = 110
const SIGN_HIGH: int = 100
const AMBER: Color = Color(0.98, 0.7, 0.3)
const SIGN_PAINT: Color = Color(0.93, 0.85, 0.68)
const CLOSER: Vector3 = Vector3(0.0, 0.035, 0.12)
const CRATE_AT: Vector3 = Vector3(-0.1, 1.02, 0.2)
const BOY_AT: Vector3 = Vector3(-0.98, 0.0, -0.36)
const LAMP_GAP: float = 1.15
## High enough to leave the beam with the names free.
const LAMP_HIGH: float = 2.42
const LIGHT_BELOW: Vector3 = Vector3(0.0, -0.38, 0.1)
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
## What was taken since the door opened, and which good each of them is.
var _taken: Dictionary[Node3D, int] = {}
var _tag: MeshInstance3D
var _amber: StandardMaterial3D = StandardMaterial3D.new()
var _pale: StandardMaterial3D = StandardMaterial3D.new()
var _front: OmniLight3D
var _wares: Array[MeshInstance3D] = []


func _init(room: Workshop) -> void:
	_room = room
	position = PLACE
	var model: Node3D = Depot.model(Depot.STORE)
	Materials.dress(model)
	add_child(model)
	_crate = model.get_node("StoreCrate")
	_crate.position = CRATE_AT
	_tag = model.get_node("StoreTag")
	_tag.visible = false
	_amber.albedo_color = AMBER
	_pale.albedo_color = TICKET_PAPER
	for paper: StandardMaterial3D in [_amber, _pale]:
		paper.emission_enabled = true
		paper.emission = paper.albedo_color
		paper.emission_energy_multiplier = TICKET_GLOW
	_amber.roughness = 0.9
	_pale.roughness = 0.9
	for ware: String in WARES:
		var piece: MeshInstance3D = model.get_node(ware)
		piece.visible = false
		_wares.append(piece)
	var lamp: MeshInstance3D = model.get_node("StoreLamp")
	for index: int in ceili(StorePlan.WIDE / LAMP_GAP) + 1:
		var place: Vector3 = Vector3(float(index) * LAMP_GAP, LAMP_HIGH, -0.1)
		var shade: MeshInstance3D = lamp.duplicate()
		shade.position = place
		add_child(shade)
		_add_light(place + LIGHT_BELOW, 1.1)
	lamp.visible = false
	_front = _add_light(FRONT_LIGHT, 0.55)
	boy = Person.new("rasmus")
	add_child(boy)
	boy.position = BOY_AT


## Puts the goods of an evening on the boards. Every one has a ticket with its price, and what
## came today has an amber one; whatever has no ticket is not for sale to a fireworks maker.
func stock_up(plan: StorePlan, others: Array[StoreGood], prices: PackedInt32Array) -> void:
	for piece: Node3D in _goods + _extras + _taken.keys():
		piece.queue_free()
	_taken.clear()
	_goods.clear()
	_extras.clear()
	_rest.clear()
	for index: int in plan.kinds.size():
		var jar: StarJar = StarJar.new(_room, plan.kinds[index])
		jar.scale = Vector3.ONE * SIZE
		_put(jar, StorePlan.jar_at(plan.cells[index]))
	for place: int in others.size():
		var lift: Vector3 = Vector3.ZERO
		var piece: MeshInstance3D = null
		if others[place].is_casing():
			piece = _room.copy_of("Ball")
			lift.y = Furnishing.CASING[others[place].id()]
			piece.scale = Vector3.ONE * lift.y
		else:
			piece = _room.furnishing.on_shelf(others[place].id())
			# What hangs on a wall at home stands on the board here.
			lift.y = -piece.get_aabb().position.y * piece.scale.y
		_put(piece, StorePlan.low_at(place) + lift)
	for index: int in prices.size():
		var price: Label3D = _lettering(str(absi(prices[index])), PRICE_HIGH, Palette.INK_RED)
		var is_new: bool = prices[index] < 0
		if index < plan.kinds.size():
			var jar: StarJar = _goods[index]
			jar.write(price, _amber if is_new else null)
		else:
			_add_ticket(StorePlan.low_at(index - plan.kinds.size()), price, is_new)
	for family: int in plan.families:
		var place: Vector3 = StorePlan.sign_at(plan.families[family])
		_paint_sign(place, StarFamilies.name_key(family), plan.sign_room(family))
	_fill_up(plan, others.size())


## No board stays empty: what was not sold yet makes room for the stars later. These things
## stand further back.
func _fill_up(plan: StorePlan, low: int) -> void:
	for cell: int in StorePlan.BAYS * StorePlan.JARS.size() * StorePlan.ROWS:
		if not plan.cells.has(cell):
			_put_ware(StorePlan.jar_at(cell), cell)
	for place: int in range(low, StorePlan.BAYS * StorePlan.LOW.size()):
		_put_ware(StorePlan.low_at(place), place * 3 + 1)


func _put_ware(place: Vector3, number: int) -> void:
	var ware: MeshInstance3D = _wares[(number * 7 + number / 5) % _wares.size()].duplicate()
	ware.visible = true
	ware.position = place + BACK
	ware.rotation.y = sin(float(number) * 1.9) * 0.25
	add_child(ware)
	_extras.append(ware)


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
		(float(_taken.size() % 4) - 1.5) * 0.085, 0.06, (float(_taken.size() / 4 % 2) - 0.5) * 0.1
	)
	_taken[piece] = index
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


## It is on the shelf again.
func put_back(index: int) -> void:
	_goods[index].visible = true
	var piece: Node3D = _taken.find_key(index)
	if piece != null:
		_taken.erase(piece)
		piece.queue_free()


## How many things lie in the crate, or are on their way into it.
func in_crate() -> int:
	return _taken.size()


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


func _add_ticket(place: Vector3, price: Label3D, is_new: bool) -> void:
	var ticket: MeshInstance3D = _tag.duplicate()
	ticket.visible = true
	ticket.position = place + TICKET
	add_child(ticket)
	_extras.append(ticket)
	ticket.scale = Vector3.ONE * TICKET_SIZE
	ticket.set_surface_override_material(0, _amber if is_new else _pale)
	price.position = Vector3(0.0, 0.0, 0.009)
	price.rotation.x = -deg_to_rad(14.0)
	ticket.add_child(price)


## Lettering on the beam, in the paint that was left over from the boat.
func _paint_sign(place: Vector3, key: String, room: float) -> void:
	var words: Label3D = _lettering(tr(key), SIGN_HIGH, SIGN_PAINT)
	words.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	words.shaded = true
	words.position = place
	words.scale = Vector3.ONE * minf(1.0, room / words.get_aabb().size.x)
	add_child(words)
	_extras.append(words)


static func _lettering(text: String, high: int, colour: Color) -> Label3D:
	var result: Label3D = Label3D.new()
	result.text = text
	result.font_size = high
	result.pixel_size = 0.0004
	result.outline_size = 0
	result.modulate = colour
	return result


func _add_light(place: Vector3, energy: float) -> OmniLight3D:
	var light: OmniLight3D = OmniLight3D.new()
	light.position = place
	light.light_color = LAMP_COLOUR
	light.light_energy = energy
	light.omni_range = 2.6
	light.light_specular = 0.5
	add_child(light)
	return light
