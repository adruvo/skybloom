class_name BenchPanel
extends PanelContainer
## What the hand holds, in four short lines with arrows. Everything here also lies on the
## bench itself (BenchShelf); this is the quick way and the one that needs no aiming.

const WIDE: float = 372.0

var _view: BenchView
var _icon: StarIcon
var _values: Array[Label] = []
var _room: Label = Ui.plain("", &"DimLabel")
var _strip: PaletteStrip = PaletteStrip.new()
var _contrast: Label = Ui.label("", &"DimLabel")
var _lights: Label = Ui.plain("", &"DimLabel")


func _init(view: BenchView) -> void:
	_view = view
	theme_type_variation = &"HudPanel"
	_icon = StarIcon.new(view.kind, 30.0)


func _ready() -> void:
	var column: VBoxContainer = Ui.column(4)
	column.custom_minimum_size = Vector2(WIDE, 0.0)
	add_child(column)
	_add_line(column, _view.step_kind, _icon)
	_add_line(column, _view.step_tool)
	_add_line(column, _view.step_layer)
	_add_line(column, _view.step_folds)
	column.add_child(_strip)
	var said: HBoxContainer = Ui.row(8)
	_contrast.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	said.add_child(_contrast)
	said.add_child(_lights)
	column.add_child(said)
	var last: HBoxContainer = Ui.row(8)
	_room.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	last.add_child(_room)
	last.add_child(_quiet("BENCH_CLEAR", _view.state.clear_half))
	column.add_child(last)
	_view.hand_changed.connect(refresh)
	refresh()


func handle(event: InputEvent) -> bool:
	if event.is_action_pressed(&"star_next", true):
		_view.step_kind(1)
	elif event.is_action_pressed(&"star_prev", true):
		_view.step_kind(-1)
	elif event.is_action_pressed(&"tool_next"):
		_view.step_tool(1)
	elif event.is_action_pressed(&"layer_next"):
		_view.step_layer(1)
	elif event.is_action_pressed(&"layer_prev"):
		_view.step_layer(-1)
	elif event.is_action_pressed(&"symmetry_next"):
		_view.step_folds(1)
	elif event.is_action_pressed(&"symmetry_prev"):
		_view.step_folds(-1)
	else:
		return false
	return true


func refresh() -> void:
	_icon.show_kind(_view.kind)
	var layer: BenchGeometry.Layer = BenchState.tool_layer(_view.tool, _view.layer)
	_values[0].text = "%s  %d" % [Ui.star_name(_view.kind), _view.state.left_of(_view.kind)]
	_values[1].text = tr(Catalogue.TOOL_KEYS[_view.tool])
	_values[2].text = tr(BenchGeometry.LAYER_KEYS[layer])
	_values[3].text = "%s  %dx" % [tr("BENCH_FOLDS"), _view.folds]
	var design: ShellDesign = _view.state.design
	_contrast.text = _strip.show_design(design)
	_lights.text = tr("BENCH_COUNT") % design.positions().size()
	_room.text = tr("BENCH_ROOM") % _view.state.room_left()


func _add_line(column: VBoxContainer, change: Callable, icon: Control = null) -> void:
	var row: HBoxContainer = Ui.row(8)
	row.add_child(_quiet("<", change.bind(-1)))
	if icon != null:
		row.add_child(icon)
	var value: Label = Ui.plain("")
	value.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	value.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	row.add_child(value)
	_values.append(value)
	row.add_child(_quiet(">", change.bind(1)))
	column.add_child(row)


## The hand owns the arrow keys on the bench, so nothing here takes the focus.
func _quiet(text: String, action: Callable) -> Button:
	var button: Button = Ui.button(text, action, &"SmallButton")
	button.focus_mode = Control.FOCUS_NONE
	return button
