class_name StarsStep
extends BenchStep
## Lay the stars. Ghosts show where the next ones will lie, for every fold of the symmetry.

const STRIDE: float = 0.06
const MOST_STEPS: int = 24
## What the hand carries for each tool; moulds are filled with the tweezers.
const HANDS: Dictionary[int, String] = {
	Catalogue.Tool.RING: "Template",
	Catalogue.Tool.POUR: "Scoop",
	Catalogue.Tool.PAIR: "Scoop",
}
const CUPS: Array[int] = [Catalogue.Tool.POUR, Catalogue.Tool.PAIR]
## How fast the bowl comes round under a hand that keeps still, with a motor below it.
const COMES_ROUND: float = 2.6
## The size a ghost has when the hand is not over its place.
const FAINT: float = 0.45
const FRONT: Shader = preload("res://src/bench/shaders/bowl_front.gdshader")
const TWEEZERS: String = "Tweezers"
const MOULDS: Dictionary[int, String] = {
	Catalogue.Tool.HEART: "MouldHeart",
	Catalogue.Tool.STAR: "MouldStar",
	Catalogue.Tool.SPIRAL: "MouldSpiral",
	Catalogue.Tool.LETTER_G: "MouldLetterG",
	Catalogue.Tool.LETTER_R: "MouldLetterR",
	Catalogue.Tool.FISH: "MouldFish",
	Catalogue.Tool.CROWN: "MouldCrown",
}

## Seconds for which the count or the reason stays readable after a stroke.
const TOLD: float = 1.5
const REFUSALS: Dictionary[int, String] = {
	BenchState.Refusal.FULL: "REFUSED_FULL",
	BenchState.Refusal.NO_STOCK: "REFUSED_NO_STOCK",
	BenchState.Refusal.TOO_CLOSE: "REFUSED_TOO_CLOSE",
	BenchState.Refusal.NO_ROOM_FOR_SHELL: "REFUSED_NO_ROOM",
	BenchState.Refusal.NO_CASING: "REFUSED_NO_CASING",
	BenchState.Refusal.BESIDE: "REFUSED_BESIDE",
}

var _front: ShaderMaterial = _make_front()
var _tells: float = 0.0
var _said: String = ""
var _ring: float = 0.8
var _erasing: bool = false
var _last: Vector2 = Vector2.ZERO
var _hand: MeshInstance3D
var _laid: int = 0
var _has_rung: bool = false
## How far the motor has brought the bowl round in this stroke.
var _turned: float = 0.0
## The wheel of the mouse changes the layer, too. Nobody should find that out from the stars.
var _told_layer: BenchGeometry.Layer = BenchGeometry.Layer.OUTER


func help_key() -> String:
	return "HELP_STARS_%s" % Catalogue.TOOL_KEYS[view.tool].trim_prefix("TOOL_").get_slice("_", 0)


func is_held() -> bool:
	return true


func enter() -> void:
	_told_layer = _layer()
	view.put("BowlLower", view.centre(), view.bowl())
	_take_tool()
	view.ghosts.visible = true
	_dress_front(_front)


func leave() -> void:
	_dress_front(null)
	view.ghosts.visible = false
	view.shells.clear_ghosts()
	for part: String in [TWEEZERS, "Plate"] + HANDS.values() + MOULDS.values():
		view.hide_part(part)


func refresh() -> void:
	view.put("BowlLower", view.centre(), view.bowl())
	view.draw_stars()
	_take_tool()
	_show_plate()


func reads() -> String:
	return _said if _tells > 0.0 else ""


func hover(delta: float) -> void:
	_tells -= delta
	var screen: Vector2 = view.get_viewport().get_visible_rect().size
	_front.set_shader_parameter(&"hand", view.pointer.position / screen)
	var layer: BenchGeometry.Layer = _layer()
	if layer != _told_layer:
		_told_layer = layer
		_tell(view.tr("BENCH_IN_LAYER") % _layer_name())
	var point: Vector2 = view.on_layer(layer)
	view.shells.clear_ghosts()
	if not _in_reach(point):
		view.ghosts.clear()
	elif view.holds_shells():
		view.ghosts.clear()
		view.shells.show_ghosts(point)
	else:
		_show_ghosts(layer, point)
	_show_plate()
	_move_hand(layer, point, delta)
	if Input.is_action_pressed(&"erase") and _erasing:
		if view.state.pick_up(layer, point, view.folds) > 0:
			Audio.play_sfx(&"star_pick", 0.12)
			_count()
			view.coach.did(BenchCoach.Lesson.ERASE)


func is_over_work() -> bool:
	return view.on_layer(_layer()).length() < 1.0


