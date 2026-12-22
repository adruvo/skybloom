class_name BenchCursor
extends Control
## The hand's place on the screen for stick and keys, and a ring that fills while a held
## step needs time. The mouse has its own arrow. A tag names the thing the hand could take, and
## another one says in words what the slate shows while the hand is near it.

const RADIUS: float = 15.0
const WORDS_WIDE: float = 400.0

var _view: BenchView
var _name: Label = Ui.plain("")
var _tag: PanelContainer
var _words: Label = Ui.plain("", &"DimLabel", true)
var _card: PanelContainer


func _init(view: BenchView) -> void:
	_view = view
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_tag = Ui.panel(&"HudPanel", _name)
	_tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_tag)
	_words.custom_minimum_size.x = WORDS_WIDE
	_words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_card = Ui.panel(&"HudPanel", _words)
	_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_card)


func _process(_delta: float) -> void:
	var title: String = _view.shelf.title()
	if title.is_empty():
		title = _view.current().reads()
	_tag.visible = not title.is_empty()
	if _tag.visible:
		_name.text = title
		_tag.reset_size()
		var to: Vector2 = _view.pointer.position + Vector2(-_tag.size.x * 0.5, -_tag.size.y - 26.0)
		_tag.position = to.clamp(Vector2.ZERO, size - _tag.size)
	_show_words()
	queue_redraw()


## The words stand below the slate, inside the screen.
func _show_words() -> void:
	var picture: PictureSlate = _view.shelf.picture
	_card.visible = _view.current().shot() == "bench" and not picture.words.is_empty()
	if not _card.visible:
		return
	_words.text = picture.words
	_card.reset_size()
	var foot: Vector2 = get_viewport().get_camera_3d().unproject_position(picture.foot())
	var to: Vector2 = foot - Vector2(_card.size.x * 0.5, 0.0)
	_card.position = to.clamp(Vector2.ZERO, size - _card.size)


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
