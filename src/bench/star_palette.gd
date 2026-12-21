class_name StarPalette
extends PanelContainer
## The stars on the shelf that can be used tonight, with what is left of each.

const ROW: float = 50.0
const GAP: int = 4
const ROWS_SEEN: int = 8

var _campaign: Campaign
var _view: BenchView
var _kinds: Array[int] = []
var _scroll: ScrollContainer
var _buttons: Array[Button] = []
var _names: Array[Label] = []
var _counts: Array[Label] = []


func _init(campaign: Campaign, view: BenchView) -> void:
	_campaign = campaign
	_view = view
	theme_type_variation = &"HudPanel"
	_kinds = Catalogue.kinds(campaign.evening)


func _ready() -> void:
	var column: VBoxContainer = Ui.column(GAP)
	add_child(column)
	column.add_child(Ui.label("BENCH_STARS", &"SectionLabel"))
	var shelf: VBoxContainer = Ui.column(GAP)
	_scroll = Ui.scroll(shelf)
	var rows: int = mini(_kinds.size(), ROWS_SEEN)
	_scroll.custom_minimum_size = Vector2(404.0, float(rows) * (ROW + float(GAP)))
	column.add_child(_scroll)
	for kind: int in _kinds:
		var button: Button = Ui.button("", _choose.bind(kind), &"SmallButton")
		button.toggle_mode = true
		button.focus_mode = Control.FOCUS_NONE
		button.custom_minimum_size = Vector2(390.0, ROW)
		var row: HBoxContainer = Ui.row(12)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 8)
		row.add_child(StarIcon.new(kind, 32.0))
		var title: Label = Ui.plain(Ui.star_name(kind), &"DimLabel")
		title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		title.clip_text = true
		row.add_child(title)
		var count: Label = Ui.plain("", &"DimLabel")
		row.add_child(count)
		button.add_child(row)
		shelf.add_child(button)
		_buttons.append(button)
		_names.append(title)
		_counts.append(count)


func handle(event: InputEvent) -> bool:
	if event.is_action_pressed(&"star_next", true):
		_choose(_kinds[posmod(_kinds.find(_view.kind) + 1, _kinds.size())])
	elif event.is_action_pressed(&"star_prev", true):
		_choose(_kinds[posmod(_kinds.find(_view.kind) - 1, _kinds.size())])
	else:
		return false
	return true


func refresh() -> void:
	for index: int in _buttons.size():
		var left: int = _campaign.bench.left_of(_kinds[index])
		var chosen: bool = _kinds[index] == _view.kind
		_buttons[index].set_pressed_no_signal(chosen)
		for label: Label in [_names[index], _counts[index]]:
			var ink: Color = Palette.ACCENT_TEXT if chosen else Palette.TEXT
			label.add_theme_color_override("font_color", ink)
		_counts[index].text = str(left)
		_buttons[index].modulate.a = 1.0 if left > 0 else 0.55


func _choose(kind: int) -> void:
	_view.kind = kind
	refresh()
	_scroll.ensure_control_visible(_buttons[_kinds.find(kind)])
