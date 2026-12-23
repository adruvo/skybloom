class_name BenchShelf
extends Node3D
## What lies on the bench round the bowl: the case of stars on the left, tools, the drawing of
## the layers and the wheel of repeats on the right, the slate that shows the bloom at the
## back. The hand takes things from here with the mouse, the stick or the keys.

const FOLDS: Shader = preload("res://src/bench/shaders/chalk_folds.gdshader")
const GRAIN: Texture2D = preload("res://assets/textures/slate_work_rough.jpg")
const SLIDE: float = 0.3
const AWAY: float = 0.5
const SLATE_WIDE: float = 0.62
const SLATE_TOP: float = 0.0104

var picture: PictureSlate

var _view: BenchView
var _case: StarCase
var _tools: ToolRest
var _things: BenchThings
var _near: ShelfItem
var _is_open: bool = false
var _folds: ShaderMaterial = ShaderMaterial.new()
var _lines: MeshInstance3D = MeshInstance3D.new()


func _init(view: BenchView) -> void:
	_view = view
	_case = StarCase.new(view)
	_tools = ToolRest.new(view)
	_things = BenchThings.new(view)
	picture = PictureSlate.new(view)
	_folds.shader = FOLDS
	_folds.set_shader_parameter(&"grain", GRAIN)


func _ready() -> void:
	for side: Node3D in [_case, _tools, _things, picture]:
		add_child(side)
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = Vector2.ONE * SLATE_WIDE
	_lines.mesh = plane
	_lines.material_override = _folds
	_lines.position.y = SLATE_TOP
	add_child(_lines)
	_case.visible = false
	_tools.visible = false
	_view.hand_changed.connect(refresh)
	refresh()


## Brings the stars and tools in from the sides or clears the bench.
func set_open(open: bool) -> void:
	if open == _is_open:
		return
	_is_open = open
	_case.visible = open
	_tools.visible = open
	_near = null
	if not open or Juice.reduced_motion or not is_inside_tree():
		return
	for pair: Array in [[_case, -AWAY], [_tools, AWAY]]:
		var side: Node3D = pair[0]
		var from: float = pair[1]
		side.position.x = from
		var tween: Tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tween.tween_property(side, "position:x", 0.0, SLIDE)


func refresh() -> void:
	_case.refresh()
	_tools.refresh()
	_things.refresh()
	picture.refresh()
	_lines.visible = _is_open and _view.folds > 1
	_folds.set_shader_parameter(&"folds", float(_view.folds))


## Looks for the thing under the hand. point is on the bench top. A busy hand takes nothing: the
## bowl stands so high that the hand at its rim is over the telephone behind it, too.
func hover(point: Vector3, delta: float, is_busy: bool = false) -> void:
	_near = null
	var nearest: float = INF
	var camera: Camera3D = get_viewport().get_camera_3d()
	for item: ShelfItem in items():
		var off: float = item.distance(point, _view.pointer.position, camera)
		if not is_busy and off < nearest:
			nearest = off
			_near = item
	for item: ShelfItem in items():
		item.follow(item == _near, delta)
	_case.show_near()
	_folds.set_shader_parameter(&"hand", atan2(point.z, point.x))


func ring() -> void:
	_things.ring()


## Stars that were bought a moment ago.
func glint(kinds: Array[int]) -> void:
	_case.glint(kinds)


## True when the hand was over something and took it.
func take() -> bool:
	if _near == null:
		return false
	_near.take.call()
	Audio.play_sfx(&"wood_tap", 0.12)
	return true


## The other button turns some things back.
func take_back() -> bool:
	if _near == null or not _near.back.is_valid():
		return false
	_near.back.call()
	Audio.play_sfx(&"wood_tap", 0.12)
	return true


## Name of the thing under the hand, or nothing.
func title() -> String:
	return str(_near.title.call()) if _near != null else ""


func items() -> Array[ShelfItem]:
	return _case.items + _tools.items + _things.items if _is_open else _things.items


## Height of the screen above the case of stars, or most of the screen while it is put away.
func free_above_case() -> float:
	var tall: float = get_viewport().get_visible_rect().size.y
	if not _is_open:
		return tall * 0.6
	return get_viewport().get_camera_3d().unproject_position(to_global(StarCase.BACK)).y


## Where a star or tool lies, for a hand that knows what it wants.
func place_of_kind(kind: int) -> Vector3:
	return _case.place_of(kind)


func place_of_tool(tool: Catalogue.Tool) -> Vector3:
	return _tools.place_of(tool)


func place_of_layer(layer: BenchGeometry.Layer) -> Vector3:
	return _tools.place_of_layer(layer)
