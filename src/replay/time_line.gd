class_name TimeLine
extends Control
## The whole show as a line with a mark for every burst. Press or drag to go to a moment.

signal sought(moment: float)

const HIGH: float = 46.0
const MARK: float = 15.0

var _tape: ShowTape
var _now: float = 0.0
var _is_held: bool = false


func _init(tape: ShowTape) -> void:
	_tape = tape
	custom_minimum_size = Vector2(0.0, HIGH)
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND


func set_now(moment: float) -> void:
	_now = moment
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	var button: InputEventMouseButton = event as InputEventMouseButton
	if button != null and button.button_index == MOUSE_BUTTON_LEFT:
		_is_held = button.pressed
		if button.pressed:
			_seek(button.position.x)
		accept_event()
	elif event is InputEventMouseMotion and _is_held:
		_seek((event as InputEventMouseMotion).position.x)
		accept_event()


func _seek(x: float) -> void:
	var share: float = clampf(x / size.x, 0.0, 1.0)
	sought.emit(lerpf(_tape.starts_at(), _tape.ends_at(), share))


func _x(moment: float) -> float:
	return inverse_lerp(_tape.starts_at(), _tape.ends_at(), moment) * size.x


func _draw() -> void:
	var y: float = size.y * 0.5
	draw_line(Vector2(0.0, y), Vector2(size.x, y), Color(Palette.TEXT_DIM, 0.4), 4.0, true)
	var here: float = _x(_now)
	draw_line(Vector2(0.0, y), Vector2(here, y), Palette.ACCENT, 4.0, true)
	for shot: ShowTape.Shot in _tape.shots:
		var x: float = _x(shot.bursts_at())
		var tall: float = MARK * (0.6 + 0.2 * float(shot.volley - 1))
		var ink: Color = StarColours.PAINT[StarKind.colour(shot.bloom.kinds[0])]
		draw_line(Vector2(x, y - tall), Vector2(x, y + tall), Color(ink, 0.9), 3.0, true)
	draw_circle(Vector2(here, y), 11.0, Palette.ACCENT_BRIGHT, true, -1.0, true)
