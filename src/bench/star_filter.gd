class_name StarFilter
extends VBoxContainer
## When the case has several layers, a list of the kinds of star that lie in it: one tap and only
## those are left on top.

const FEW: int = 30
const COLUMNS: int = 3

var _view: BenchView
var _open: Button
var _list: PanelContainer
var _shown_for: int = -1


func _init(view: BenchView) -> void:
	_view = view
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation", 10)


func _ready() -> void:
	_list = Ui.panel(&"PaperPanel", Control.new())
	_list.visible = false
	_list.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	add_child(_list)
	_open = _button("", _toggle, &"SmallButton")
	_open.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	add_child(_open)
	_view.hand_changed.connect(refresh)
	refresh()


func refresh() -> void:
	var is_useful: bool = (
		_view.kinds.size() > FEW
		and _view.state.step == BenchState.Step.STARS
		and not _view.holds_shells()
	)
	visible = is_useful
	if not is_useful:
		_list.visible = false
		return
	_open.text = _name_of(_view.family)
	if _shown_for != _view.kinds.size():
		_shown_for = _view.kinds.size()
		_fill()


func _fill() -> void:
	Ui.clear(_list)
	var grid: GridContainer = GridContainer.new()
	grid.columns = COLUMNS
	var families: Array[int] = [BenchView.ALL]
	for kind: int in _view.kinds:
		if not families.has(StarKind.family(kind)):
			families.append(StarKind.family(kind))
	for family: int in families:
		var entry: Button = _button(_name_of(family), _choose.bind(family), &"PaperSmallButton")
		entry.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(entry)
	_list.add_child(grid)


func _choose(family: int) -> void:
	_list.visible = false
	_view.show_family(family)


func _toggle() -> void:
	_list.visible = not _list.visible


func _name_of(family: int) -> String:
	return "STARS_ALL" if family == BenchView.ALL else StarFamilies.name_key(family)


## The hand owns the arrow keys on the bench, so nothing here takes the focus.
func _button(text: String, action: Callable, variation: StringName) -> Button:
	var button: Button = Ui.button(text, action, variation)
	button.focus_mode = Control.FOCUS_NONE
	return button
