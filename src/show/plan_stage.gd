class_name PlanStage
extends Stage
## Compose the programme: shells on a line of time under the real sky, with the town's
## excitement drawn above it. Any passage can be tried out at once.

const CARDS_WIDE: float = 470.0
## The board hangs below this share of the screen, over it is the sky.
const BOARD_TOP: float = 0.38
## Beside the letter hangs the status, also when the biggest interface leaves little width.
const LETTER_WIDE: float = 540.0
const LETTER_TEXT: int = 30
## Height above the board for the title of the letter, its edges and the hints below it.
const LETTER_ROOM: float = 170.0
const EDGE: int = 24
## The portrait moves closer to the edge when the board leaves this little.
const TIGHT: float = 230.0
const TIGHT_EDGE: int = 10
## With less height than this over the board only the hints stay there.
const LETTER_LEAST: float = 170.0
## A narrower screen needs the width for what the town says, not for a title.
const ROOMY: float = 1500.0

var board: PlanBoard
var cards: PlanCards

var _shells: int = 0
var _sky: Control = Control.new()
var _letter: PanelContainer
var _letter_text: Label
var _title: Label = Ui.label("PLAN_TITLE", &"InkNameLabel")
var _score: Label = Ui.plain("", &"InkNameLabel")
var _notes: HFlowContainer = HFlowContainer.new()
var _start_buttons: Array[Button] = []
var _portrait: ShellPortrait = ShellPortrait.new()
var _portrait_frame: MarginContainer
var _hints: HintBar = HintBar.new()
var _page: Label = Ui.plain("", &"CorkLabel")
var _pager: HBoxContainer = Ui.row(8)
var _cork: CorkBoard
## In front of the sky while a passage is tried out: the board is folded away.
var _trial: Control
var _preview: ShowRun
var _preview_button: Button
var _volley_button: Button
var _passage_button: Button
var _stock: Label = Ui.plain("", &"InkDimLabel")


func _begin() -> void:
	world.send_home()
	world.travel(campaign.show_place())
	world.gather_crowd(4)
	world.go("pier")
	add_child(_sky)
	_sky.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_add_letter()
	_portrait_frame = Ui.place(_sky, _portrait, Ui.END, Ui.END, EDGE)
	var column: VBoxContainer = Ui.column(14)
	column.add_child(_make_top())
	var middle: HBoxContainer = Ui.row(20)
	middle.size_flags_vertical = Control.SIZE_EXPAND_FILL
	middle.add_child(_make_cards())
	board = PlanBoard.new(campaign)
	board.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	board.changed.connect(_on_changed)
	board.chosen_changed.connect(_show_chosen)
	board.walk_wanted.connect(cards.walk)
	board.pointed.connect(_fade_cards)
	board.passage_changed.connect(_show_passage)
	middle.add_child(board)
	column.add_child(middle)
	column.add_child(_make_buttons())
	_cork = CorkBoard.new(column)
	add_child(_cork)
	_cork.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_cork.anchor_top = BOARD_TOP
	# With a big interface the board needs more room: it takes it from the sky.
	_cork.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_cork.resized.connect(_share_the_sky.bind(_cork))
	_cork.offset_left = 24.0
	_cork.offset_right = -24.0
	_cork.offset_bottom = -20.0
	_shells = campaign.show_recipes().size()
	_on_changed()
	_show_chosen()
	_fade_cards()
	UiOverlay.focus(board)


## The board grows with the interface. What is left above it may have no room for the whole
## letter; its text is in the notebook too.
func _share_the_sky(cork: Control) -> void:
	var is_roomy: bool = size.x >= ROOMY
	_title.visible = is_roomy
	_start_buttons[0].theme_type_variation = &"PaperButton" if is_roomy else &"PaperSmallButton"
	_sky.anchor_bottom = 0.0
	_sky.offset_bottom = cork.position.y
	var font: Font = _letter_text.get_theme_font("font")
	var lines: Vector2 = font.get_multiline_string_size(
		tr(_letter_text.text), HORIZONTAL_ALIGNMENT_LEFT, LETTER_WIDE, LETTER_TEXT
	)
	_letter_text.visible = _sky.offset_bottom > LETTER_ROOM + lines.y
	_letter.visible = _sky.offset_bottom > LETTER_LEAST
	var edge: int = EDGE if _sky.offset_bottom > TIGHT else TIGHT_EDGE
	for side: String in ["margin_top", "margin_bottom"]:
		_portrait_frame.add_theme_constant_override(side, edge)
	_portrait.fit(_sky.offset_bottom - float(edge) * 2.0)
	_show_hints()


