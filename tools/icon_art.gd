extends Control
## The picture on the app icon: one golden bloom over dark water. tools/build_icon.gd turns
## it into files.

## Few and thick, so that the bloom is still a bloom at sixteen pixels.
const RAYS: int = 12
const BLOOM: Vector2 = Vector2(0.5, 0.405)
const REACH: float = 0.315
const SHORE: float = 0.78

var _inner: Color = Color("ffe7b0")
var _outer: Color = Color("f5a94a")
var _ember: Color = Color("8a4a1c")


func _draw() -> void:
	var side: float = size.x
	_draw_sky(side)
	_draw_bloom(side)
	draw_rect(Rect2(0.0, side * SHORE, side, side * (1.0 - SHORE)), Color("03080d"))
	_draw_reflection(side)


func _draw_sky(side: float) -> void:
	for row: int in 96:
		var share: float = float(row) / 95.0
		var colour: Color = Color("06131c").lerp(Color("1b4a57"), share * share)
		draw_rect(Rect2(0.0, side * SHORE * share, side, side * SHORE / 90.0), colour)
	for ring: int in 24:
		var glow: Color = Color(_outer, 0.012)
		draw_circle(BLOOM * side, side * 0.46 * float(24 - ring) / 24.0, glow)


func _draw_bloom(side: float) -> void:
	var middle: Vector2 = BLOOM * side
	for ray: int in RAYS:
		var way: Vector2 = Vector2.from_angle(TAU * (float(ray) + 0.5) / float(RAYS))
		var end: Vector2 = middle + way * side * REACH
		var across: Vector2 = way.orthogonal() * side
		var start: Vector2 = middle + way * side * REACH * 0.2
		var tail: PackedVector2Array = [
			start - across * 0.006, end - across * 0.02, end + across * 0.02, start + across * 0.006
		]
		draw_polygon(tail, [_ember, _outer, _outer, _ember])
		draw_circle(end, side * 0.036, _inner, true, -1.0, true)


func _draw_reflection(side: float) -> void:
	for row: int in 5:
		var share: float = float(row) / 4.0
		var y: float = side * lerpf(SHORE + 0.035, 0.955, share)
		var wide: float = side * (0.24 - 0.12 * share) * (0.6 + 0.4 * sin(float(row) * 2.4))
		var colour: Color = Color(_outer, 0.75 - 0.5 * share)
		draw_line(
			Vector2(side * 0.5 - wide, y), Vector2(side * 0.5 + wide, y), colour, side * 0.018
		)
