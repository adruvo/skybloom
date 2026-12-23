class_name BenchHud
extends Control
## Everything around the bench that is not lying on it: the wish on a slip, the step, one hint
## at a time, what the slate says in words, and the buttons that move the work on.

signal test_requested
signal deliver_requested
signal store_requested

var _campaign: Campaign
var _view: BenchView
var _trail: StepTrail
var _hint: BenchHint
var _cursor: BenchCursor
var _back: Button
var _undo: Button
var _redo: Button
var _next: Button
var _other: Button
var _turn: Button
var _ready_card: ReadyCard
var _was_asked: bool = false
var _filter: StarFilter


func _init(campaign: Campaign, view: BenchView) -> void:
	name = "BenchHud"
	_campaign = campaign
	_view = view
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_cursor = BenchCursor.new(_view)
	add_child(_cursor)
	Ui.place(self, WishSlip.new(_campaign.wish(), _view), Ui.START, Ui.START, 26)
	_trail = StepTrail.new(_campaign.bench)
	_ready_card = ReadyCard.new(_campaign, _trail)
	_ready_card.test_requested.connect(test_requested.emit)
	_ready_card.deliver_requested.connect(deliver_requested.emit)
	Ui.place(self, _ready_card, Ui.END, Ui.START, 26)
	_add_bottom()
	_campaign.bench.changed.connect(refresh)
	refresh()


## Other keys of the bench that are not the hand itself.
func handle(event: InputEvent) -> bool:
	if event.is_action_pressed(&"undo", true):
		_on_undo()
	elif event.is_action_pressed(&"redo", true):
		_on_redo()
	elif event.is_action_pressed(&"erase") and _is_at_start():
		_on_put_back()
	elif event.is_action_pressed(&"store") and not _campaign.is_open_bay():
		store_requested.emit()
	elif event.is_action_pressed(&"tool_next") and _campaign.bench.step == BenchState.Step.CLOSE:
		_on_turn()
	elif event.is_action_pressed(&"advance"):
		_on_next()
	elif event.is_action_pressed(&"ui_cancel") and not event is InputEventKey:
		_on_back()
	elif _campaign.bench.step == BenchState.Step.STARS:
		return _view.choose_by_key(event)
	else:
		return false
	return true


func refresh() -> void:
	var bench: BenchState = _campaign.bench
	var is_ready: bool = bench.step == BenchState.Step.READY
	_cursor.visible = not is_ready
	_ready_card.set_open(is_ready)
	_back.visible = _campaign.can_put_back()
	_undo.visible = bench.history.can_undo()
	_redo.visible = bench.history.can_redo()
	_next.disabled = not bench.can_advance()
	_next.visible = not is_ready and (bench.step != BenchState.Step.CLOSE or _is_correcting())
	_other.visible = bench.step == BenchState.Step.CLOSE
	_turn.visible = _other.visible and bench.design.has_plate() and bench.old_stars == 0
	_other.text = "BENCH_OTHER_HALF" if bench.design.mirrored else "BENCH_USE_MIRROR"
	_next.text = "BENCH_DONE" if _is_correcting() else "BENCH_NEXT"
	_filter.refresh()
	_trail.refresh()
	_hint.refresh()


## A slip from the nail lies on the bench and nothing has been done for it yet.
func _is_at_start() -> bool:
	return _campaign.can_put_back() and _campaign.bench.step == BenchState.Step.CASING


## What the sky showed in the last test.
func show_flight(traits: BloomTraits) -> void:
	_ready_card.show_flight(traits)