## The button for a passage says the same as its hint, so that one goes when the row is too long.
func _show_hints() -> void:
	var actions: Array[StringName] = [&"use", &"erase", &"star_next", &"symmetry_next"]
	var words: Array[String] = ["HINT_PLACE", "HINT_ERASE", "HINT_SHELL", "HINT_VOLLEY"]
	var all_actions: Array[StringName] = actions.duplicate()
	var all_words: Array[String] = words.duplicate()
	all_actions.append(&"tool_next")
	all_words.append("HINT_PASSAGE")
	_hints.set_hints(all_actions, all_words)
	var room: float = size.x - _portrait.get_combined_minimum_size().x - float(EDGE) * 3.0
	if _hints.get_combined_minimum_size().x > room:
		_hints.set_hints(actions, words)


func _on_device_changed(_device: int) -> void:
	_show_hints()


## What this night is and from where it is fired.
func _add_letter() -> void:
	var show: String = campaign.show_id()
	var words: VBoxContainer = Ui.column(4)
	words.add_child(Ui.label(Shows.text_key(show, "TITLE"), &"InkNameLabel"))
	_letter_text = Ui.label(Shows.text_key(show, "TEXT"), &"InkHandLabel", true)
	_letter_text.add_theme_font_size_override("font_size", LETTER_TEXT)
	_letter_text.custom_minimum_size = Vector2(LETTER_WIDE, 0.0)
	words.add_child(_letter_text)
	_letter = Ui.panel(&"SlipPanel", words)
	Ui.place(_sky, _letter, Ui.START, Ui.START, 24)


func _make_top() -> Control:
	var top: HBoxContainer = Ui.row(20)
	top.add_child(_title)
	top.add_child(_score)
	_notes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_notes.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_notes.add_theme_constant_override("h_separation", 18)
	top.add_child(_notes)
	top.add_child(_stock)
	return Ui.panel(&"SlipPanel", top)


func _make_cards() -> Control:
	var column: VBoxContainer = Ui.column(8)
	column.custom_minimum_size = Vector2(CARDS_WIDE, 0.0)
	cards = PlanCards.new(campaign.show_recipes())
	cards.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cards.picked.connect(_choose)
	cards.looked_at.connect(_look_at)
	cards.draw.connect(_show_page)
	var filter: ShellFilter = ShellFilter.new(campaign.show_recipes())
	filter.filtered.connect(cards.filter)
	column.add_child(filter)
	column.add_child(cards)
	_pager.alignment = BoxContainer.ALIGNMENT_CENTER
	_pager.add_child(Ui.button("<", cards.turn_page.bind(-1), &"PaperSmallButton"))
	_pager.add_child(_page)
	_pager.add_child(Ui.button(">", cards.turn_page.bind(1), &"PaperSmallButton"))
	column.add_child(_pager)
	return column


func _show_page() -> void:
	_pager.visible = cards.pages() > 1
	_page.text = "%d / %d" % [cards.page() + 1, cards.pages()]


func _look_at(index: int) -> void:
	_portrait.show_recipe(campaign.show_recipes()[board.chosen if index < 0 else index])


func music() -> StringName:
	return &"music_menu"


func allows_notebook() -> bool:
	return not campaign.is_open_bay()


func _exit_tree() -> void:
	_clear_preview()


func _process(delta: float) -> void:
	if _preview == null:
		return
	for shot: ShowRun.Shot in _preview.step(delta):
		_send(shot)
	board.play_head = _preview.time
	if _preview.is_over():
		_stop_preview()


func _make_buttons() -> Control:
	var row: HFlowContainer = HFlowContainer.new()
	row.alignment = FlowContainer.ALIGNMENT_END
	row.add_theme_constant_override("h_separation", 12)
	row.add_theme_constant_override("v_separation", 8)
	_hints.mouse = {&"symmetry_next": MOUSE_BUTTON_WHEEL_UP}
	Ui.place(_sky, _hints, Ui.START, Ui.END, EDGE)
	Events.input_device_changed.connect(_on_device_changed)
	_volley_button = Ui.button("", _on_volley, &"PaperSmallButton")
	row.add_child(_volley_button)
	_passage_button = Ui.button("PLAN_PASSAGE", _on_passage, &"PaperSmallButton")
	row.add_child(_passage_button)
	_preview_button = Ui.button("PLAN_PREVIEW", _toggle_preview, &"PaperSmallButton")
	row.add_child(_preview_button)
	row.add_child(Ui.button("PLAN_CLEAR", board.clear, &"PaperSmallButton"))
	if campaign.can_skip_show():
		var leave: String = "BAY_BACK" if campaign.is_open_bay() else "PLAN_SKIP"
		row.add_child(Ui.button(leave, _skip, &"PaperSmallButton"))
	_start_buttons = [
		Ui.button("PLAN_WATCH", _start.bind(false), &"PaperButton"),
		Ui.button("PLAN_FIRE", _start.bind(true), &"PrimaryButton"),
	]
	for button: Button in _start_buttons:
		row.add_child(button)
	for tool: Control in row.get_children():
		tool.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return row


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"advance"):
		get_viewport().set_input_as_handled()
		_toggle_preview()


