class_name MenuSky
extends Node3D
## The bay behind the menu with a slow, never ending rehearsal over it.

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

var _world: World = World.new()
var _blooms: Array[Bloom] = []
var _wait: float = 2.6
var _rng: SimRng = SimRng.new(11)
var _next: int = 0


func _ready() -> void:
	add_child(_world)
	_world.go("menu", true)
	var saved: Dictionary = Fields.table(Save.data, "story")
	if not saved.is_empty():
		var story: Campaign = Campaign.from_dict(saved)
		_world.bay.set_season(Season.snow(story), Season.ice(story))
		_world.bay.set_gifts(story.goods)
	for row: Array in SHELLS:
		_blooms.append(BloomBuilder.build(_design(row)))
	set_process(false)


## Starts the rehearsal. The first shell is already opening.
func begin() -> void:
	set_process(true)
	_launch(-_blooms[0].burst_at)


func _process(delta: float) -> void:
	_wait -= delta
	if _wait > 0.0:
		return
	_wait = _rng.range_float(PAUSE.x, PAUSE.y)
	_launch(0.0)


func _launch(later: float) -> void:
	_world.launch(_blooms[_next], Bay.mortar(_rng.range_int(0, 2), 3), later)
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
