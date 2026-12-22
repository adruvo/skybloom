class_name BenchCursor
extends Control
## The hand's place on the screen for stick and keys, and a ring that fills while a held
## step needs time. The mouse has its own arrow. A tag names the thing the hand could take.

const RADIUS: float = 15.0

var _view: BenchView
var _name: Label = Ui.plain("")
var _tag: PanelContainer


func _init(view: BenchView) -> void:
	_view = view
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_tag = Ui.panel(&"HudPanel", _name)
	_tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_tag)


func _process(_delta: float) -> void:
	var title: String = _view.shelf.title()
	_tag.visible = not title.is_empty()
	if _tag.visible:
		_name.text = title
		_tag.reset_size()
		var to: Vector2 = _view.pointer.position + Vector2(-_tag.size.x * 0.5, -_tag.size.y - 26.0)
		_tag.position = to.clamp(Vector2.ZERO, size - _tag.size)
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
