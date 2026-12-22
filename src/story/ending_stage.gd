class_name EndingStage
extends Stage
## The morning after Midsummer: the page that was behind the drawer, and the first people of
## the day, who are only passing.

## The room is seen before the paper covers half of it.
const LOOK_ROUND: float = 1.4
const MARGIN: int = 40
const KNOCK_GAP: float = 0.28
## In the order in which they knock.
const VISITORS: PackedStringArray = ["rasmus", "marta", "anselm"]

var _visitor: int = -1
var _speech: SpeechBox


func _begin() -> void:
	world.send_home()
	world.disperse_crowd()
	world.travel(Shows.Place.PIER)
	world.go("book")
	world.set_morning(true)
	Audio.play_sfx(&"page")
	var paper: Letter = Letter.new("ENDING_PAGE_TITLE", "ENDING_PAGE_TEXT", MARGIN)
	PaperWear.mark(paper, 0)
	var close: Button = Ui.button("PAGE_CLOSE", _on_read.bind(paper), &"PaperButton")
	paper.add_button(close)
	Ui.place(self, paper, Ui.END, Ui.MIDDLE, MARGIN)
	Juice.fade_in(paper, 0.8, LOOK_ROUND)
	UiOverlay.focus(close)


func _exit_tree() -> void:
	world.hush()
	world.set_morning(false)


func music() -> StringName:
	return &"music_menu"


func _on_read(paper: Letter) -> void:
	paper.queue_free()
	world.go("room", true)
	for knock: int in 3:
		var wait: SceneTreeTimer = get_tree().create_timer(KNOCK_GAP * float(knock))
		wait.timeout.connect(Audio.play_sfx.bind(&"wood_tap", 0.05))
	_speech = SpeechBox.new()
	_speech.line_started.connect(_on_line_started)
	_speech.line_ended.connect(world.hush)
	_speech.finished.connect(_on_said)
	Ui.place(self, _speech, Ui.MIDDLE, Ui.END, 44)
	_speech.say("", ["ENDING_KNOCK"])
	Juice.fade_in(_speech, 0.4)


func _on_line_started() -> void:
	if _visitor >= 0:
		world.let_talk(tr(_speech.current_line()))


## One after the other they stand at the hatch.
func _on_said() -> void:
	_visitor += 1
	if _visitor == VISITORS.size():
		campaign.go_on()
		return
	var id: String = VISITORS[_visitor]
	world.send_home()
	world.welcome(id)
	world.customers_feel(Verdict.Mood.HAPPY)
	world.receive(_visitor)
	Audio.play_sfx(&"door_bell")
	_speech.say(VisitStage.person_key(id), ["ENDING_LINE_" + id.to_upper()])
