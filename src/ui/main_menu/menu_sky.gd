class_name MenuSky
extends Node3D
## The bay behind the menu with a slow, never ending rehearsal over it. It is built while the menu
## already stands before a still picture of the same bay.

## The bay is there and can be shown.
signal opened

const PAUSE: Vector2 = Vector2(2.2, 4.2)
## Ready shells: [tool, layer, family, colour, second colour, casing, charge]
const SHELLS: Array[Array] = [
	[Catalogue.Tool.POUR, 0, StarFamilies.Id.WILLOW, StarColours.Id.GOLD, StarKind.SAME, 2, 0.5],
	[Catalogue.Tool.POUR, 0, StarFamilies.Id.PEONY, StarColours.Id.TEAL, StarKind.SAME, 2, 0.7],
	[
		Catalogue.Tool.POUR,
		0,
		StarFamilies.Id.CHRYSANTHEMUM,
		StarColours.Id.ORANGE,
		StarKind.SAME,
		2,
		0.6
	],
	[Catalogue.Tool.RING, 3, StarFamilies.Id.COMET, StarColours.Id.PINK, StarKind.SAME, 2, 0.6],
	[
		Catalogue.Tool.POUR,
		0,
		StarFamilies.Id.CHANGING,
		StarColours.Id.VIOLET,
		StarColours.Id.LEMON,
		2,
		0.6
	],
	[Catalogue.Tool.POUR, 0, StarFamilies.Id.GLITTER, StarColours.Id.SILVER, StarKind.SAME, 2, 0.5],
]

var _air: OpenAir
var _warm_up: WarmUp
var _blooms: Array[Bloom] = []
var _wait: float = 2.6
var _rng: SimRng = SimRng.new(11)
var _next: int = 0
var _is_wanted: bool = false


func _ready() -> void:
	set_process(false)
	NoisePicture.prepare()
	Depot.ask_for(Depot.for_the_bay())
	# A little in every frame, so that the words of the menu answer.
	var scripts: PackedStringArray = Depot.scripts()
	while not scripts.is_empty():
		if not await _next_picture():
			return
		scripts = Depot.read_some(scripts)
	for row: Array in SHELLS:
		if not await _next_picture():
			return
		_blooms.append(BloomBuilder.build(_design(row)))
	if not await _read(Depot.for_the_bay()):
		return
	Depot.ask_for(Depot.for_the_game())
	_open()
	# The first picture takes longest: only now the card gets to know every surface of the town.
	for frame: int in 2:
		await RenderingServer.frame_post_draw
	opened.emit()
	if await _read(Depot.for_the_game()):
		_warm_up.go_on()


## Waits until these files are there. False when the menu has been left before that.
func _read(files: PackedStringArray) -> bool:
	Depot.ask_for(files)
	while not (Depot.is_quiet() and NoisePicture.is_quiet()):
		if not await _next_picture():
			return false
	Depot.collect()
	return true


## Lets the menu draw and answer. False when it has been left meanwhile.
func _next_picture() -> bool:
	await get_tree().process_frame
	return is_inside_tree()


func _open() -> void:
	_warm_up = WarmUp.new()
	add_child(_warm_up)
	_air = OpenAir.new()
	add_child(_air)
	_air.rig.cut_to("menu")
	var saved: Dictionary = Fields.table(Save.data, "story")
	if not saved.is_empty():
		var story: Campaign = Campaign.from_dict(saved)
		_air.bay.set_season(Season.snow(story), Season.ice(story), Season.green(story))
		_air.bay.set_gifts(story.goods)
		_air.bay.set_beacon(Beacon.tonight(story))
	if _is_wanted:
		begin()


## Starts the rehearsal, as soon as there is a sky. The first shell is already opening.
func begin() -> void:
	_is_wanted = true
	if _air != null:
		set_process(true)
		_launch(-_blooms[0].burst_at)


func _process(delta: float) -> void:
	_wait -= delta
	if _wait > 0.0:
		return
	_wait = _rng.range_float(PAUSE.x, PAUSE.y)
	_launch(0.0)


func _launch(later: float) -> void:
	_air.launch(_blooms[_next], Bay.mortar(_rng.range_int(0, 2), 3), later)
	_next = (_next + 1) % _blooms.size()


func _design(row: Array) -> ShellDesign:
	var tool: Catalogue.Tool = row[0]
	var layer: BenchGeometry.Layer = row[1]
	var kind: int = StarKind.pack(_whole(row[2]), _whole(row[3]), _whole(row[4]))
	var design: ShellDesign = ShellDesign.new()
	design.casing = _whole(row[5])
	design.charge = row[6]
	design.wraps = ShellDesign.MAX_WRAPS
	for slot: Vector3 in BenchGeometry.slots(tool, design.casing, layer, 0.86):
		if design.lower.size() < design.half_capacity():
			design.lower.append(slot)
			design.lower_kinds.append(kind)
	return design


static func _whole(value: Variant) -> int:
	return value
