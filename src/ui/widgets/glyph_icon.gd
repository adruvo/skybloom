class_name GlyphIcon
extends Control
## A picture of one key, mouse button or pad button, drawn in the colours of the game. Pads show
## the signs that are printed on them; a pad nobody knows shows where the button sits.

const TALL: float = 34.0
const LETTER: int = 20
const SMALL: int = 15
const EDGE: Color = Palette.OUTLINE_BRIGHT
const BODY: Color = Palette.SURFACE_RAISED
const DARK: Color = Color("1b1f24")
const XBOX_COLOURS: Dictionary[int, Color] = {
	JOY_BUTTON_A: Color("7ac74f"),
	JOY_BUTTON_B: Color("e8604c"),
	JOY_BUTTON_X: Color("5aa9f0"),
	JOY_BUTTON_Y: Color("f2c53d"),
}
const PLAYSTATION_COLOURS: Dictionary[int, Color] = {
	JOY_BUTTON_A: Color("9db9f2"),
	JOY_BUTTON_B: Color("f28b8b"),
	JOY_BUTTON_X: Color("e7a2d6"),
	JOY_BUTTON_Y: Color("7fd9b4"),
}
## Where the four face buttons sit.
const FACE: Dictionary[int, Vector2] = {
	JOY_BUTTON_A: Vector2.DOWN,
	JOY_BUTTON_B: Vector2.RIGHT,
	JOY_BUTTON_X: Vector2.LEFT,
	JOY_BUTTON_Y: Vector2.UP,
}
const CROSS: Dictionary[int, Vector2] = {
	JOY_BUTTON_DPAD_UP: Vector2.UP,
	JOY_BUTTON_DPAD_DOWN: Vector2.DOWN,
	JOY_BUTTON_DPAD_LEFT: Vector2.LEFT,
	JOY_BUTTON_DPAD_RIGHT: Vector2.RIGHT,
}
const SHOULDERS: Array[int] = [JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER]

var _event: InputEvent
var _pad: InputGlyphs.Pad
var _text: String


func _init(event: InputEvent, pad: InputGlyphs.Pad) -> void:
	_event = event
	_pad = pad
	_text = InputGlyphs.event_text(event, pad)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	custom_minimum_size = Vector2(TALL, TALL)


func _ready() -> void:
	if _event is InputEventKey:
		var wide: float = _wide(_text, LETTER if _text.length() == 1 else SMALL)
		custom_minimum_size.x = maxf(TALL, wide + 20.0)
	elif _is_shoulder():
		custom_minimum_size.x = TALL * 1.35


func _draw() -> void:
	var middle: Vector2 = size * 0.5
	if _event is InputEventKey:
		_draw_key()
	elif _event is InputEventMouseButton:
		_draw_mouse(middle)
	elif _is_shoulder():
		_draw_shoulder()
	elif _event is InputEventJoypadButton:
		var button: InputEventJoypadButton = _event
		_draw_button(button.button_index, middle)
	elif _event is InputEventJoypadMotion:
		var motion: InputEventJoypadMotion = _event
		var is_flat: bool = motion.axis in [JOY_AXIS_LEFT_X, JOY_AXIS_RIGHT_X]
		var way: Vector2 = Vector2.RIGHT if is_flat else Vector2.DOWN
		_draw_stick(middle, _text.left(1), way * signf(motion.axis_value))


func _is_shoulder() -> bool:
	if _event is InputEventJoypadButton:
		var button: InputEventJoypadButton = _event
		return SHOULDERS.has(button.button_index)
	if _event is InputEventJoypadMotion:
		var motion: InputEventJoypadMotion = _event
		return motion.axis in [JOY_AXIS_TRIGGER_LEFT, JOY_AXIS_TRIGGER_RIGHT]
	return false


func _draw_key() -> void:
	var cap: Rect2 = Rect2(Vector2(1.0, 1.0), size - Vector2(2.0, 5.0))
	_box(Rect2(cap.position + Vector2(0.0, 4.0), cap.size), Palette.NIGHT_DEEP, EDGE, 7)
	_box(cap, BODY, EDGE, 7)
	_write(_text, cap.get_center(), LETTER if _text.length() == 1 else SMALL, Palette.TEXT)


