class_name BenchHud
extends Control
## Everything around the bench: the wish on a slip, the steps, what the hand holds, and the
## buttons that move the work on.

signal test_requested
signal deliver_requested
signal store_requested

var _campaign: Campaign
var _view: BenchView
var _steps: HBoxContainer = Ui.row(8)
var _help: Label = Ui.label("", &"", true)
var _hints: HintBar = HintBar.new()
var _panel: BenchPanel
var _cursor: BenchCursor
var _undo: Button
var _redo: Button
var _back: Button
var _next: Button
var _other: Button
var _turn: Button
var _ready_card: ReadyCard


func _init(campaign: Campaign, view: BenchView) -> void:
	name = "BenchHud"
	_campaign = campaign
	_view = view
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_cursor = BenchCursor.new(_view)
	add_child(_cursor)
	Ui.place(self, _make_wish(), Ui.START, Ui.START, 26)
	Ui.place(self, _make_top(), Ui.MIDDLE, Ui.START, 26)
	_panel = BenchPanel.new(_view)
	Ui.place(self, _panel, Ui.END, Ui.START, 26)
	_ready_card = ReadyCard.new(_campaign)
	_ready_card.test_requested.connect(test_requested.emit)
	_ready_card.deliver_requested.connect(deliver_requested.emit)
	Ui.place(self, _ready_card, Ui.END, Ui.MIDDLE, 60)
	_add_bottom()
	_campaign.bench.changed.connect(refresh)
	_view.hand_changed.connect(_show_help)
	refresh()


## Other keys of the bench that are not the hand itself.
func handle(event: InputEvent) -> bool:
	if event.is_action_pressed(&"undo", true):
		_on_undo()
	elif event.is_action_pressed(&"redo", true):
		_on_redo()
	elif event.is_action_pressed(&"store"):
		store_requested.emit()
	elif event.is_action_pressed(&"tool_next") and _campaign.bench.step == BenchState.Step.CLOSE:
		_on_turn()
	elif event.is_action_pressed(&"advance"):
		_on_next()
	elif event.is_action_pressed(&"ui_cancel") and not event is InputEventKey:
		_on_back()
	elif _campaign.bench.step == BenchState.Step.STARS:
		return _panel.handle(event)
	else:
		return false
	return true


func refresh() -> void:
	var bench: BenchState = _campaign.bench
	var is_ready: bool = bench.step == BenchState.Step.READY
	_panel.visible = bench.step == BenchState.Step.STARS
	_cursor.visible = not is_ready
	_ready_card.set_open(is_ready)
	_undo.disabled = not bench.can_undo()
	_redo.disabled = not bench.can_redo()
	var is_first: bool = bench.old_stars > 0 and bench.step == BenchState.Step.STARS
	_back.disabled = bench.step == BenchState.Step.CASING or is_first
	_next.disabled = not bench.can_advance()
	_next.visible = not is_ready and bench.step != BenchState.Step.CLOSE
	_other.visible = bench.step == BenchState.Step.CLOSE
	_turn.visible = _other.visible and bench.has_plate() and bench.old_stars == 0
	_other.text = "BENCH_OTHER_HALF" if bench.design.mirrored else "BENCH_USE_MIRROR"
	_show_help()
	_show_steps(bench.step)
	_show_hints(bench.step)


## What the sky showed in the last test.
func show_flight(traits: BloomTraits) -> void:
	_ready_card.show_flight(traits)


func _make_wish() -> Control:
	var wish: Wish = _campaign.wish()
	var column: VBoxContainer = Ui.column(2)
	column.add_child(Ui.label(VisitStage.person_key(wish.person), &"InkDimLabel"))
	var ask: Label = Ui.label(wish.text_key("ASK"), &"InkHandLabel", true)
	ask.add_theme_font_size_override("font_size", 32)
	ask.custom_minimum_size = Vector2(390.0, 0.0)
	column.add_child(ask)
	if wish.photo != null:
		column.add_child(PhotoCard.new(wish.photo, 210.0))
	return Ui.panel(&"SlipPanel", column)


func _make_top() -> Control:
	var column: VBoxContainer = Ui.column(4)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_steps.alignment = BoxContainer.ALIGNMENT_CENTER
	_help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_help.custom_minimum_size = Vector2(820.0, 0.0)
	column.add_child(_steps)
	column.add_child(_help)
	return Ui.panel(&"HudPanel", column)