func _choose(index: int) -> void:
	board.choose(index)


func _skip() -> void:
	_stop_preview()
	campaign.skip_show()


func _on_volley() -> void:
	board.step_volley(1)
	UiOverlay.focus(board)


func _on_passage() -> void:
	board.ask_for_passage()
	UiOverlay.focus(board)


## The button says what it does next.
func _show_passage() -> void:
	_passage_button.text = "PLAN_PASSAGE"
	if board.mark >= 0.0:
		_passage_button.text = "PLAN_PASSAGE_END"
	elif board.passage != null:
		_passage_button.text = "PLAN_PASSAGE_AWAY"


## Shells that this moment of the night does not take, before anybody tries.
func _fade_cards() -> void:
	var programme: ShowProgramme = campaign.programme
	var unwanted: PackedInt32Array = PackedInt32Array()
	for index: int in _shells:
		var is_spent: bool = programme.once and programme.uses(index) > 0
		if is_spent or not programme.may_open(index, board.time):
			unwanted.append(index)
	cards.fade(unwanted)


func _show_chosen() -> void:
	_volley_button.text = tr("PLAN_VOLLEY") % board.volley
	cards.chosen = board.chosen
	_portrait.show_recipe(campaign.show_recipes()[board.chosen])


func _on_changed() -> void:
	_stop_preview()
	var excitement: Excitement = Excitement.of(campaign.programme, campaign.show_recipes())
	board.show_excitement(excitement)
	var empty: bool = campaign.programme.cues.is_empty()
	_score.text = "" if empty else tr("PLAN_SCORE") % excitement.score
	for button: Button in _start_buttons:
		button.disabled = empty
	_preview_button.disabled = empty
	var programme: ShowProgramme = campaign.programme
	_stock.text = tr("PLAN_SHELLS") % [programme.shells(), programme.most_shells]
	Ui.clear(_notes)
	for rule: int in Excitement.RULE_KEYS.size():
		var count: int = excitement.count(rule)
		if count > 0:
			var text: String = "%s x%d" % [tr(Excitement.RULE_KEYS[rule]), count]
			var label: Label = Ui.plain(text, &"InkDimLabel")
			var ink: Color = Palette.INK_RED if PlanBoard.is_bad(rule) else Palette.TEAL_INK
			label.add_theme_color_override("font_color", ink)
			_notes.add_child(label)


func _toggle_preview() -> void:
	if _preview != null:
		_stop_preview()
		return
	if campaign.programme.cues.is_empty():
		return
	_preview = ShowRun.new(campaign.programme, campaign.show_recipes(), false)
	_preview.start_at(board.start)
	_fold(true)


## The board goes down and leaves the sky free, with the line of time at the bottom.
func _fold(down: bool) -> void:
	_cork.visible = not down
	_sky.visible = not down
	if _trial != null:
		_trial.queue_free()
		_trial = null
	if not down:
		UiOverlay.focus(board)
		return
	var excitement: Excitement = Excitement.of(campaign.programme, campaign.show_recipes())
	_trial = Control.new()
	_trial.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_trial)
	_trial.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_trial.add_child(FiringRail.new(_preview, campaign, excitement))
	var stop: Button = Ui.button("PLAN_STOP", _stop_preview, &"PaperButton")
	Ui.place(_trial, stop, Ui.END, Ui.END, 40)
	UiOverlay.focus(stop)


func _stop_preview() -> void:
	if _preview != null:
		_clear_preview()
		_fold(false)


func _clear_preview() -> void:
	if _preview == null:
		return
	_preview = null
	board.play_head = -1.0
	world.bay.sky.clear()
	world.sound.silence()


func _send(shot: ShowRun.Shot) -> void:
	var bloom: Bloom = campaign.show_recipes()[shot.cue.recipe].bloom()
	world.launch_volley(bloom, shot.cue.mortar, campaign.programme.mortars, shot.cue.volley)


func _start(by_hand: bool) -> void:
	_stop_preview()
	campaign.by_hand = by_hand
	campaign.go_on()