func press() -> void:
	_ring = clampf(view.on_layer(_layer()).length(), 0.12, BenchGeometry.RADIUS[_layer()])
	_last = view.on_layer(_layer())
	view.state.begin_stroke()
	_laid = 0
	_turned = 0.0
	_has_rung = false
	_lay_at(_last)


## A quick hand leaves no gaps: the way since the last frame is walked in small steps.
func hold(delta: float) -> void:
	var point: Vector2 = view.on_layer(_layer())
	if view.has(Goods.Id.TURNTABLE) and view.tool != Catalogue.Tool.HAND:
		_turned += COMES_ROUND * delta
		point = point.rotated(_turned)
	var steps: int = clampi(ceili(_last.distance_to(point) / STRIDE), 1, MOST_STEPS)
	var from: Vector2 = _last
	for step: int in steps:
		_lay_at(from.lerp(point, float(step + 1) / float(steps)))
	_last = point


func release() -> void:
	view.state.end_stroke()
	if _laid == 0 and _in_reach(_last) and view.state.refused != BenchState.Refusal.NONE:
		var why: String = view.tr(REFUSALS[view.state.refused])
		if view.state.refused == BenchState.Refusal.BESIDE:
			why = why % _layer_name()
		_tell(why)
		Audio.play_sfx(&"wood_tap", 0.2)
	if _laid > 0:
		view.coach.used_tool(view.tool)
		view.hand_changed.emit()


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
		Audio.play_lay(_laid)
		_laid += 1
		_count()
		if not _has_rung and _is_complete():
			_has_rung = true
			Audio.play_sfx(&"ring_done")


## Only the outside of the bowl; the rim and the lining stay solid.
func _dress_front(material: Material) -> void:
	var bowl: MeshInstance3D = view.workshop.part("BowlLower")
	for surface: int in bowl.mesh.get_surface_count():
		if bowl.mesh.surface_get_material(surface).resource_name == "kraft":
			bowl.set_surface_override_material(surface, material)


static func _make_front() -> ShaderMaterial:
	var paper: StandardMaterial3D = Materials.named("kraft")
	var result: ShaderMaterial = ShaderMaterial.new()
	result.shader = FRONT
	result.set_shader_parameter(&"colour", paper.albedo_texture)
	result.set_shader_parameter(&"bumps", paper.normal_texture)
	result.set_shader_parameter(&"rough", paper.roughness_texture)
	result.set_shader_parameter(&"tint", paper.albedo_color)
	result.set_shader_parameter(&"tiles", paper.uv1_scale.x)
	return result


## Stars of the whole shell, as the store counts them and the sky shows them.
func _count() -> void:
	var stars: int = view.state.design.star_count()
	_tell(view.tr("BENCH_COUNT") % [stars, Casings.capacity(view.state.design.casing)])


func _tell(text: String) -> void:
	_said = text
	_tells = TOLD


## The ring or mould has a star in every place, or nothing more goes in.
func _is_complete() -> bool:
	if view.state.room_left() < 1:
		return true
	if view.tool in CUPS or view.tool in [Catalogue.Tool.HAND, Catalogue.Tool.SHELL]:
		return false
	var casing: int = view.state.design.casing
	var gap: float = BenchGeometry.spacing(casing, _layer()) * 0.5
	for slot: Vector3 in Laying.slots(view.state, view.tool, _layer(), _ring):
		if _is_free(slot, gap):
			return false
	return true


func _layer() -> BenchGeometry.Layer:
	return BenchGeometry.layer_for(view.tool, view.layer)


func _layer_name() -> String:
	return view.tr(BenchGeometry.LAYER_KEYS[_layer()])


func _in_reach(point: Vector2) -> bool:
	return point.length() < 1.12


func _show_ghosts(layer: BenchGeometry.Layer, point: Vector2) -> void:
	var places: PackedVector3Array = PackedVector3Array()
	if view.tool == Catalogue.Tool.HAND:
		places.append(BenchGeometry.on_layer(layer, point))
	else:
		var held: bool = Input.is_action_pressed(&"use")
		var ring: float = _ring if held else point.length()
		places = Laying.slots(view.state, view.tool, layer, ring)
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
	if view.tool == Catalogue.Tool.PAIR and view.state.other_kind >= 0:
		for index: int in range(1, kinds.size(), 2):
			kinds[index] = view.state.other_kind
	var sizes: PackedFloat32Array = view.sizes_of(all)
	for index: int in sizes.size():
		var near: bool = view.tool == Catalogue.Tool.HAND
		if not near:
			var off: float = Vector2(all[index].x, all[index].z).distance_to(point)
			var cup: float = BenchState.POUR_WIDTH * view.state.twist.cup
			near = off < (cup if view.tool in CUPS else BenchState.SNAP)
		sizes[index] *= 1.0 if near else FAINT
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
