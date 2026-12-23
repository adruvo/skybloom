class_name BayStage
extends Stage
## The bay after the story. A board with everything that was ever made, the theme of the week,
## and the sky next to it, where whatever is picked goes up at once.

const BOARD_SHARE: float = 0.46
const EDGE: float = 24.0
const THEME_WIDE: float = 520.0
const VERDICT_SECONDS: float = 9.0

var box: ShellBox
var shelf: NightShelf

var _bay: OpenBay
var _page: Control
var _column: VBoxContainer
var _tabs: Array[Button] = []
## Slips of paper in the corner under the sky: what was just made, and the theme.
var _corner: VBoxContainer = Ui.column(14)
var _slip_wide: float = THEME_WIDE


func _begin() -> void:
	_bay = campaign
	world.send_home()
	world.gather_crowd(3)
	world.travel(_bay.night.place)
	world.go("pier")
	_column = Ui.column(12)
	_column.add_child(_make_tabs())
	var cork: CorkBoard = CorkBoard.new(_column)
	add_child(cork)
	cork.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cork.anchor_right = BOARD_SHARE
	cork.offset_left = EDGE
	cork.offset_top = EDGE
	cork.offset_bottom = -EDGE
	cork.resized.connect(_make_room.bind(cork))
	_open_page(_bay.is_on_nights)
	_add_slip()
	if _bay.last_verdict != null and not _bay.recipes.is_empty():
		_show_new(_bay.recipes[-1])


## The board takes more than its share when the interface is big. The slips get what is left.
func _make_room(cork: Control) -> void:
	var paper: float = get_theme_stylebox(&"panel", &"SlipPanel").get_minimum_size().x
	var room: float = size.x - cork.get_rect().end.x - EDGE * 2.0 - paper
	_slip_wide = minf(room, THEME_WIDE)
	for slip: Node in _corner.get_children():
		(slip.get_child(0) as Control).custom_minimum_size.x = _slip_wide


func music() -> StringName:
	return &"music_menu"


func _make_tabs() -> Control:
	var row: HBoxContainer = Ui.row(10)
	_tabs = [
		Ui.button("BAY_SHELLS", _open_page.bind(false), &"PaperButton"),
		Ui.button("BAY_NIGHTS", _open_page.bind(true), &"PaperButton"),
	]
	for tab: Button in _tabs:
		tab.toggle_mode = true
		row.add_child(tab)
	var gap: Control = Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(gap)
	row.add_child(Ui.button("BAY_MAKE", _bay.make_shell.bind(null), &"PrimaryButton"))
	return row


func _open_page(nights: bool) -> void:
	var first: Callable
	var actions: HFlowContainer
	_bay.is_on_nights = nights
	_tabs[0].button_pressed = not nights
	_tabs[1].button_pressed = nights
	if _page != null:
		_column.remove_child(_page)
		_page.queue_free()
	if nights:
		shelf = NightShelf.new(_bay)
		shelf.watched.connect(_on_watch)
		shelf.night_changed.connect(_turn_to_night)
		shelf.changed.connect(_on_changed)
		_page = shelf
		first = shelf.focus_first
		actions = shelf.actions
	else:
		box = ShellBox.new(_bay)
		box.sent.connect(_send)
		box.changed.connect(_on_changed)
		_page = box
		first = box.focus_first
		actions = box.actions
	_column.add_child(_page)
	actions.add_child(Ui.button("BAY_PASTE", _on_paste, &"PaperSmallButton"))
	Audio.quiet_ui()
	first.call()


## The theme of the week. The upper half of the sky stays free for what goes up.
func _add_slip() -> void:
	var words: VBoxContainer = Ui.column(4)
	words.custom_minimum_size = Vector2(_slip_wide, 0.0)
	var wish: Wish = _bay.wish()
	words.add_child(Ui.label("BAY_THEME", &"InkDimLabel"))
	words.add_child(Ui.label(wish.text_key("SHELL"), &"InkNameLabel"))
	var says: String = "BAY_THEME_MET" if _bay.met.has(_bay.week) else wish.text_key("ASK")
	words.add_child(Ui.label(says, &"InkHandLabel", true))
	words.add_child(Ui.label(VisitStage.person_key(wish.person), &"InkDimLabel"))
	_corner.add_child(Ui.panel(&"SlipPanel", words))
	Ui.place(self, _corner, Ui.END, Ui.END, int(EDGE))


## A shell that has just been made goes up, with a word about the theme.
func _show_new(recipe: Recipe) -> void:
	var words: VBoxContainer = Ui.column(4)
	words.custom_minimum_size = Vector2(_slip_wide, 0.0)
	words.add_child(Ui.plain(tr("BAY_IN_THE_BOX") % tr(recipe.name_key()), &"InkHandLabel", true))
	match _bay.last_verdict.mood():
		Verdict.Mood.MOVED:
			words.add_child(Ui.label("BAY_MOVED", &"InkHandLabel", true))
		Verdict.Mood.HAPPY:
			words.add_child(Ui.label("BAY_NEAR", &"InkHandLabel", true))
	_bay.last_verdict = null
	var note: PanelContainer = Ui.panel(&"SlipPanel", words)
	_corner.add_child(note)
	_corner.move_child(note, 0)
	var wait: Tween = note.create_tween()
	wait.tween_interval(VERDICT_SECONDS)
	wait.tween_property(note, "modulate:a", 0.0, 0.6)
	wait.tween_callback(note.queue_free)
	_send(recipe)


func _send(recipe: Recipe) -> void:
	world.launch_beside(recipe.bloom(), BOARD_SHARE)


func _turn_to_night() -> void:
	world.travel(_bay.night.place)
	world.go("pier")
	world.bay.set_season(Season.snow(_bay), Season.ice(_bay), Season.green(_bay))


## Under the weather that it had.
func _on_watch(tape: ShowTape, evening: int) -> void:
	world.bay.set_season(Season.snow_on(evening), Season.ice_on(evening))
	var replay: Replay = Replay.new(world, tape)
	replay.closed.connect(_turn_to_night)
	overlay_wanted.emit(replay)


func _on_changed() -> void:
	_bay.touched.emit()
	_open_page(_bay.is_on_nights)


func _on_paste() -> void:
	take_code(Platform.clipboard.paste())


## What a friend has sent: a shell goes into the box and up, a show hangs with the others.
func take_code(text: String) -> void:
	var code: ShareCode = ShareCode.read(text)
	var says: String = ShareCode.PROBLEM_KEYS[code.problem]
	if code.shell != null:
		var got: Recipe = _bay.take_in(code.shell)
		says = "BAY_FULL"
		if got != null:
			says = tr("CODE_GOT_SHELL") % tr(got.name_key())
			_bay.is_on_nights = false
			_send(got)
	elif code.show != null:
		says = "BAY_FULL"
		if _bay.book.add(code.show):
			says = tr("CODE_GOT_NIGHT") % tr(code.show.name_key())
			_bay.is_on_nights = true
	else:
		Audio.play_ui(&"ui_error")
	Events.toast_requested.emit(says)
	if code.problem == ShareCode.Problem.NONE:
		Platform.note([Feats.POST_IN])
		_on_changed()


func _exit_tree() -> void:
	world.bay.sky.clear()
	world.sound.silence()
