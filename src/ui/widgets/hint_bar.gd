class_name HintBar
extends HBoxContainer
## Row of input hints ("Enter Select", "A Select") that follows the last used device. What has no
## button on a mouse can be clicked in the row itself when ON_CLICK names it.

## Actions somebody with only a mouse in the hand must be able to do.
const ON_CLICK: Array[StringName] = [&"advance"]

## Mouse buttons that do the same on this screen only, for those who hold a mouse.
var mouse: Dictionary[StringName, MouseButton] = {}

var _actions: Array[StringName] = []
var _labels: Array[String] = []


func _ready() -> void:
	add_theme_constant_override("separation", 12)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	Events.input_device_changed.connect(_on_device_changed)
	Events.setting_changed.connect(_on_setting_changed)
	_rebuild()


## actions and labels are parallel lists; labels are translation keys.
func set_hints(actions: Array[StringName], labels: Array[String]) -> void:
	_actions = actions
	_labels = labels
	if is_inside_tree():
		_rebuild()


## Glyph texts currently shown, in order. Used by tests.
func shown_glyphs() -> PackedStringArray:
	var result: PackedStringArray = PackedStringArray()
	for index: int in _actions.size():
		var event: InputEvent = _event_of(_actions[index])
		if event != null:
			result.append(InputGlyphs.event_text(event, InputHints.pad))
	return result


func _event_of(action: StringName) -> InputEvent:
	if InputHints.device != InputGlyphs.Device.MOUSE:
		return InputHints.event_of(action)
	var button: MouseButton = MOUSE_BUTTON_LEFT if ON_CLICK.has(action) else MOUSE_BUTTON_NONE
	button = mouse.get(action, button)
	if button == MOUSE_BUTTON_NONE:
		return InputHints.event_of(action)
	var event: InputEventMouseButton = InputEventMouseButton.new()
	event.button_index = button
	return event


func _on_device_changed(_device: int) -> void:
	_rebuild()


func _on_setting_changed(key: StringName) -> void:
	if key == &"input_bindings" or key == &"":
		_rebuild()


func _rebuild() -> void:
	for child: Node in get_children():
		remove_child(child)
		child.queue_free()
	for index: int in mini(_actions.size(), _labels.size()):
		var event: InputEvent = _event_of(_actions[index])
		if event == null:
			continue
		add_child(GlyphIcon.new(event, InputHints.pad))
		if _labels[index].is_empty():
			continue
		var is_clicked: bool = InputHints.device == InputGlyphs.Device.MOUSE
		if is_clicked and ON_CLICK.has(_actions[index]):
			var button: Button = Ui.button(
				_labels[index], _do.bind(_actions[index]), &"SmallButton"
			)
			button.focus_mode = Control.FOCUS_NONE
			add_child(button)
		else:
			add_child(Ui.label(_labels[index], &"DimLabel"))
		var gap: Control = Control.new()
		gap.custom_minimum_size = Vector2(20.0, 0.0)
		add_child(gap)


## The click counts as the action that it stands for.
func _do(action: StringName) -> void:
	for pressed: bool in [true, false]:
		var event: InputEventAction = InputEventAction.new()
		event.action = action
		event.pressed = pressed
		Input.parse_input_event(event)