## The body of a mouse with the button that is meant lit up.
func _draw_mouse(middle: Vector2) -> void:
	var mouse: InputEventMouseButton = _event
	var body: Rect2 = Rect2(middle - Vector2(11.0, 16.0), Vector2(22.0, 32.0))
	_box(body, BODY, EDGE, 11)
	var half: Vector2 = Vector2(9.0, 12.0)
	var top: Vector2 = body.position + Vector2(2.0, 2.0)
	if mouse.button_index == MOUSE_BUTTON_LEFT:
		_box(Rect2(top, half), Palette.ACCENT, Palette.ACCENT, 7, [7, 0, 0, 0])
	elif mouse.button_index == MOUSE_BUTTON_RIGHT:
		_box(Rect2(top + Vector2(9.0, 0.0), half), Palette.ACCENT, Palette.ACCENT, 7, [0, 7, 0, 0])
	draw_line(top + Vector2(9.0, 0.0), top + Vector2(9.0, 12.0), EDGE, 1.5)
	draw_line(top + Vector2(0.0, 12.0), top + Vector2(18.0, 12.0), EDGE, 1.5)
	var turns: int = 0
	if mouse.button_index == MOUSE_BUTTON_WHEEL_UP:
		turns = -1
	elif mouse.button_index == MOUSE_BUTTON_WHEEL_DOWN:
		turns = 1
	var wheel: Color = Palette.ACCENT if turns != 0 or mouse.button_index == 3 else EDGE
	_box(Rect2(middle - Vector2(3.0, 12.0), Vector2(6.0, 10.0)), wheel, Palette.NIGHT_DEEP, 3)
	if turns != 0:
		_arrow(middle + Vector2(0.0, 8.0), Vector2(0.0, float(turns)), 5.0, Palette.ACCENT)


func _draw_button(index: int, middle: Vector2) -> void:
	if CROSS.has(index):
		_draw_cross(middle, CROSS[index])
	elif index in [JOY_BUTTON_LEFT_STICK, JOY_BUTTON_RIGHT_STICK]:
		_draw_stick(middle, "L" if index == JOY_BUTTON_LEFT_STICK else "R", Vector2.ZERO)
	elif index in [JOY_BUTTON_START, JOY_BUTTON_BACK]:
		_draw_small(index == JOY_BUTTON_START, middle)
	elif not FACE.has(index):
		_box(Rect2(Vector2.ONE, size - Vector2(2.0, 2.0)), DARK, EDGE, 8)
		_write(_text.get_slice(" ", 1), middle, SMALL, Palette.TEXT)
	elif _pad == InputGlyphs.Pad.GENERIC:
		for other: int in FACE:
			var at: Vector2 = middle + FACE[other] * 10.0
			draw_circle(at, 6.0, Palette.ACCENT if other == index else DARK, true, -1.0, true)
			draw_arc(at, 6.0, 0.0, TAU, 24, EDGE, 1.3, true)
	else:
		draw_circle(middle, 15.5, DARK, true, -1.0, true)
		draw_arc(middle, 15.5, 0.0, TAU, 40, EDGE, 1.5, true)
		if _pad == InputGlyphs.Pad.PLAYSTATION:
			_draw_sign(index, middle, PLAYSTATION_COLOURS[index])
		else:
			var colour: Color = Palette.TEXT
			if _pad == InputGlyphs.Pad.XBOX:
				colour = XBOX_COLOURS[index]
			_write(_text, middle, LETTER, colour)


## The four signs of a PlayStation pad.
func _draw_sign(index: int, middle: Vector2, colour: Color) -> void:
	match index:
		JOY_BUTTON_A:
			for way: Vector2 in [Vector2(1.0, 1.0), Vector2(1.0, -1.0)]:
				draw_line(middle - way * 6.0, middle + way * 6.0, colour, 2.6, true)
		JOY_BUTTON_B:
			draw_arc(middle, 7.2, 0.0, TAU, 32, colour, 2.6, true)
		JOY_BUTTON_X:
			draw_rect(Rect2(middle - Vector2(6.2, 6.2), Vector2(12.4, 12.4)), colour, false, 2.6)
		_:
			var corners: PackedVector2Array = [
				middle + Vector2(0.0, -8.0),
				middle + Vector2(7.6, 5.4),
				middle + Vector2(-7.6, 5.4),
				middle + Vector2(0.0, -8.0),
			]
			draw_polyline(corners, colour, 2.6, true)


