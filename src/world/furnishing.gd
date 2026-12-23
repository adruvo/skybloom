class_name Furnishing
extends Node3D
## What the workshop has collected: a jar for every kind of star that was bought, casings on
## the low boards, moulds on the wall, what people have left and what makes it comfortable.
## The room starts nearly empty and is full at the end.

const LEVELS: PackedFloat32Array = [1.44, 1.797, 2.158]
const LOW_LEVEL: float = 0.638
## Free places on each of the two boards of a level, left and right of the hatch. Books and
## a clock take up the rest.
const PLACES: PackedInt32Array = [10, 10, 7]
const PITCH: float = 0.132
const FIRST: float = 0.6
const SHELF: Vector3 = Vector3(2.12, 0.0, -0.65)
const RACK_DEEP: float = -0.56
## Radius of a casing on the low board, by size.
const CASING: PackedFloat32Array = [0.075, 0.095, 0.12, 0.145, 0.17]
const MOST_CASINGS: int = 8
const WALL: Vector3 = Vector3(-3.11, 1.62, -0.1)
const HANGING: float = 3.2
const CUTTERS: Dictionary[int, String] = {
	Catalogue.Tool.HEART: "CutterHeart",
	Catalogue.Tool.STAR: "CutterStar",
	Catalogue.Tool.SPIRAL: "CutterSpiral",
	Catalogue.Tool.LETTER_G: "CutterLetterG",
	Catalogue.Tool.LETTER_R: "CutterLetterR",
	Catalogue.Tool.FISH: "CutterFish",
	Catalogue.Tool.CROWN: "CutterCrown",
}

## Tallest thing that stands on a board of the store.
const HIGHEST: float = 0.34
## What lies on a board of the store in another form than in the workshop.
const ROLLED: PackedStringArray = ["RUG", "BELT"]
const BOAT: String = "MODEL_BOAT"
const LAMP: String = "SHIP_LAMP"
const LAMP_LIGHT: Vector3 = Vector3(-1.95, 2.3, 0.2)

var _room: Workshop
## The light of the ship's lamp in the dark half of the room.
var _glow: OmniLight3D


func _init(room: Workshop) -> void:
	_room = room
	_glow = OmniLight3D.new()
	_glow.position = LAMP_LIGHT
	_glow.light_color = Workshop.LAMP_COLOUR
	_glow.light_energy = 0.9
	_glow.omni_range = 3.4
	_glow.light_specular = 0.3
	_glow.visible = false
	_room.add_child(_glow)


## Puts up what belongs to the story as it is now.
func show_story(story: Campaign) -> void:
	for piece: Node in get_children():
		remove_child(piece)
		piece.queue_free()
	var owned: PackedStringArray = Keepsakes.owned(story.verdicts)
	for row: Array in Keepsakes.TABLE:
		var id: String = row[0]
		_room.part("Keep_" + id).visible = owned.has(id)
	for id: int in Goods.TABLE.size():
		if Goods.group(id) != Goods.Group.GIFT:
			_show_comfort(Goods.name_of(id), story.goods.has(Goods.name_of(id)))
	for thing: String in Leftovers.all():
		_room.part("Left_" + thing).visible = Leftovers.on(story.evening).has(thing)
	_put_up_jars(story)
	_put_up_casings(story.stock)
	_hang_moulds(story.evening)


## Something as it stands in the store. Rug and belt are rolled up there, big things are only there
## as a small model.
func on_shelf(good: int) -> MeshInstance3D:
	var part: String = Goods.name_of(good)
	if Goods.group(good) == Goods.Group.GIFT:
		return _room.copy_of("GiftModel_" + part)
	var piece: MeshInstance3D = _room.copy_of(
		("ComfortRolled_" if ROLLED.has(part) else "Comfort_") + part
	)
	var high: float = piece.get_aabb().size.y
	if high > HIGHEST:
		piece.scale = Vector3.ONE * HIGHEST / high
	return piece


func _show_comfort(comfort: String, owned: bool) -> void:
	_room.part("Comfort_" + comfort).visible = owned
	if comfort == BOAT:
		_room.part("ComfortUnder_" + BOAT).visible = owned
	if comfort == LAMP:
		_glow.visible = owned


func _put_up_jars(story: Campaign) -> void:
	var places: Array[Vector3] = jar_places()
	var next: int = 0
	for kind: int in Catalogue.kinds(story.evening):
		var count: int = story.stock.star_count(kind)
		if count == 0 or next >= places.size():
			continue
		var jar: StarJar = StarJar.new(_room, kind)
		jar.show_count(kind, count)
		jar.position = places[next]
		jar.rotation.y = sin(float(next) * 2.4) * 0.3
		add_child(jar)
		next += 1


## From the hatch outwards, the board at eye level first.
static func jar_places() -> Array[Vector3]:
	var result: Array[Vector3] = []
	for level: int in LEVELS.size():
		for side: int in 2:
			for index: int in PLACES[level]:
				var along: float = SHELF.x - FIRST + float(index) * PITCH
				if side == 0:
					along = -along
				elif level == LEVELS.size() - 1:
					along -= 0.02
				result.append(Vector3(along, LEVELS[level], SHELF.z))
	return result


func _put_up_casings(stock: Stock) -> void:
	var x: float = 1.5
	var left: int = MOST_CASINGS
	for casing: int in CASING.size():
		for number: int in mini(stock.casing_count(casing), left):
			var radius: float = CASING[casing]
			var ball: MeshInstance3D = _room.copy_of("Ball")
			ball.scale = Vector3.ONE * radius
			x += radius
			var side: float = 1.0 if x < 2.7 else -1.0
			var along: float = x if x < 2.7 else 1.5 + x - 2.7
			ball.position = Vector3(along * side, LOW_LEVEL + radius, RACK_DEEP)
			ball.rotation = Vector3(0.4, float(number) * 1.3, 0.2)
			x += radius + 0.012
			add_child(ball)
			left -= 1


func _hang_moulds(evening: int) -> void:
	var tools: Array[int] = Catalogue.tools(evening)
	var hung: int = 0
	for tool: int in CUTTERS:
		if not tools.has(tool):
			continue
		var mould: MeshInstance3D = _room.copy_of(CUTTERS[tool])
		var row: int = hung % 2
		mould.basis = Basis(Vector3.BACK, -PI * 0.5) * Basis(Vector3.UP, PI * 0.5)
		mould.scale = Vector3.ONE * HANGING
		mould.position = WALL + Vector3(0.0, 0.32 * float(row), 0.28 * float(hung))
		add_child(mould)
		hung += 1
