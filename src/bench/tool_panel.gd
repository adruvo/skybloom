class_name ToolPanel
extends PanelContainer
## Which tool, which layer of the bowl and how many times the hand repeats around it.

var _campaign: Campaign
var _view: BenchView
var _tools: Array[Button] = []
var _layers: Array[Button] = []
var _folds: Label = Ui.plain("", &"CountLabel")
var _room: Label = Ui.plain("", &"DimLabel")
var _ids: Array[int] = []


func _init(campaign: Campaign, view: BenchView) -> void:
	_campaign = campaign
	_view = view
	theme_type_variation = &"HudPanel"
	_ids = Catalogue.tools(campaign.evening)


func _ready() -> void:
	var column: VBoxContainer = Ui.column(5)
	column.custom_minimum_size = Vector2(300.0, 0.0)
	add_child(column)
	column.add_child(Ui.label("BENCH_TOOL", &"SectionLabel"))
	for id: int in _ids:
		_tools.append(_choice(column, Catalogue.TOOL_KEYS[id], _choose_tool.bind(id)))
	column.add_child(Ui.label("BENCH_LAYER", &"SectionLabel"))
	for id: int in BenchGeometry.LAYERS:
		_layers.append(_choice(column, BenchGeometry.LAYER_KEYS[id], _choose_layer.bind(id)))
	column.add_child(Ui.label("BENCH_FOLDS", &"SectionLabel"))
	var row: HBoxContainer = Ui.row(8)
	row.add_child(_choice(null, "-", _change_folds.bind(-1)))
	_folds.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_folds.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	row.add_child(_folds)
	row.add_child(_choice(null, "+", _change_folds.bind(1)))
	column.add_child(row)
	column.add_child(_room)
	var empty: Button = Ui.button("BENCH_CLEAR", _campaign.bench.clear_half, &"SmallButton")
	empty.focus_mode = Control.FOCUS_NONE
	column.add_child(empty)


func handle(event: InputEvent) -> bool:
	if event.is_action_pressed(&"tool_next"):
		_choose_tool(_ids[posmod(_ids.find(_view.tool) + 1, _ids.size())])
	elif event.is_action_pressed(&"layer_next"):
		_choose_layer(posmod(_view.layer + 1, BenchGeometry.LAYERS))
	elif event.is_action_pressed(&"layer_prev"):
		_choose_layer(posmod(_view.layer - 1, BenchGeometry.LAYERS))
	elif event.is_action_pressed(&"symmetry_next"):
		_change_folds(1)
	elif event.is_action_pressed(&"symmetry_prev"):
		_change_folds(-1)
	else:
		return false
	return true


func refresh() -> void:
	for index: int in _tools.size():
		_tools[index].set_pressed_no_signal(_ids[index] == _view.tool)
	var layer: BenchGeometry.Layer = BenchState.tool_layer(_view.tool, _view.layer)
	for index: int in _layers.size():
		_layers[index].set_pressed_no_signal(index == layer)
	_folds.text = "%d x" % _view.folds
	_room.text = tr("BENCH_ROOM") % _campaign.bench.room_left()


func _choice(parent: Control, text: String, action: Callable) -> Button:
	var button: Button = Ui.button(text, action, &"SmallButton")
	button.focus_mode = Control.FOCUS_NONE
	button.toggle_mode = parent != null
	if parent != null:
		parent.add_child(button)
	return button


func _choose_tool(id: int) -> void:
	_view.tool = id as Catalogue.Tool
	_campaign.bench.changed.emit()


func _choose_layer(id: int) -> void:
	_view.layer = id as BenchGeometry.Layer
	refresh()


func _change_folds(way: int) -> void:
	var index: int = BenchState.FOLDS.find(_view.folds)
	_view.folds = BenchState.FOLDS[clampi(index + way, 0, BenchState.FOLDS.size() - 1)]
	refresh()
