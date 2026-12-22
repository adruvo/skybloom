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

var board: PlanBoard
var cards: PlanCards

var _sky: Control = Control.new()
var _letter_text: Label
var _score: Label = Ui.plain("", &"InkNameLabel")
var _notes: HFlowContainer = HFlowContainer.new()
var _start_buttons: Array[Button] = []
var _name: Label = Ui.plain("", &"InkDimLabel")
var _preview: ShowRun
var _preview_until: float = 0.0
var _preview_button: Button
var _volley_button: Button
var _stock: Label = Ui.plain("", &"InkDimLabel")


func _begin() -> void:
	world.send_home()
	world.travel(Shows.place(campaign.show_id()))
	world.gather_crowd(4)
	world.go("pier")
	add_status()
	add_child(_sky)
	_sky.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_add_letter()
	var column: VBoxContainer = Ui.column(14)
	column.add_child(_make_top())
	var middle: HBoxContainer = Ui.row(20)
	middle.size_flags_vertical = Control.SIZE_EXPAND_FILL
	middle.add_child(_make_cards())
	board = PlanBoard.new(campaign)
	board.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	board.changed.connect(_on_changed)
	board.chosen_changed.connect(_show_chosen)
	middle.add_child(board)
	column.add_child(middle)
	column.add_child(_make_buttons())
	var cork: CorkBoard = CorkBoard.new(column)
	add_child(cork)
	cork.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cork.anchor_top = BOARD_TOP
	# With a big interface the board needs more room: it takes it from the sky.
	cork.grow_vertical = Control.GROW_DIRECTION_BEGIN
	cork.resized.connect(_share_the_sky.bind(cork))
	cork.offset_left = 24.0
	cork.offset_right = -24.0
	cork.offset_bottom = -20.0
	_on_changed()
	_show_chosen()
	UiOverlay.focus(board)


## The board grows with the interface. What is left above it may have no room for the whole
## letter; its text is in the notebook too.
func _share_the_sky(cork: Control) -> void:
	_sky.anchor_bottom = 0.0
	_sky.offset_bottom = cork.position.y
	var font: Font = _letter_text.get_theme_font("font")
	var lines: Vector2 = font.get_multiline_string_size(
		tr(_letter_text.text), HORIZONTAL_ALIGNMENT_LEFT, LETTER_WIDE, LETTER_TEXT
	)
	_letter_text.visible = _sky.offset_bottom > LETTER_ROOM + lines.y


## What this night is and from where it is fired.
func _add_letter() -> void:
	var words: VBoxContainer = Ui.column(4)
	var show: String = campaign.show_id()
	words.add_child(Ui.label(Shows.text_key(show, "TITLE"), &"InkNameLabel"))
	_letter_text = Ui.label(Shows.text_key(show, "TEXT"), &"InkHandLabel", true)
	_letter_text.add_theme_font_size_override("font_size", LETTER_TEXT)
	_letter_text.custom_minimum_size = Vector2(LETTER_WIDE, 0.0)
	words.add_child(_letter_text)
	Ui.place(_sky, Ui.panel(&"SlipPanel", words), Ui.START, Ui.START, 24)


func _make_top() -> Control:
	var top: HBoxContainer = Ui.row(20)
	top.add_child(Ui.label("PLAN_TITLE", &"InkNameLabel"))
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
	column.add_child(cards)
	_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	column.add_child(Ui.panel(&"SlipPanel", _name))
	return column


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


func _make_buttons() -> Control:
	var row: HBoxContainer = Ui.row(14)
	row.alignment = BoxContainer.ALIGNMENT_END
	var hints: HintBar = HintBar.new()
	hints.set_hints(
		[&"use", &"erase", &"star_next", &"symmetry_next"],
		["HINT_PLACE", "HINT_ERASE", "HINT_SHELL", "HINT_VOLLEY"]
	)
	Ui.place(_sky, hints, Ui.START, Ui.END, 24)
	_volley_button = Ui.button("", _on_volley, &"PaperButton")
	row.add_child(_volley_button)
	_preview_button = Ui.button("PLAN_PREVIEW", _toggle_preview, &"PaperButton")
	row.add_child(_preview_button)
	row.add_child(Ui.button("PLAN_CLEAR", board.clear, &"PaperButton"))
	if Shows.is_optional(campaign.show_id()):
		row.add_child(Ui.button("PLAN_SKIP", _skip, &"PaperButton"))
	_start_buttons = [
		Ui.button("PLAN_WATCH", _start.bind(false), &"PaperButton"),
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


func _skip() -> void:
	_stop_preview()
	campaign.skip_show()


func _on_volley() -> void:
	board.step_volley(1)
	UiOverlay.focus(board)


func _show_chosen() -> void:
	_volley_button.text = tr("PLAN_VOLLEY") % board.volley
	cards.chosen = board.chosen
	_name.text = tr(campaign.show_recipes()[board.chosen].name_key())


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
	_preview.start_at(board.time)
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
	var bloom: Bloom = campaign.show_recipes()[shot.cue.recipe].bloom()
	world.launch_volley(bloom, shot.cue.mortar, campaign.programme.mortars, shot.cue.volley)


func _start(by_hand: bool) -> void:
	_stop_preview()
	campaign.by_hand = by_hand
	campaign.go_on()
