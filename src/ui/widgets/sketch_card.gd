class_name SketchCard
extends Control
## A figure that somebody drew on squared paper so that you can see what they mean.

const PAPER: Color = Color("e9e0c8")
const SQUARES: Color = Color("9fb7b4", 0.42)
const PENCIL: Color = Color("3b3a40")
const CELLS: int = 12
const FIGURE: float = 0.38
## A pencil goes over a line twice and never hits it quite.
const STROKES: int = 2
const SLIP: float = 0.012
const STEPS: int = 9

var _lines: Array[PackedVector2Array] = []


## is_turned: the way it lies there for the one who sits across from you.
func _init(figure: BloomShape.Id, wide: float, is_turned: bool = false) -> void:
	_lines = Figures.lines_of(figure)
	if is_turned:
		for index: int in _lines.size():
			_lines[index] = Transform2D(PI, Vector2.ZERO) * _lines[index]
	custom_minimum_size = Vector2(wide, wide)
	size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## What somebody laid on the counter with a wish, or null: a photograph or a drawing.
static func of_wish(wish: Wish, wide: float) -> Control:
	if wish.photo != null:
		return PhotoCard.new(wish.photo, wide)
	if wish.drawing != BloomShape.Id.FREE:
		return SketchCard.new(wish.drawing, wide, wish.twist.is_upside_down)
	return null


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), PAPER)
	var cell: float = size.x / float(CELLS)
	for index: int in range(1, CELLS):
		var at: float = float(index) * cell
		draw_line(Vector2(at, 0.0), Vector2(at, size.y), SQUARES, 1.0)
		draw_line(Vector2(0.0, at), Vector2(size.x, at), SQUARES, 1.0)
	for stroke: int in STROKES:
		for line: PackedVector2Array in _lines:
			draw_polyline(_by_hand(line, stroke), Color(PENCIL, 0.72), size.x * 0.013, true)


func _by_hand(line: PackedVector2Array, stroke: int) -> PackedVector2Array:
	var result: PackedVector2Array = PackedVector2Array()
	for index: int in range(1, line.size()):
		for step: int in STEPS:
			var along: float = float(step) / float(STEPS - 1)
			var at: Vector2 = line[index - 1].lerp(line[index], along)
			var phase: float = float(index) * 2.1 + along * 3.0 + float(stroke) * 1.7
			at += Vector2(sin(phase), cos(phase * 1.3)) * SLIP
			result.append(size * 0.5 + at * size.x * FIGURE)
	return result
