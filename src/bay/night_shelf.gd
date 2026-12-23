class_name NightShelf
extends VBoxContainer
## Shows of the open bay: the one on the board with its place, length, mortars and season, and
## under it those that were kept: the player's own, then those of the story as they were played.

## A show is to be seen again, under the weather of an evening of the story.
signal watched(tape: ShowTape, evening: int)
## Place or season has changed: the bay turns to it.
signal night_changed
signal changed

const LEAST_LIST: float = 70.0

## What can be done here. The board adds what it can do on every page.
var actions: HFlowContainer = HFlowContainer.new()

var _compose: Button
var _bay: OpenBay
var _chosen: OpenNight
## The same one, when it comes from the story.
var _from_story: StoryShow
var _lines: Dictionary[OpenNight, Button] = {}
var _list: VBoxContainer = Ui.column(6)
var _actions: Array[Button] = []
var _rename_button: Button = Ui.button("BAY_RENAME", _rename, &"PaperSmallButton")
var _throw_button: Button = Ui.button("BAY_THROW", _throw, &"PaperSmallButton")
var _place: OptionCycle = OptionCycle.new()
var _length: OptionCycle = OptionCycle.new()
var _mortars: OptionCycle = OptionCycle.new()
var _season: OptionCycle = OptionCycle.new()


func _init(bay: OpenBay) -> void:
	_bay = bay
	var story: Array[StoryShow] = bay.story_shows()
	if not bay.book.nights.is_empty():
		_chosen = bay.book.nights[-1]
	elif not story.is_empty():
		_from_story = story[-1]
		_chosen = _from_story.night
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
		_rename_button,
		_throw_button,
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
	_lines.clear()
	if _bay.book.nights.is_empty():
		_add_note("BAY_NO_NIGHTS")
	for index: int in range(_bay.book.nights.size() - 1, -1, -1):
		_add_line(_bay.book.nights[index], null)
	var story: Array[StoryShow] = _bay.story_shows()
	if not story.is_empty() or _bay.has_lost_shows():
		_list.add_child(Ui.label("BAY_STORY_NIGHTS", &"CorkLabel"))
	story.reverse()
	for show: StoryShow in story:
		_add_line(show.night, show)
	if _bay.has_lost_shows():
		_add_note("BAY_LOST_NIGHTS")
	_choose(_chosen, _from_story)


func _add_note(text: String) -> void:
	_list.add_child(Ui.panel(&"SlipPanel", Ui.label(text, &"InkHandLabel", true)))


func _add_line(night: OpenNight, show: StoryShow) -> void:
	var line: Button = Ui.button(
		ShowWords.line(night), _choose.bind(night, show), &"PaperSmallButton"
	)
	if show != null:
		line.text += "\n" + ShowWords.evening(show)
	line.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	line.alignment = HORIZONTAL_ALIGNMENT_LEFT
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.toggle_mode = true
	_lines[night] = line
	_list.add_child(line)


## What belongs to the story can be seen, sent away and hung on the board, but it stays what it was.
func _choose(night: OpenNight, show: StoryShow) -> void:
	_chosen = night
	_from_story = show
	for each: OpenNight in _lines:
		_lines[each].button_pressed = each == night
	for button: Button in _actions:
		button.disabled = night == null
	_rename_button.disabled = night == null or not night.story.is_empty()
	_throw_button.disabled = night == null or show != null


func _on_new() -> void:
	_bay.hang(OpenNight.new())
	changed.emit()


func _watch() -> void:
	var tape: ShowTape = ShowTape.of_night(_chosen)
	if _from_story != null:
		tape = _from_story.tape()
	watched.emit(tape, _chosen.weather_evening())


func _hang() -> void:
	_bay.hang(_chosen)
	_bay.plan_show()


func _copy() -> void:
	Platform.clipboard.copy(ShareCode.of_show(_chosen))
	Platform.note([Feats.POST_OUT])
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
