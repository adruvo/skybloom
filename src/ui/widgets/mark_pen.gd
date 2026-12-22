class_name MarkPen
extends RefCounted
## Draws the marks of the star colours on a canvas, where the shader of the stars does not
## reach: in the pictures of blooms on the slate, in the notebook and on the board.

const SIDES: int = 14


## size: half the width of the mark.
static func draw(
	canvas: CanvasItem, mark: StarColours.Mark, at: Vector2, size: float, ink: Color
) -> void:
	var thin: float = maxf(size * 0.36, 1.2)
	match mark:
		StarColours.Mark.DOT:
			canvas.draw_circle(at, size * 0.5, ink)
		StarColours.Mark.BAR:
			_line(canvas, at, Vector2(-size, 0.0), Vector2(size, 0.0), ink, thin)
		StarColours.Mark.CROSS:
			_line(canvas, at, Vector2(-size, 0.0), Vector2(size, 0.0), ink, thin)
			_line(canvas, at, Vector2(0.0, -size), Vector2(0.0, size), ink, thin)
		StarColours.Mark.RING:
			canvas.draw_arc(at, size * 0.75, 0.0, TAU, SIDES, ink, thin)
		StarColours.Mark.STAR:
			for arm: int in 5:
				var way: Vector2 = Vector2.UP.rotated(TAU * float(arm) / 5.0) * size
				_line(canvas, at, Vector2.ZERO, way, ink, thin)
		StarColours.Mark.TRIANGLE:
			_shape(
				canvas, at, [Vector2(0.0, -1.0), Vector2(0.95, 0.8), Vector2(-0.95, 0.8)], size, ink
			)
		StarColours.Mark.WAVE:
			_line(
				canvas, at, Vector2(-size, size * 0.3), Vector2(-size * 0.3, -size * 0.4), ink, thin
			)
			_line(
				canvas,
				at,
				Vector2(-size * 0.3, -size * 0.4),
				Vector2(size * 0.3, size * 0.4),
				ink,
				thin
			)
			_line(
				canvas, at, Vector2(size * 0.3, size * 0.4), Vector2(size, -size * 0.3), ink, thin
			)
		StarColours.Mark.SQUARE:
			var box: Rect2 = Rect2(at - Vector2.ONE * size * 0.7, Vector2.ONE * size * 1.4)
			canvas.draw_rect(box, ink, false, thin)
		StarColours.Mark.DIAMOND:
			_shape(canvas, at, [Vector2.UP, Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT], size, ink)
		StarColours.Mark.HEART:
			var lobe: Vector2 = Vector2(size * 0.42, -size * 0.3)
			canvas.draw_circle(at + lobe, size * 0.5, ink)
			canvas.draw_circle(at + Vector2(-lobe.x, lobe.y), size * 0.5, ink)
			_shape(
				canvas, at, [Vector2(-0.85, 0.0), Vector2(0.85, 0.0), Vector2(0.0, 1.0)], size, ink
			)
		StarColours.Mark.HALF:
			var half: Array[Vector2] = []
			for step: int in SIDES + 1:
				half.append(Vector2.DOWN.rotated(PI * float(step) / float(SIDES)))
			_shape(canvas, at, half, size, ink)
		StarColours.Mark.PLAIN:
			canvas.draw_circle(at, size * 0.28, ink)
		StarColours.Mark.TWO_DOTS:
			for side: float in [-0.6, 0.6]:
				canvas.draw_circle(at + Vector2(side * size, 0.0), size * 0.38, ink)
		StarColours.Mark.TWO_BARS:
			for side: float in [-0.45, 0.45]:
				var from: Vector2 = Vector2(-size, side * size)
				_line(canvas, at, from, Vector2(size, side * size), ink, thin)
		StarColours.Mark.SLANTED_CROSS:
			_line(canvas, at, Vector2(-size, -size) * 0.75, Vector2(size, size) * 0.75, ink, thin)
			_line(canvas, at, Vector2(-size, size) * 0.75, Vector2(size, -size) * 0.75, ink, thin)
		StarColours.Mark.THREE_DOTS:
			for dot: int in 3:
				var off: Vector2 = Vector2.UP.rotated(TAU * float(dot) / 3.0) * size * 0.65
				canvas.draw_circle(at + off, size * 0.34, ink)
		StarColours.Mark.MOON:
			canvas.draw_arc(at, size * 0.7, PI * 0.35, PI * 1.65, SIDES, ink, thin * 1.4)
		StarColours.Mark.FULL_SQUARE:
			canvas.draw_rect(Rect2(at - Vector2.ONE * size * 0.7, Vector2.ONE * size * 1.4), ink)
		StarColours.Mark.FULL_DOT:
			canvas.draw_circle(at, size * 0.9, ink)


static func _line(
	canvas: CanvasItem, at: Vector2, from: Vector2, to: Vector2, ink: Color, wide: float
) -> void:
	canvas.draw_line(at + from, at + to, ink, wide)


static func _shape(
	canvas: CanvasItem, at: Vector2, corners: Array[Vector2], size: float, ink: Color
) -> void:
	var points: PackedVector2Array = PackedVector2Array()
	for corner: Vector2 in corners:
		points.append(at + corner * size)
	canvas.draw_colored_polygon(points, ink)
