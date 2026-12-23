class_name CreditsStage
extends Stage
## The end of the story: every shell that was made goes up once more, in the order in which
## they were made, with its name and the one it was for. The last ones come faster, then it is
## dark for a moment, and then the first of all flies again.

const FIRST_AT: float = 2.4
## Seconds from one shell to the next, and for the last ones.
const GAP: float = 1.9
const FAST_GAP: float = 0.75
const FAST: int = 12
## How long the sky stays empty before the last shell, and what follows after it.
const DARK: float = 4.5
const AFTER: float = 6.0
const MORTARS: int = 5
const SKY_MARGIN: int = 96

var _next: int = 0
var _until: float = FIRST_AT
var _title: Label = Ui.label("", &"HeaderLabel")
var _person: Label = Ui.label("", &"DimLabel")
var _words: VBoxContainer = Ui.column(2)
var _hints: HintBar = HintBar.new()


func _begin() -> void:
	world.send_home()
	world.travel(Shows.Place.PIER)
	world.gather_crowd(World.CROWD.size())
	world.crowd_feels(Verdict.Mood.MOVED)
	world.go("tip")
	_words.add_child(_title)
	_words.add_child(_person)
	Ui.place(self, _words, Ui.START, Ui.END, 60)
	_hints.set_hints([&"advance"], ["HINT_SKIP"])
	# The names below may be as long as the screen is wide.
	Ui.place(self, _hints, Ui.END, Ui.START, 26)


func music() -> StringName:
	return &"music_menu"


func _process(delta: float) -> void:
	if _next > campaign.recipes.size() + 1:
		return
	_until -= delta
	if _until > 0.0:
		return
	if _next < campaign.recipes.size():
		_send(campaign.recipes[_next])
		_until = _gap_after(_next)
	elif _next == campaign.recipes.size():
		_send(campaign.recipes[0])
		_until = AFTER
	else:
		_close()
	_next += 1


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"advance") and _next <= campaign.recipes.size():
		get_viewport().set_input_as_handled()
		_next = campaign.recipes.size() + 2
		_close(true)


func _gap_after(index: int) -> float:
	var left: int = campaign.recipes.size() - 1 - index
	if left == 0:
		return DARK
	return FAST_GAP if left < FAST else GAP


func _send(recipe: Recipe) -> void:
	world.launch_volley(recipe.bloom(), posmod(_next * 2, MORTARS), MORTARS, 1)
	_title.text = recipe.name_key()
	_person.text = VisitStage.person_key(Wishes.find(recipe.wish_id).person)
	Juice.fade_in(_words, 0.3)


## is_early: shells are still in the sky, so the words need something dark behind them.
func _close(is_early: bool = false) -> void:
	_words.visible = false
	_hints.visible = false
	var column: VBoxContainer = Ui.column(18)
	column.add_child(_centred(Ui.plain("Skybloom", &"TitleLabel")))
	column.add_child(_centred(Ui.label("ENDING_THANKS", &"HeaderLabel")))
	column.add_child(_centred(Ui.label("ENDING_BAY", &"AccentLabel")))
	var leave: Button = Ui.button("PAUSE_TO_MENU", SceneRouter.go_to_menu, &"PrimaryButton")
	leave.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	column.add_child(leave)
	# In the sky: the lamps of the town are where the middle is.
	var words: Control = Ui.panel(&"HudPanel", column) if is_early else column
	Ui.place(self, words, Ui.MIDDLE, Ui.START, SKY_MARGIN)
	Juice.fade_in(words, 1.2)
	UiOverlay.focus(leave)


func _centred(line: Label) -> Label:
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return line