func _add_bottom() -> void:
	_undo = _quiet_button("BENCH_UNDO", _on_undo)
	_redo = _quiet_button("BENCH_REDO", _on_redo)
	_back = _quiet_button("BENCH_BACK", _on_back)
	_other = _quiet_button("BENCH_OTHER_HALF", _on_other)
	_turn = _quiet_button("BENCH_TURN_PLATE", _on_turn)
	_next = _quiet_button("BENCH_NEXT", _on_next, &"PrimaryButton")
	var row: HBoxContainer = Ui.row(12)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for button: Button in [_undo, _redo, _quiet_button("BENCH_STORE", store_requested.emit)]:
		row.add_child(button)
	var space: Control = Control.new()
	space.mouse_filter = Control.MOUSE_FILTER_IGNORE
	space.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(space)
	for button: Button in [_back, _turn, _other, _next]:
		row.add_child(button)
	var column: VBoxContainer = Ui.column(14)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var strip: PanelContainer = Ui.panel(&"HudPanel", _hints)
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	strip.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	column.add_child(strip)
	column.add_child(row)
	Ui.place(self, column, Ui.FILL, Ui.END, 26)


## The hand owns the arrow keys on the bench, so these buttons take no focus. Each has its
## own key instead.
func _quiet_button(
	text: String, action: Callable, variation: StringName = &"SmallButton"
) -> Button:
	var button: Button = Ui.button(text, action, variation)
	button.focus_mode = Control.FOCUS_NONE
	return button


## Every tool has its own line.
func _show_help() -> void:
	_help.text = _view.current().help_key()


func _show_steps(current: BenchState.Step) -> void:
	Ui.clear(_steps)
	for step: int in BenchState.STEP_KEYS.size():
		var variation: StringName = &"DimLabel"
		if step == current:
			variation = &"AccentLabel"
		_steps.add_child(Ui.label(BenchState.STEP_KEYS[step], variation))
		if step + 1 < BenchState.STEP_KEYS.size():
			_steps.add_child(Ui.plain("-", &"DimLabel"))


func _show_hints(step: BenchState.Step) -> void:
	var actions: Array[StringName] = [&"use"]
	var labels: Array[String] = ["HINT_%s" % BenchState.STEP_KEYS[step]]
	if step == BenchState.Step.STARS:
		actions = [&"use", &"erase", &"star_next", &"layer_next", &"symmetry_next", &"tool_next"]
		labels = ["HINT_LAY", "HINT_ERASE", "HINT_STAR", "HINT_LAYER", "HINT_FOLDS", "HINT_TOOL"]
	elif step == BenchState.Step.READY:
		actions = [&"ui_accept", &"notebook"]
		labels = ["HINT_SELECT", "HINT_BOOK"]
	else:
		if step == BenchState.Step.CLOSE and _campaign.bench.has_plate():
			actions.append(&"tool_next")
			labels.append("BENCH_TURN_PLATE")
		actions.append(&"notebook")
		labels.append("HINT_BOOK")
	if step not in [BenchState.Step.READY, BenchState.Step.CLOSE]:
		actions.append(&"advance")
		labels.append("BENCH_NEXT")
	_hints.set_hints(actions, labels)


func _on_undo() -> void:
	if _campaign.bench.undo():
		Audio.play_sfx(&"star_pick", 0.05)


func _on_redo() -> void:
	if _campaign.bench.redo():
		Audio.play_sfx(&"star_lay", 0.05)


func _on_back() -> void:
	if _campaign.bench.back():
		Audio.play_sfx(&"wood_tap", 0.05)


func _on_next() -> void:
	if _campaign.bench.step == BenchState.Step.CLOSE:
		_on_other()
	elif _campaign.bench.advance():
		Audio.play_sfx(&"wood_tap", 0.05)
	elif _campaign.bench.step != BenchState.Step.READY:
		Audio.play_ui(&"ui_error")


func _on_other() -> void:
	if _campaign.bench.design.mirrored:
		_campaign.bench.open_other_half()
	else:
		_campaign.bench.use_mirror()


func _on_turn() -> void:
	if _campaign.bench.turn_plate():
		Audio.play_sfx(&"page", 0.1)