func _draw_cross(middle: Vector2, way: Vector2) -> void:
	for arm: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
		var colour: Color = Palette.ACCENT if arm == way else DARK
		var from: Vector2 = middle + arm * 9.5
		var box: Rect2 = Rect2(from - Vector2(5.0, 5.0), Vector2(10.0, 10.0))
		_box(
			box.grow_individual(absf(arm.x), absf(arm.y), absf(arm.x), absf(arm.y)), colour, EDGE, 2
		)
	draw_rect(Rect2(middle - Vector2(4.5, 4.5), Vector2(9.0, 9.0)), DARK)


func _draw_stick(middle: Vector2, letter: String, way: Vector2) -> void:
	draw_circle(middle, 14.5, DARK, true, -1.0, true)
	draw_arc(middle, 14.5, 0.0, TAU, 40, EDGE, 1.5, true)
	if way == Vector2.ZERO:
		draw_circle(middle, 10.0, Palette.ACCENT, true, -1.0, true)
		_write(letter, middle, SMALL, Palette.ACCENT_TEXT)
		return
	draw_circle(middle, 8.5, BODY, true, -1.0, true)
	_write(letter, middle, SMALL, Palette.TEXT)
	_arrow(middle + way * 14.0, way, 5.5, Palette.ACCENT)


## Menu and view: the two small ones in the middle of the pad.
func _draw_small(is_menu: bool, middle: Vector2) -> void:
	_box(Rect2(middle - Vector2(15.0, 10.0), Vector2(30.0, 20.0)), DARK, EDGE, 10)
	if is_menu:
		for line: int in 3:
			var at: Vector2 = middle + Vector2(-6.0, float(line - 1) * 4.5)
			draw_line(at, at + Vector2(12.0, 0.0), Palette.TEXT, 1.8)
		return
	draw_rect(Rect2(middle + Vector2(-6.0, -5.0), Vector2(8.0, 6.5)), Palette.TEXT, false, 1.6)
	draw_rect(Rect2(middle + Vector2(-2.0, -1.5), Vector2(8.0, 6.5)), Palette.TEXT, false, 1.6)


## Shoulder buttons are flat, triggers are tall and round at the top.
func _draw_shoulder() -> void:
	var is_trigger: bool = _event is InputEventJoypadMotion
	var top: float = 1.0 if is_trigger else 7.0
	var round_top: int = 14 if is_trigger else 8
	var box: Rect2 = Rect2(Vector2(1.0, top), Vector2(size.x - 2.0, size.y - top - 3.0))
	_box(box, DARK, EDGE, 5, [round_top, round_top, 5, 5])
	_write(_text, box.get_center() + Vector2(0.0, 1.0), SMALL + 1, Palette.TEXT)


func _arrow(tip: Vector2, way: Vector2, long: float, colour: Color) -> void:
	var side: Vector2 = way.orthogonal() * long
	draw_colored_polygon([tip + way * long, tip - way * 0.5 + side, tip - way * 0.5 - side], colour)


func _box(
	box: Rect2, fill: Color, edge: Color, corner: int, corners: Array[int] = [-1, -1, -1, -1]
) -> void:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = edge
	style.set_border_width_all(1)
	for index: int in 4:
		style.set_corner_radius(index as Corner, corner if corners[index] < 0 else corners[index])
	draw_style_box(style, box)


func _write(text: String, middle: Vector2, letter: int, colour: Color) -> void:
	var font: Font = get_theme_font("font", &"KeycapLabel")
	var wide: float = _wide(text, letter)
	var down: float = (font.get_ascent(letter) - font.get_descent(letter)) * 0.5
	draw_string(
		font,
		middle + Vector2(-wide * 0.5, down),
		text,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1.0,
		letter,
		colour
	)


func _wide(text: String, letter: int) -> float:
	var font: Font = get_theme_font("font", &"KeycapLabel")
	return font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, letter).x
