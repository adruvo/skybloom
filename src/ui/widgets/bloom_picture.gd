class_name BloomPicture
extends Control
## A small drawing of a bloom at its best moment, made from the real stars.

const MOST_STARS: int = 260
## Seconds after the break that are tried; the brightest one is drawn, because some families
## glow at once and others only when they fall.
const MOMENTS: PackedFloat32Array = [1.1, 0.5, 0.08, 1.6, 2.2, 3.0]
## So many stars are asked for the brightest moment.
const TRIED_STARS: int = 24

var _bloom: Bloom


func _init(bloom: Bloom, side: float) -> void:
	_bloom = bloom
	custom_minimum_size = Vector2(side, side)
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func show_bloom(bloom: Bloom) -> void:
	_bloom = bloom
	queue_redraw()


func _draw() -> void:
	draw_picture(self, _bloom, Rect2(Vector2.ZERO, size))


## Draws a bloom into any rectangle of a canvas.
static func draw_picture(canvas: CanvasItem, bloom: Bloom, area: Rect2) -> void:
	var half: float = minf(area.size.x, area.size.y) * 0.5
	canvas.draw_circle(area.get_center(), half, Color(Palette.NIGHT_DEEP, 0.92))
	if bloom != null and bloom.size() > 0:
		draw_stars(canvas, bloom, area, _paint)


## Only the stars. paint gives the colour for a colour id.
static func draw_stars(canvas: CanvasItem, bloom: Bloom, area: Rect2, paint: Callable) -> void:
	var middle: Vector2 = area.get_center()
	var half: float = minf(area.size.x, area.size.y) * 0.5
	var time: float = bloom.burst_at + best_moment(bloom)
	var zoom: float = half * 0.84 / maxf(bloom.radius, 1.0)
	var step: int = maxi(ceili(float(bloom.size()) / float(MOST_STARS)), 1)
	for index: int in range(0, bloom.size(), step):
		var bright: float = bloom.brightness(index, time)
		if bright <= 0.03:
			continue
		var place: Vector3 = (bloom.position(index, time) - bloom.burst_point) * zoom
		var spot: Vector2 = Vector2(place.x, -place.y)
		if spot.length() > half * 0.98:
			continue
		var colour: Color = paint.call(bloom.colour(index, time))
		canvas.draw_circle(
			middle + spot, maxf(half * 0.042, 1.8), Color(colour, clampf(bright, 0.6, 1.0))
		)


## Seconds after the break at which a shell looks most like itself.
static func best_moment(bloom: Bloom) -> float:
	var best: float = MOMENTS[0]
	var most: float = 0.0
	var step: int = maxi(ceili(float(bloom.size()) / float(TRIED_STARS)), 1)
	for moment: float in MOMENTS:
		var light: float = 0.0
		for index: int in range(0, bloom.size(), step):
			light += bloom.brightness(index, bloom.burst_at + moment)
		# A later moment has to be clearly better: the shape is cleanest early.
		if light > most * 1.4:
			most = light
			best = moment
	return best


static func _paint(colour: int) -> Color:
	return StarColours.PAINT[colour].lightened(0.25)
