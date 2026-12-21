class_name BenchCursor
extends Control
## The hand's place on the screen for stick and keys, and a ring that fills while a held
## step needs time. The mouse has its own arrow.

const RADIUS: float = 15.0

var _view: BenchView


func _init(view: BenchView) -> void:
	_view = view
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var at: Vector2 = _view.pointer.position
	if InputHints.device == InputGlyphs.Device.GAMEPAD:
		draw_arc(at, RADIUS, 0.0, TAU, 32, Palette.NIGHT_DEEP, 6.0, true)
		draw_arc(at, RADIUS, 0.0, TAU, 32, Palette.ACCENT_BRIGHT, 2.5, true)
	var close: CloseStep = _view.current() as CloseStep
	if close != null and close.progress() > 0.0:
		draw_arc(
			at, 34.0, -PI * 0.5, -PI * 0.5 + TAU * close.progress(), 48, Palette.ACCENT, 7.0, true
		)