## The way of the shell with the hint above it in the middle, undo on the left, what comes
## next on the right.
func _add_bottom() -> void:
	var leave: String = "BAY_BACK" if _campaign.is_open_bay() else "NAIL_BACK"
	_back = _quiet_button(leave, _on_put_back)
	_undo = _quiet_button("BENCH_UNDO", _on_undo)
	_redo = _quiet_button("BENCH_REDO", _on_redo)
	_other = _quiet_button("BENCH_OTHER_HALF", _on_other)
	_turn = _quiet_button("BENCH_TURN_PLATE", _on_turn)
	_next = _quiet_button("BENCH_NEXT", _on_next, &"PrimaryButton")
	_hint = BenchHint.new(_campaign, _view)
	_hint.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_trail.size_flags_vertical = Control.SIZE_SHRINK_END
	var row: HBoxContainer = Ui.row(12)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var left: VBoxContainer = Ui.column(10)
	left.mouse_filter = Control.MOUSE_FILTER_IGNORE
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.size_flags_vertical = Control.SIZE_SHRINK_END
	_filter = StarFilter.new(_view)
	left.add_child(_filter)
	left.add_child(_corner([_back, _undo, _redo]))
	row.add_child(left)
	row.add_child(_trail)
	var right: VBoxContainer = Ui.column(10)
	right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.size_flags_vertical = Control.SIZE_SHRINK_END
	for button: Button in [_turn, _other, _next]:
		button.size_flags_horizontal = Control.SIZE_SHRINK_END
		right.add_child(button)
	row.add_child(right)
	var column: VBoxContainer = Ui.column(12)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(_hint)
	column.add_child(row)
	Ui.place(self, column, Ui.FILL, Ui.END, 26)


## Both corners take the same width, so the hint stays in the middle.
func _corner(buttons: Array[Button]) -> HBoxContainer:
	var corner: HBoxContainer = Ui.row(10)
	corner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	corner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	corner.size_flags_vertical = Control.SIZE_SHRINK_END
	for button: Button in buttons:
		corner.add_child(button)
	return corner


## The hand owns the arrow keys on the bench, so these buttons take no focus. Each has its
## own key instead.
func _quiet_button(
	text: String, action: Callable, variation: StringName = &"SmallButton"
) -> Button:
	var button: Button = Ui.button(text, action, variation)
	button.focus_mode = Control.FOCUS_NONE
	return button


func _on_put_back() -> void:
	_campaign.put_back()


func _on_undo() -> void:
	if _campaign.bench.undo():
		Audio.play_sfx(&"star_pick", 0.05)


func _on_redo() -> void:
	if _campaign.bench.redo():
		Audio.play_lay(0)


func _on_back() -> void:
	if _campaign.bench.go_to((_campaign.bench.step - 1) as BenchState.Step):
		Audio.play_sfx(&"wood_tap", 0.05)


func _on_next() -> void:
	if _campaign.bench.step == BenchState.Step.CLOSE and not _is_correcting():
		_on_other()
	elif _is_bare() and not _was_asked:
		_was_asked = true
		Audio.play_ui(&"ui_error")
		Events.toast_requested.emit("WRAP_NONE")
	elif _advance():
		Audio.play_sfx(&"wood_tap", 0.05)
	elif _campaign.bench.step != BenchState.Step.READY:
		Audio.play_ui(&"ui_error")


## Without a strip of paper the shell bursts early on one side. That is allowed, but once
## somebody asks whether it was meant.
func _is_bare() -> bool:
	return _campaign.bench.step == BenchState.Step.WRAP and _campaign.bench.design.wraps == 0


func _advance() -> bool:
	if _campaign.bench.step == BenchState.Step.CASING:
		_view.coach.did(BenchCoach.Lesson.CASING)
	if _is_correcting():
		return _campaign.bench.go_to(BenchState.Step.READY)
	return _campaign.bench.advance()


## The shell was finished before and only something about it is being changed.
func _is_correcting() -> bool:
	var bench: BenchState = _campaign.bench
	return bench.reached == BenchState.Step.READY and bench.can_go_to(BenchState.Step.READY)


func _on_other() -> void:
	if _campaign.bench.design.mirrored:
		_campaign.bench.open_other_half()
	else:
		_campaign.bench.use_mirror()


func _on_turn() -> void:
	if _campaign.bench.turn_plate():
		Audio.play_sfx(&"page", 0.1)
