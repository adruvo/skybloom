class_name GradeMark
extends Control
## How well one part of a wish came out, told by form and colour: a full burst, or an arrow
## that says which way to go.

var _grade: WishTrait.Grade


func _init(grade: WishTrait.Grade, side: float = 38.0) -> void:
	_grade = grade
	custom_minimum_size = Vector2(side, side)
	size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var middle: Vector2 = size * 0.5
	var half: float = minf(size.x, size.y) * 0.5
	if _grade == WishTrait.Grade.HIT:
		for ray: int in 8:
			var way: Vector2 = Vector2.from_angle(TAU * float(ray) / 8.0)
			draw_line(
				middle + way * half * 0.3, middle + way * half * 0.85, Palette.TEAL_INK, 4.0, true
			)
		draw_circle(middle, half * 0.2, Palette.TEAL_INK)
		return
	var up: float = -1.0 if _grade == WishTrait.Grade.TOO_LITTLE else 1.0
	var tip: Vector2 = middle + Vector2(0.0, up * half * 0.62)
	draw_line(middle - Vector2(0.0, up * half * 0.62), tip, Palette.INK_RED, 4.0, true)
	for side: float in [-1.0, 1.0]:
		draw_line(
			tip, tip + Vector2(side * half * 0.45, -up * half * 0.45), Palette.INK_RED, 4.0, true
		)
