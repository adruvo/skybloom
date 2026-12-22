class_name CorkBoard
extends PanelContainer
## The board on the pier where the programme hangs: cork in an oak frame. Everything on it
## is paper held by pins.

const CORK: Texture2D = preload("res://assets/textures/kraft_colour.jpg")
const WOOD: Texture2D = preload("res://assets/textures/dark_oak_colour.jpg")
const CORK_TINT: Color = Color(0.72, 0.55, 0.38)
const WOOD_TINT: Color = Color(1.25, 1.15, 1.05)
const FRAME: float = 20.0
const CORK_TILE: float = 380.0
const WOOD_TILE: float = 420.0
const CRUMBS: int = 900
const PIN: float = 8.5

var _crumbs: PackedVector2Array = PackedVector2Array()


func _init(content: Control) -> void:
	var room: StyleBoxEmpty = StyleBoxEmpty.new()
	room.set_content_margin_all(FRAME + 16.0)
	add_theme_stylebox_override("panel", room)
	add_child(content)
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	var rng: SimRng = SimRng.new(5)
	for index: int in CRUMBS:
		_crumbs.append(Vector2(rng.range_float(0.0, 1.0), rng.range_float(0.0, 1.0)))


## A sheet of paper with a soft shadow.
static func draw_paper(canvas: CanvasItem, area: Rect2, tint: Color = Palette.PAPER) -> void:
	for layer: int in 4:
		var shadow: Rect2 = area.grow(float(layer) * 1.6)
		shadow.position += Vector2(2.0, 5.0)
		canvas.draw_rect(shadow, Color(0.0, 0.0, 0.0, 0.12))
	canvas.draw_rect(area, tint)
	canvas.draw_rect(area, Color(Palette.PAPER_SHADE, 0.8), false, 1.5)


static func draw_pin(canvas: CanvasItem, at: Vector2, colour: Color) -> void:
	canvas.draw_circle(at + Vector2(3.0, 5.0), PIN * 0.9, Color(0.0, 0.0, 0.0, 0.3), true, -1, true)
	canvas.draw_circle(at, PIN, colour.darkened(0.25), true, -1.0, true)
	canvas.draw_circle(at - Vector2(1.0, 1.5), PIN * 0.72, colour, true, -1.0, true)
	canvas.draw_circle(at - Vector2(2.5, 3.0), PIN * 0.26, colour.lightened(0.6), true, -1.0, true)


## String from pin to pin: a dark edge, the twist, the light on top.
static func draw_string_line(
	canvas: CanvasItem, points: PackedVector2Array, colour: Color, thick: float
) -> void:
	var shadow: PackedVector2Array = PackedVector2Array()
	for point: Vector2 in points:
		shadow.append(point + Vector2(2.0, 4.0))
	canvas.draw_polyline(shadow, Color(0.0, 0.0, 0.0, 0.25), thick, true)
	canvas.draw_polyline(points, colour.darkened(0.3), thick, true)
	canvas.draw_polyline(points, colour, thick * 0.55, true)


func _draw() -> void:
	var area: Rect2 = Rect2(Vector2.ZERO, size)
	draw_texture_rect_region(CORK, area, _tiles(area.size, CORK, CORK_TILE), CORK_TINT)
	for index: int in _crumbs.size():
		var at: Vector2 = _crumbs[index] * size
		var dark: bool = index % 3 != 0
		var tint: Color = Color(0.2, 0.11, 0.05, 0.34) if dark else Color(1.0, 0.86, 0.64, 0.24)
		draw_circle(at, 1.4 + float(index % 5) * 0.55, tint)
	for step: int in 5:
		var inside: Rect2 = area.grow(-FRAME - float(step) * 2.0)
		draw_rect(inside, Color(0.0, 0.0, 0.0, 0.16 - 0.03 * float(step)), false, 2.0)
	_draw_bar(Rect2(0.0, 0.0, size.x, FRAME))
	_draw_bar(Rect2(0.0, size.y - FRAME, size.x, FRAME))
	_draw_bar(Rect2(0.0, FRAME, FRAME, size.y - FRAME * 2.0))
	_draw_bar(Rect2(size.x - FRAME, FRAME, FRAME, size.y - FRAME * 2.0))


func _draw_bar(area: Rect2) -> void:
	draw_texture_rect_region(WOOD, area, _tiles(area.size, WOOD, WOOD_TILE), WOOD_TINT)
	draw_line(area.position, Vector2(area.end.x, area.position.y), Color(1.0, 0.9, 0.7, 0.25), 2.0)
	draw_line(Vector2(area.position.x, area.end.y), area.end, Color(0.0, 0.0, 0.0, 0.4), 2.0)


func _tiles(area: Vector2, texture: Texture2D, tile: float) -> Rect2:
	return Rect2(Vector2.ZERO, area * texture.get_size() / tile)
