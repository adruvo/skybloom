class_name ReadingScroll
extends ScrollContainer
## Text on a sheet that never gets taller than the screen. What does not fit scrolls with the
## wheel, and with keys and stick as long as there is nothing inside to put the focus on.

## Pixels a second for keys and stick.
const SPEED: float = 900.0

## Height that is kept whatever lies on the sheet; 0 follows the text.
var fixed_height: float = 0.0
## Something at the bottom of the screen that the sheet must not reach.
var stays_above: Control:
	set(value):
		stays_above = value
		value.minimum_size_changed.connect(_fit)

var _content: Control
var _sheet: Control
var _margin: float
var _part: float = 0.0


## sheet is the whole paper with everything around the text, margin the room above and below it.
func _init(content: Control, sheet: Control, margin: float) -> void:
	_content = content
	_sheet = sheet
	_margin = margin
	horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	follow_focus = true
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(content)


func _ready() -> void:
	_content.minimum_size_changed.connect(_fit)
	# Text that wraps knows its height only when it has got its width, here and in the rest
	# of the sheet.
	_sheet.minimum_size_changed.connect(_fit)
	get_viewport().size_changed.connect(_fit)
	_fit()


func _process(delta: float) -> void:
	if _has_focusable(_content):
		return
	_part += Input.get_axis(&"ui_up", &"ui_down") * SPEED * delta
	var whole: int = int(_part)
	_part -= float(whole)
	scroll_vertical += whole


## True when a part of the text is hidden until somebody scrolls.
func is_cut() -> bool:
	return size.y + 0.5 < _content.get_combined_minimum_size().y


static func _has_focusable(parent: Control) -> bool:
	for child: Node in parent.get_children():
		var control: Control = child as Control
		if control == null:
			continue
		if control.focus_mode == Control.FOCUS_ALL or _has_focusable(control):
			return true
	return false


func _fit() -> void:
	var wanted: float = fixed_height
	if wanted <= 0.0:
		wanted = _content.get_combined_minimum_size().y
	var around: float = _sheet.get_combined_minimum_size().y - custom_minimum_size.y
	if stays_above != null:
		around += stays_above.get_combined_minimum_size().y + _margin
	var room: float = maxf(get_viewport_rect().size.y - _margin * 2.0 - around, 0.0)
	custom_minimum_size.y = minf(wanted, room)
