class_name PlanStage
extends Stage
## Compose the programme: shells on a line of time under the real sky, with the town's
## excitement drawn above it. Any passage can be tried out at once.

const PREVIEW_AHEAD: float = 1.0

var board: PlanBoard

var _list: VBoxContainer = Ui.column(6)
var _choices: Array[Button] = []
var _score: Label = Ui.plain("", &"AccentLabel")
var _notes: HFlowContainer = HFlowContainer.new()
var _start_buttons: Array[Button] = []
var _titles: Array[Label] = []
var _preview: ShowRun
var _preview_until: float = 0.0
var _preview_button: Button


func _begin() -> void:
	world.send_home()
	world.gather_crowd(4)
	world.go("pier")
	add_status()
	var column: VBoxContainer = Ui.column(10)
	var top: HBoxContainer = Ui.row(24)
	top.add_child(Ui.label("PLAN_TITLE", &"HeaderLabel"))
	_score.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(_score)
	_notes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_notes.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_notes.add_theme_constant_override("h_separation", 18)
	top.add_child(_notes)
	column.add_child(top)
	var middle: HBoxContainer = Ui.row(20)
	middle.size_flags_vertical = Control.SIZE_EXPAND_FILL
	middle.add_child(_make_list())
	board = PlanBoard.new(campaign)
	board.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	board.changed.connect(_on_changed)
	board.chosen_changed.connect(_show_chosen)
	middle.add_child(board)
	column.add_child(middle)
	column.add_child(_make_buttons())
	var panel: PanelContainer = Ui.panel(&"PanelContainer", column)
	add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.anchor_top = 0.42
	panel.offset_left = 30.0
	panel.offset_right = -30.0
	panel.offset_bottom = -26.0
	_on_changed()
	_show_chosen()
	UiOverlay.focus(board)


func music() -> StringName:
	return &"music_menu"


func allows_notebook() -> bool:
	return true


func _exit_tree() -> void:
	_stop_preview()


func _process(delta: float) -> void:
	if _preview == null:
		return
	for shot: ShowRun.Shot in _preview.step(delta):
		_send(shot)
	board.play_head = _preview.time
	if _preview.time > _preview_until or _preview.is_over():
		_stop_preview()


func _make_list() -> Control:
	for index: int in campaign.recipes.size():
		var recipe: Recipe = campaign.recipes[index]
		var button: Button = Ui.button("", _choose.bind(index), &"SmallButton")
		button.toggle_mode = true
		button.custom_minimum_size = Vector2(330.0, 62.0)
		var row: HBoxContainer = Ui.row(12)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 5)
		row.add_child(BloomPicture.new(recipe.bloom(), 52.0))
		var title: Label = Ui.label(recipe.name_key(), &"DimLabel")
		title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(title)
		button.add_child(row)
		_list.add_child(button)
		_choices.append(button)
		_titles.append(title)
	var list: ScrollContainer = Ui.scroll(_list)
	list.custom_minimum_size = Vector2(350.0, 0.0)
	return list


func _make_buttons() -> Control:
	var row: HBoxContainer = Ui.row(14)
	var hints: HintBar = HintBar.new()
	hints.set_hints(
		[&"use", &"erase", &"star_next", &"advance"],
		["HINT_PLACE", "HINT_ERASE", "HINT_SHELL", "HINT_PREVIEW"]
	)
	hints.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(hints)
	_preview_button = Ui.button("PLAN_PREVIEW", _toggle_preview, &"SmallButton")
	row.add_child(_preview_button)
	row.add_child(Ui.button("PLAN_CLEAR", board.clear, &"SmallButton"))
	_start_buttons = [
		Ui.button("PLAN_WATCH", _start.bind(false), &"SmallButton"),
		Ui.button("PLAN_FIRE", _start.bind(true), &"PrimaryButton"),
	]
	for button: Button in _start_buttons:
		row.add_child(button)
	return row


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"advance"):
		get_viewport().set_input_as_handled()
		_toggle_preview()


func _choose(index: int) -> void:
	board.choose(index)
	UiOverlay.focus(board)


func _show_chosen() -> void:
	for index: int in _choices.size():
		var is_chosen: bool = index == board.chosen
		_choices[index].set_pressed_no_signal(is_chosen)
		var ink: Color = Palette.ACCENT_TEXT if is_chosen else Palette.TEXT
		_titles[index].add_theme_color_override("font_color", ink)
		var shade: float = 0.0 if is_chosen else 0.55
		_titles[index].add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, shade))


func _on_changed() -> void:
	_stop_preview()
	var excitement: Excitement = Excitement.of(campaign.programme, campaign.recipes)
	board.show_excitement(excitement)
	var empty: bool = campaign.programme.cues.is_empty()
	_score.text = "" if empty else tr("PLAN_SCORE") % excitement.score
	for button: Button in _start_buttons:
		button.disabled = empty
	_preview_button.disabled = empty
	Ui.clear(_notes)
	for rule: int in Excitement.RULE_KEYS.size():
		var count: int = excitement.count(rule)
		if count > 0:
			var text: String = "%s x%d" % [tr(Excitement.RULE_KEYS[rule]), count]
			var label: Label = Ui.plain(text, &"DimLabel")
			label.add_theme_color_override("font_color", PlanBoard.rule_colour(rule))
			_notes.add_child(label)


func _toggle_preview() -> void:
	if _preview != null:
		_stop_preview()
		return
	if campaign.programme.cues.is_empty():
		return
	_preview = ShowRun.new(campaign.programme, campaign.recipes, false)
	_preview.start_at(board.time - PREVIEW_AHEAD)
	_preview_until = campaign.programme.seconds + ShowRun.TAIL
	_preview_button.text = "PLAN_STOP"


func _stop_preview() -> void:
	if _preview == null:
		return
	_preview = null
	board.play_head = -1.0
	world.bay.sky.clear()
	world.sound.silence()
	_preview_button.text = "PLAN_PREVIEW"


func _send(shot: ShowRun.Shot) -> void:
	var recipe: Recipe = campaign.recipes[shot.cue.recipe]
	world.launch(recipe.bloom(), Bay.mortar(shot.cue.mortar, campaign.programme.mortars))


func _start(by_hand: bool) -> void:
	_stop_preview()
	campaign.by_hand = by_hand
	campaign.go_on()
