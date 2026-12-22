class_name SpeechBox
extends PanelContainer
## What somebody says, on a slip of paper: the name, then the words as they are spoken.
## One press shows the whole line, the next one goes on.

signal line_started
signal line_ended
signal finished

const CHARS_PER_SECOND: float = 46.0

## Numbers that a line may name, as in "{lights}".
var values: Dictionary = {}

var _name: Label = Ui.label("", &"InkNameLabel")
var _text: Label = Ui.plain("", &"InkLabel", true)
var _next: Button
var _lines: PackedStringArray = PackedStringArray()
var _index: int = -1
var _speaking: bool = false


func _init() -> void:
	theme_type_variation = &"PaperPanel"
	custom_minimum_size = Vector2(1180.0, 250.0)
	# A click on the paper goes through to _unhandled_input like one beside it.
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var column: VBoxContainer = Ui.column(8)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(column)
	column.add_child(_name)
	_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_text.custom_minimum_size = Vector2(1100.0, 0.0)
	column.add_child(_text)
	_next = Ui.button("COMMON_NEXT", advance, &"PaperButton")
	_next.size_flags_horizontal = Control.SIZE_SHRINK_END
	column.add_child(_next)


func _ready() -> void:
	UiOverlay.focus(_next)


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and not current_line().is_empty():
		_text.text = tr(current_line()).format(values)


## A click anywhere is as good as one on the button.
func _unhandled_input(event: InputEvent) -> void:
	var click: InputEventMouseButton = event as InputEventMouseButton
	if click != null and click.pressed and click.button_index == MOUSE_BUTTON_LEFT:
		get_viewport().set_input_as_handled()
		advance()


func say(speaker: String, lines: PackedStringArray) -> void:
	_name.text = speaker
	_lines = lines
	_index = -1
	_go_on()


## True when a press only completed the line.
func advance() -> void:
	if _speaking:
		_end_line()
	else:
		_go_on()


func is_speaking() -> bool:
	return _speaking


## Key of the line on the paper.
func current_line() -> String:
	return _lines[_index] if _index >= 0 and _index < _lines.size() else ""


func _process(delta: float) -> void:
	if not _speaking:
		return
	var count: int = maxi(_text.get_total_character_count(), 1)
	_text.visible_ratio += delta * CHARS_PER_SECOND / float(count)
	if _text.visible_ratio >= 1.0:
		_end_line()


func _go_on() -> void:
	_index += 1
	if _index >= _lines.size():
		finished.emit()
		return
	_text.text = tr(_lines[_index]).format(values)
	_text.visible_ratio = 1.0 if Juice.reduced_motion else 0.0
	_speaking = true
	line_started.emit()


func _end_line() -> void:
	_text.visible_ratio = 1.0
	_speaking = false
	line_ended.emit()
