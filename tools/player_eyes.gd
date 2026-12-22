class_name PlayerEyes
extends RefCounted
## What a bot that plays the game sees: the running game, its parts, and where they are on
## the screen. Also collects what went wrong.

const PATIENCE: float = 40.0

var hands: PlayerHands
var shot: Callable
var tree: SceneTree
var failures: PackedStringArray = PackedStringArray()


func _init(player_hands: PlayerHands, take_shot: Callable) -> void:
	hands = player_hands
	tree = player_hands.get_tree()
	shot = take_shot


func game() -> Game:
	return tree.current_scene as Game


func campaign() -> Campaign:
	return game().campaign


func world() -> World:
	return game().world


func view() -> BenchView:
	var stage: BenchStage = game().stage
	return stage.view


func is_fine() -> bool:
	return failures.is_empty()


func fail(message: String) -> void:
	failures.append(message)
	printerr("WEEK FAIL: ", message)


func window_middle() -> Vector2:
	return Vector2(DisplayServer.window_get_size()) * 0.5


## Window pixel over a place in the open bowl.
func in_bowl(layer: BenchGeometry.Layer, point: Vector2) -> Vector2:
	return on_bench(view().centre() + BenchGeometry.on_layer(layer, point) * view().bowl())


## A place on the bench in window pixels.
func on_bench(place: Vector3) -> Vector2:
	var bench: BenchView = view()
	var camera: Camera3D = bench.get_viewport().get_camera_3d()
	var at: Vector2 = camera.unproject_position(bench.to_global(place))
	return bench.get_viewport().get_screen_transform() * at


## A place on a control in window pixels.
func on_control(control: Control, at: Vector2) -> Vector2:
	var canvas: Transform2D = control.get_viewport().get_screen_transform()
	return canvas * control.get_global_transform_with_canvas() * at


func expect(phase: Campaign.Phase) -> void:
	var there: Callable = func() -> bool:
		return game() != null and campaign().phase == phase and not SceneRouter.is_transitioning
	if not await hands.until(there, PATIENCE):
		fail("never reached %s" % Campaign.Phase.keys()[phase])


## Waits for the burst of the last shell sent up and takes a picture of the bloom.
func flight(label: String) -> void:
	var flights: Array[Flight] = world().bay.sky.flights()
	if flights.is_empty():
		fail("nothing flies in %s" % label)
		return
	var burst: float = flights[-1].launched + flights[-1].bloom.burst_at
	var family: int = StarKind.family(flights[-1].bloom.kinds[0])
	var share: float = 0.32 * StarFamilies.number(family, "burn")
	while world().now() < burst + maxf(share, 0.9):
		await hands.wait(0.03)
	await shot.call(label)
	var stage: BenchStage = game().stage as BenchStage
	while stage != null and stage.is_flying():
		await hands.wait(0.05)
