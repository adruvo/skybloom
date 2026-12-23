class_name FilmPlates
extends RefCounted
## Large pictures of the bay and of single bursts, from which store/make.py builds the capsules.
## A burst is taken alone before black, so that it can be laid over any other picture as light.

const FAR: float = 330.0
## Height of the picture around a burst, in radii of the burst.
const AROUND: float = 2.5
## name: [family, colour, casing, charge, seconds after the break]
const HEART_AFTER: float = 0.85
## Who hangs in the sky of the wide picture: burst, metres to the side.
const TOGETHER: Array[Array] = [["willow", -96.0], ["teal", -26.0], ["gold", 108.0]]
const TOGETHER_AT: float = 12.0
const BURSTS: Dictionary[String, Array] = {
	"gold": [StarFamilies.Id.CHRYSANTHEMUM, StarColours.Id.GOLD, Casings.Id.EIGHT, 0.62, 1.7],
	"willow": [StarFamilies.Id.WILLOW, StarColours.Id.GOLD, Casings.Id.EIGHT, 0.55, 3.1],
	"teal": [StarFamilies.Id.CHRYSANTHEMUM, StarColours.Id.TEAL, Casings.Id.EIGHT, 0.6, 1.5],
	"rose": [StarFamilies.Id.CHRYSANTHEMUM, StarColours.Id.PINK, Casings.Id.EIGHT, 0.6, 1.5],
}
## name: [camera place, looks at, field of view]
const VIEWS: Dictionary[String, Array] = {
	"tip": [Vector3(-1.6, 3.35, -20.6), Vector3(0.0, 27.0, -330.0), 40.0],
	"low": [Vector3(-1.6, 1.6, -24.0), Vector3(0.0, 40.0, -330.0), 34.0],
	"town": [Vector3(-34.0, 9.0, -118.0), Vector3(2.0, 12.0, 0.0), 42.0],
	"wide": [Vector3(9.0, 4.4, 8.0), Vector3(-26.0, 66.0, -330.0), 44.0],
	"pier": [Vector3(9.0, 4.4, 8.0), Vector3(-26.0, 42.0, -330.0), 46.0],
}

var _bay: Bay
var _camera: Camera3D = Camera3D.new()
var _still: Callable
var _tree: SceneTree


func _init(tree: SceneTree, still: Callable) -> void:
	_tree = tree
	_still = still


func take(heart: Bloom) -> void:
	_tree.current_scene.queue_free()
	_bay = Bay.new()
	_tree.root.add_child(_bay)
	_tree.root.add_child(_camera)
	_camera.far = 2500.0
	_camera.near = 0.05
	_camera.make_current()
	_bay.set_quality(FireworkSky.Quality.HIGH)
	for view: String in VIEWS:
		_stand(view)
		await _picture(3.0, "bay_" + view)
	await _over_the_bay(heart)
	await _all_together(heart)
	var feats: FilmFeats = FilmFeats.new(_bay, _camera, _still)
	await feats.over_the_bay()
	for node: Node in _bay.get_children():
		if node is Node3D and node != _bay.sky:
			(node as Node3D).visible = false
	var night: Environment = _environment()
	night.background_mode = Environment.BG_COLOR
	night.background_color = Color.BLACK
	night.fog_enabled = false
	night.volumetric_fog_enabled = false
	_bay.sky.set_part(&"smoke", false)
	await _burst(heart, HEART_AFTER, "heart")
	for burst: String in BURSTS:
		await _burst(_ball(burst), _after(burst), burst)
	await feats.alone()


static func _ball(burst: String) -> Bloom:
	var row: Array = BURSTS[burst]
	var kind: int = StarKind.pack(_whole(row[0]), _whole(row[1]), StarKind.SAME)
	var design: ShellDesign = ShellDesign.ball(_whole(row[2]), kind, 260)
	design.charge = row[3]
	return BloomBuilder.build(design)


static func _after(burst: String) -> float:
	return BURSTS[burst][4]


## The large picture of the library: several shells at their best at the same moment.
func _all_together(heart: Bloom) -> void:
	_stand("wide")
	_bay.sky.clear()
	var from: Vector3 = Bay.mortar(1, 3) + Vector3(38.0, 0.0, 0.0)
	_bay.sky.launch(heart, from, TOGETHER_AT - HEART_AFTER - heart.burst_at)
	for row: Array in TOGETHER:
		var burst: String = row[0]
		var bloom: Bloom = _ball(burst)
		var aside: float = row[1]
		var later: float = TOGETHER_AT - _after(burst) - bloom.burst_at
		_bay.sky.launch(bloom, Bay.mortar(1, 3) + Vector3(aside, 0.0, 0.0), later)
	await _picture(TOGETHER_AT, "together")
	_bay.sky.clear()


func _environment() -> Environment:
	for node: Node in _bay.get_children():
		if node is WorldEnvironment:
			return (node as WorldEnvironment).environment
	return null


## What stands in the capsule behind the hands: the sky that the shell in them will make.
func _over_the_bay(heart: Bloom) -> void:
	for view: String in ["tip", "low"]:
		_stand(view)
		_bay.sky.clear()
		_bay.sky.launch(heart, Bay.mortar(1, 3), 0.0)
		await _picture(heart.burst_at + HEART_AFTER, "heart_" + view)
	_bay.sky.clear()


func _burst(bloom: Bloom, after: float, name: String) -> void:
	var middle: Vector3 = Vector3(0.0, 100.0, -FAR)
	_bay.sky.clear()
	_bay.sky.launch(bloom, middle - bloom.burst_point, 0.0)
	_look(middle + Vector3(0.0, 0.0, FAR), middle, 40.0)
	_camera.fov = rad_to_deg(2.0 * atan(bloom.radius * AROUND * 0.5 / FAR))
	await _picture(bloom.burst_at + after, "burst_" + name)


func _stand(view: String) -> void:
	var from: Vector3 = VIEWS[view][0]
	var at: Vector3 = VIEWS[view][1]
	var wide: float = VIEWS[view][2]
	_look(from, at, wide)


func _look(from: Vector3, at: Vector3, view: float) -> void:
	_camera.position = from
	_camera.look_at(at)
	_camera.fov = view


func _picture(time: float, name: String) -> void:
	_bay.set_time(time)
	for frame: int in 6:
		await RenderingServer.frame_post_draw
	await _still.call(name)


static func _whole(value: Variant) -> int:
	return value
