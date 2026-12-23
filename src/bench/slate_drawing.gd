class_name SlateDrawing
extends Control
## The chalk drawing on the small slate: what the shell on the bench would become, as large as
## its charge makes it, with the trails its stars would draw. When the hand rests, it opens
## once like the real one.

const MOST_STARS: int = 220
## With marks the picture needs room for each of them.
const MOST_MARKS: int = 90
const OPENING: float = 0.9
## Largest bloom of a casing, compared with a medium charge.
const LARGEST: float = 1.42
const SPREAD: float = 0.84
const TRAIL_STEPS: int = 4
const STRIP_HIGH: float = 0.035
const HANDS: Color = Color("e8e2d0")
const PALM: float = 0.17
const PALM_STEPS: int = 10
const FINGERS: int = 4

var _bloom: Bloom
var _palette: PackedFloat32Array = PackedFloat32Array()
var _reach: float = 1.0
var _best: float = 0.0
var _age: float = 0.0
## Metres from the middle between which somebody holds their hands, zero when nobody does.
var _hands: Vector2 = Vector2.ZERO


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	set_process(false)


## opens: draw how it unfolds instead of only how it ends. to_scale: as large as the charge
## makes it; before there is one, the drawing fills the slate.
func show_design(design: ShellDesign, opens: bool, to_scale: bool) -> void:
	_bloom = null if design.is_empty() else BloomBuilder.build(design)
	_palette = ShellPalette.of(design)
	_hands = Vector2.ZERO
	_reach = Casings.radius(design.casing) * LARGEST
	if _bloom != null:
		if not to_scale:
			_reach = _bloom.radius * SPREAD
		_best = BloomPicture.best_moment(_bloom)
	_age = 0.0 if opens and not Juice.reduced_motion else OPENING
	set_process(_age < OPENING)
	queue_redraw()


## "This big." Two hands beside the drawing, once it is drawn to scale.
func hold_hands(metres: Vector2) -> void:
	_hands = metres
	queue_redraw()


func is_opening() -> bool:
	return _age < OPENING


func _process(delta: float) -> void:
	_age += delta
	queue_redraw()
	if _age >= OPENING:
		set_process(false)


func _draw() -> void:
	if _bloom == null:
		return
	var middle: Vector2 = size * Vector2(0.5, 0.48)
	var zoom: float = size.x * 0.46 / _reach
	var share: float = 1.0 - pow(1.0 - clampf(_age / OPENING, 0.0, 1.0), 3.0)
	var now: float = _bloom.burst_at + maxf(_best * share, 0.02)
	var marks: bool = Settings.data.star_marks
	var most: int = MOST_MARKS if marks else MOST_STARS
	var step: int = maxi(ceili(float(_bloom.packed_count) / float(most)), 1)
	for index: int in range(0, _bloom.packed_count, step):
		if _bloom.brightness(index, now) <= 0.02:
			continue
		var chalk: Color = StarColours.PAINT[_bloom.colour(index, now)].lightened(0.34)
		var trail: float = StarFamilies.number(StarKind.family(_bloom.kinds[index]), "tail")
		var line: PackedVector2Array = PackedVector2Array()
		for turn: int in TRAIL_STEPS + 1:
			var past: float = now - trail * 0.55 * float(turn) / float(TRAIL_STEPS)
			line.append(middle + _flat(index, maxf(past, _bloom.burst_at)) * zoom)
		draw_polyline(line, Color(chalk, 0.42), size.x * 0.005)
		if marks:
			MarkPen.draw(self, StarColours.mark(_bloom.colour(index, now)), line[0], 8.0, chalk)
		else:
			draw_circle(line[0], size.x * 0.0095, chalk)
	_draw_strip()
	if _hands.y > 0.0:
		_draw_hands(middle, zoom)


## A palm on either side, as thick as the wish is wide.
func _draw_hands(middle: Vector2, zoom: float) -> void:
	for side: float in [-1.0, 1.0]:
		var inner: float = middle.x + side * _hands.x * zoom
		var outer: float = middle.x + side * _hands.y * zoom
		var high: float = size.y * PALM
		var palm: PackedVector2Array = PackedVector2Array()
		for step: int in PALM_STEPS + 1:
			var along: float = float(step) / float(PALM_STEPS) * 2.0 - 1.0
			var bend: float = lerpf(outer, inner, along * along)
			palm.append(Vector2(bend, middle.y + along * high))
		draw_polyline(palm, HANDS, size.x * 0.011, true)
		for finger: int in FINGERS:
			var y: float = middle.y + (float(finger) / float(FINGERS - 1) - 0.5) * high * 1.1
			draw_line(Vector2(inner, y), Vector2(outer, y), Color(HANDS, 0.5), size.x * 0.006, true)


func _flat(index: int, time: float) -> Vector2:
	var place: Vector3 = _bloom.position(index, time) - _bloom.burst_point
	return Vector2(place.x, -place.y)


## How the colours share the shell, as a chalk line below the drawing.
func _draw_strip() -> void:
	var wide: float = size.x * 0.8
	var from: float = (size.x - wide) * 0.5
	for colour: int in _palette.size():
		var part: float = _palette[colour] * wide
		if part > 0.0:
			var box: Rect2 = Rect2(from, size.y * 0.945, part, size.y * STRIP_HIGH)
			draw_rect(box, StarColours.PAINT[colour].lightened(0.2))
			from += part
