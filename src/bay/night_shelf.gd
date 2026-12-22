class_name NightShelf
extends VBoxContainer
## Shows of the open bay: the one on the board with its place, length, mortars and season, and
## under it those that were kept.

signal watched(tape: ShowTape)
## Place or season has changed: the bay turns to it.
signal night_changed
signal changed

const LEAST_LIST: float = 70.0

## What can be done here. The board adds what it can do on every page.
var actions: HFlowContainer = HFlowContainer.new()

var _compose: Button
var _bay: OpenBay
var _chosen: OpenNight
var _list: VBoxContainer = Ui.column(6)
var _actions: Array[Button] = []
var _place: OptionCycle = OptionCycle.new()
var _length: OptionCycle = OptionCycle.new()
var _mortars: OptionCycle = OptionCycle.new()
var _season: OptionCycle = OptionCycle.new()


func _init(bay: OpenBay) -> void:
	_bay = bay
	if not bay.book.nights.is_empty():
		_chosen = bay.book.nights[-1]
	add_theme_constant_override("separation", 12)
	size_flags_vertical = Control.SIZE_EXPAND_FILL


func _ready() -> void:
	add_child(Ui.panel(&"SlipPanel", _make_sheet()))
	var top: HBoxContainer = Ui.row(12)
	_compose = Ui.button("BAY_COMPOSE", _bay.plan_show, &"PaperButton")
	top.add_child(_compose)
	top.add_child(Ui.button("BAY_NEW_NIGHT", _on_new, &"PaperSmallButton"))
	add_child(top)
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.custom_minimum_size = Vector2(0.0, LEAST_LIST)
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_list)
	add_child(scroll)
	actions.add_theme_constant_override("h_separation", 8)
	actions.add_theme_constant_override("v_separation", 8)
	_actions = [
		Ui.button("BAY_WATCH", _watch, &"PaperSmallButton"),
		Ui.button("BAY_OPEN_NIGHT", _hang, &"PaperSmallButton"),
		Ui.button("BAY_COPY", _copy, &"PaperSmallButton"),
		Ui.button("BAY_RENAME", _rename, &"PaperSmallButton"),
		Ui.button("BAY_THROW", _throw, &"PaperSmallButton"),
	]
	for button: Button in _actions:
		actions.add_child(button)
	add_child(actions)
	_fill()


func focus_first() -> void:
	_compose.grab_focus()


func _make_sheet() -> Control:
	var grid: GridContainer = GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 20)
	grid.add_theme_constant_override("v_separation", 6)
	var night: OpenNight = _bay.night
	var seconds: PackedStringArray = PackedStringArray()
	for length: float in OpenNight.LENGTHS:
		seconds.append(tr("BAY_SECONDS") % int(length))
	var mortars: PackedStringArray = PackedStringArray()
	for count: int in range(OpenNight.LEAST_MORTARS, Shows.MOST_MORTARS + 1):
		mortars.append(str(count))
	_place.set_options(OpenNight.PLACE_KEYS, night.place)
	_length.set_options(seconds, night.length)
	_mortars.set_options(mortars, night.mortars - OpenNight.LEAST_MORTARS)
	_season.set_options(OpenNight.SEASON_KEYS, night.season)
	var rows: Dictionary[String, OptionCycle] = {
		"BAY_WHERE": _place,
		"BAY_LENGTH": _length,
		"BAY_MORTARS": _mortars,
		"BAY_SEASON": _season,
	}
	for title: String in rows:
		var label: Label = Ui.label(title, &"InkLabel")
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(label)
		rows[title].use_ink()
		rows[title].selected.connect(_on_night.unbind(1))
		grid.add_child(rows[title])
	return grid


func _on_night() -> void:
	_bay.change_night(
		_place.index as Shows.Place,
		_length.index,
		_mortars.index + OpenNight.LEAST_MORTARS,
		_season.index
	)
	night_changed.emit()
	_bay.touched.emit()


func _fill() -> void:
	Ui.clear(_list)
	for button: Button in _actions:
		button.disabled = _chosen == null
	if _bay.book.nights.is_empty():
		_list.add_child(Ui.label("BAY_NO_NIGHTS", &"InkHandLabel", true))
	for index: int in range(_bay.book.nights.size() - 1, -1, -1):
		var kept: OpenNight = _bay.book.nights[index]
		var line: Button = Ui.button(_line_of(kept), _choose.bind(kept), &"PaperSmallButton")
		line.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		line.alignment = HORIZONTAL_ALIGNMENT_LEFT
		line.toggle_mode = true
		line.button_pressed = kept == _chosen
		_list.add_child(line)


func _line_of(kept: OpenNight) -> String:
	var board: ShowProgramme = kept.programme()
	board.cues = kept.cues
	var place: String = tr(OpenNight.PLACE_KEYS[kept.place])
	var facts: String = tr("BAY_NIGHT_LINE") % [place, int(board.seconds), board.shells()]
	return "%s  -  %s" % [tr(Recipe.title_key(kept.title)), facts]


func _choose(kept: OpenNight) -> void:
	_chosen = kept
	for index: int in _list.get_child_count():
		var line: Button = _list.get_child(index)
		line.button_pressed = _bay.book.nights[_bay.book.nights.size() - 1 - index] == kept


func _on_new() -> void:
	_bay.hang(OpenNight.new())
	changed.emit()


func _watch() -> void:
	watched.emit(ShowTape.of_night(_chosen))


func _hang() -> void:
	_bay.hang(_chosen)
	_bay.plan_show()


func _copy() -> void:
	DisplayServer.clipboard_set(ShareCode.of_show(_chosen))
	Events.toast_requested.emit("CODE_COPIED")


func _rename() -> void:
	_bay.book.rename(_chosen)
	_fill()
	_bay.touched.emit()


func _throw() -> void:
	var dialog: ConfirmDialog = ConfirmDialog.create(
		"BAY_THROW_TITLE", "BAY_THROW_TEXT", "BAY_THROW"
	)
	UiOverlay.open(get_parent_control(), dialog, get_parent_control().get_parent())
	dialog.finished.connect(_on_thrown)


func _on_thrown(confirmed: bool) -> void:
	if confirmed:
		_bay.book.forget(_chosen)
		changed.emit()
