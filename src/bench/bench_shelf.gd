class_name BenchShelf
extends Node3D
## What lies on the bench round the bowl: trays of stars on the left, tools, the layer gauge
## and the wheel of repeats on the right. The hand takes things from here with the mouse,
## the stick or the keys; BenchPanel is the short way for those who want none of it.

const SLIDE: float = 0.3
const AWAY: float = 0.5

var _view: BenchView
var _trays: StarTrays
var _tools: ToolRest
var _near: ShelfItem


func _init(view: BenchView) -> void:
	_view = view
	_trays = StarTrays.new(view)
	_tools = ToolRest.new(view)


func _ready() -> void:
	add_child(_trays)
	add_child(_tools)
	_view.hand_changed.connect(refresh)
	refresh()


## Brings everything in from the sides or clears the bench.
func set_open(open: bool) -> void:
	if open == visible and is_inside_tree():
		return
	visible = open
	_near = null
	if not open or Juice.reduced_motion or not is_inside_tree():
		return
	for pair: Array in [[_trays, -AWAY], [_tools, AWAY]]:
		var side: Node3D = pair[0]
		var from: float = pair[1]
		side.position.x = from
		var tween: Tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tween.tween_property(side, "position:x", 0.0, SLIDE)


func refresh() -> void:
	_trays.refresh()
	_tools.refresh()


## Looks for the thing under the hand. point is on the bench top.
func hover(point: Vector3, delta: float) -> void:
	_near = null
	var nearest: float = INF
	for item: ShelfItem in items():
		var off: float = Vector2(point.x - item.at.x, point.z - item.at.z).length()
		if off < item.reach and off < nearest:
			nearest = off
			_near = item
	for item: ShelfItem in items():
		item.follow(item == _near, delta)


## True when the hand was over something and took it.
func take() -> bool:
	if not visible or _near == null:
		return false
	_near.take.call()
	Audio.play_sfx(&"wood_tap", 0.12)
	return true


## Name of the thing under the hand, or nothing.
func title() -> String:
	return str(_near.title.call()) if visible and _near != null else ""


func items() -> Array[ShelfItem]:
	return _trays.items + _tools.items


## Where a star or tool lies, for a hand that knows what it wants.
func place_of_kind(kind: int) -> Vector3:
	return _trays.place_of(kind)


func place_of_tool(tool: Catalogue.Tool) -> Vector3:
	return _tools.place_of(tool)
