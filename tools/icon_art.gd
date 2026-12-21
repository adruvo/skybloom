extends Control
## The picture on the app icon: one golden bloom over dark water. tools/build_icon.gd turns
## it into files.

const RAYS: int = 28
const BLOOM: Vector2 = Vector2(0.5, 0.42)
const REACH: float = 0.33
const SHORE: float = 0.78

var _inner: Color = Color("ffe7b0")
var _outer: Color = Color("f5a94a")


func _draw() -> void:
	var side: float = size.x
	_draw_sky(side)
	_draw_bloom(side, 1.0)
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


func _draw_bloom(side: float, strength: float) -> void:
	var middle: Vector2 = BLOOM * side
	for layer: int in 2:
		var reach: float = side * REACH * (1.0 if layer == 0 else 0.56)
		var turn: float = 0.0 if layer == 0 else PI / float(RAYS)
		for ray: int in RAYS:
			var way: Vector2 = Vector2.from_angle(TAU * float(ray) / float(RAYS) + turn)
			var last: Vector2 = middle + way * reach * 0.16
			for step: int in 14:
				var share: float = float(step + 1) / 14.0
				var drop: Vector2 = Vector2(0.0, side * 0.035 * share * share)
				var next: Vector2 = middle + way * reach * lerpf(0.16, 1.0, share) + drop
				var colour: Color = Color(_outer.lerp(_inner, share), share * strength)
				draw_line(last, next, colour, side * lerpf(0.002, 0.0085, share), true)
				last = next
			draw_circle(last, side * 0.0125, _inner)


func _draw_reflection(side: float) -> void:
	for row: int in 13:
		var share: float = float(row) / 12.0
		var y: float = side * lerpf(SHORE + 0.02, 0.985, share)
		var wide: float = side * (0.24 - 0.12 * share) * (0.6 + 0.4 * sin(float(row) * 2.4))
		var colour: Color = Color(_outer, 0.75 - 0.5 * share)
		draw_line(
			Vector2(side * 0.5 - wide, y), Vector2(side * 0.5 + wide, y), colour, side * 0.007
		)
