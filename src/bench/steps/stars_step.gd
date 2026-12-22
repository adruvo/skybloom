class_name StarsStep
extends BenchStep
## Lay the stars. Ghosts show where the next ones will lie, for every fold of the symmetry.

const STRIDE: float = 0.06
const MOST_STEPS: int = 24
## What the hand carries for each tool; moulds are filled with the tweezers.
const HANDS: Dictionary[int, String] = {
	Catalogue.Tool.RING: "Template",
	Catalogue.Tool.POUR: "Scoop",
}
const TWEEZERS: String = "Tweezers"
const MOULDS: Dictionary[int, String] = {
	Catalogue.Tool.HEART: "MouldHeart",
	Catalogue.Tool.STAR: "MouldStar",
	Catalogue.Tool.SPIRAL: "MouldSpiral",
	Catalogue.Tool.LETTER_G: "MouldLetterG",
	Catalogue.Tool.LETTER_R: "MouldLetterR",
}

var _ring: float = 0.8
var _erasing: bool = false
var _last: Vector2 = Vector2.ZERO
var _hand: MeshInstance3D


func help_key() -> String:
	return "HELP_STARS_%s" % Catalogue.TOOL_KEYS[view.tool].trim_prefix("TOOL_").get_slice("_", 0)


func is_held() -> bool:
	return true


func enter() -> void:
	view.put("BowlLower", view.centre(), view.bowl())
	_take_tool()
	view.ghosts.visible = true


func leave() -> void:
	view.ghosts.visible = false
	for part: String in [TWEEZERS, "Plate"] + HANDS.values() + MOULDS.values():
		view.hide_part(part)


func refresh() -> void:
	view.put("BowlLower", view.centre(), view.bowl())
	view.draw_stars()
	_take_tool()
	_show_plate()


func hover(delta: float) -> void:
	var layer: BenchGeometry.Layer = _layer()
	var point: Vector2 = view.on_layer(layer)
	if not _in_reach(point):
		view.ghosts.multimesh.visible_instance_count = 0
	else:
		_show_ghosts(layer, point)
	_show_plate()
	_move_hand(layer, point, delta)
	if Input.is_action_pressed(&"erase") and _erasing:
		if view.state.pick_up(layer, point, view.folds) > 0:
			Audio.play_sfx(&"star_pick", 0.12)


func press() -> void:
	_ring = clampf(view.on_layer(_layer()).length(), 0.12, BenchGeometry.RADIUS[_layer()])
	_last = view.on_layer(_layer())
	view.state.begin_stroke()
	_lay_at(_last)


## A quick hand leaves no gaps: the way since the last frame is walked in small steps.
func hold(_delta: float) -> void:
	var point: Vector2 = view.on_layer(_layer())
	var steps: int = clampi(ceili(_last.distance_to(point) / STRIDE), 1, MOST_STEPS)
	var from: Vector2 = _last
	for step: int in steps:
		_lay_at(from.lerp(point, float(step + 1) / float(steps)))
	_last = point


func release() -> void:
	view.state.end_stroke()


func handle(event: InputEvent) -> bool:
	if event.is_action_pressed(&"erase"):
		_erasing = true
		view.state.begin_stroke()
		return true
	if event.is_action_released(&"erase") and _erasing:
		_erasing = false
		view.state.end_stroke()
		return true
	return false


func _lay_at(point: Vector2) -> void:
	if not _in_reach(point):
		return
	if view.state.lay(view.tool, view.layer, point, view.kind, view.folds, _ring) > 0:
		Audio.play_sfx(&"star_lay", 0.14)


func _layer() -> BenchGeometry.Layer:
	return BenchState.tool_layer(view.tool, view.layer)


func _in_reach(point: Vector2) -> bool:
	return point.length() < 1.12


func _show_ghosts(layer: BenchGeometry.Layer, point: Vector2) -> void:
	var places: PackedVector3Array = PackedVector3Array()
	if view.tool == Catalogue.Tool.HAND:
		places.append(BenchGeometry.on_layer(layer, point))
	else:
		var held: bool = Input.is_action_pressed(&"use")
		var ring: float = _ring if held else point.length()
		places = BenchGeometry.slots(view.tool, view.state.design.casing, layer, ring)
	var all: PackedVector3Array = PackedVector3Array()
	var gap: float = BenchGeometry.spacing(view.state.design.casing, layer) * 0.9
	for place: Vector3 in places:
		for fold: int in view.folds:
			var turned: Vector3 = BenchGeometry.turned(place, fold, view.folds)
			if _is_free(turned, gap):
				all.append(turned)
	var kinds: PackedInt32Array = PackedInt32Array()
	kinds.resize(all.size())
	kinds.fill(view.kind)
	var sizes: PackedFloat32Array = view.sizes_of(all)
	for index: int in sizes.size():
		var near: bool = view.tool == Catalogue.Tool.HAND
		if not near:
			var off: float = Vector2(all[index].x, all[index].z).distance_to(point)
			near = (
				off
				< (BenchState.POUR_WIDTH if view.tool == Catalogue.Tool.POUR else BenchState.SNAP)
			)
		sizes[index] *= 1.0 if near else 0.5
	view.ghosts.show_stars(all, kinds, sizes, view.bowl())


func _is_free(place: Vector3, gap: float) -> bool:
	for other: Vector3 in view.state.points():
		if other.distance_squared_to(place) < gap * gap:
			return false
	return true


## The paper plate lies on the rim while it is worked on or has stars on it.
func _show_plate() -> void:
	var needed: bool = _layer() == BenchGeometry.Layer.PLATE
	for point: Vector3 in view.state.points():
		needed = needed or absf(point.y) < 0.001
	if needed:
		view.put("Plate", view.centre() - Vector3(0.0, 0.004, 0.0), view.bowl())
	else:
		view.hide_part("Plate")
	for tool: int in MOULDS:
		if view.tool == tool:
			var scale: float = view.bowl() * BenchGeometry.RADIUS[BenchGeometry.Layer.PLATE]
			var mould: MeshInstance3D = view.put(MOULDS[tool], view.centre(), scale)
			mould.scale.y = scale * 0.5
		else:
			view.hide_part(MOULDS[tool])


func _take_tool() -> void:
	var from: Vector3 = _hand.position if _hand != null else Workshop.BENCH_TOP
	for part: String in [TWEEZERS] + HANDS.values():
		view.hide_part(part)
	var held: String = HANDS.get(view.tool, TWEEZERS)
	_hand = view.put(held, Vector3.ZERO)
	_hand.position = from


func _move_hand(layer: BenchGeometry.Layer, point: Vector2, delta: float) -> void:
	var tip: Vector3 = view.on_plane(view.centre().y + 0.02)
	if _in_reach(point):
		tip = view.centre() + BenchGeometry.on_layer(layer, point) * view.bowl()
	var goal: Vector3 = Workshop.BENCH_TOP + tip + Vector3(0.0, 0.012, 0.0)
	_hand.position = _hand.position.lerp(goal, 1.0 - exp(-delta * 26.0))
	_hand.rotation = Vector3(0.42, 0.35, -0.42)
