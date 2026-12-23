class_name ShowStage
extends Stage
## The night itself. Watched, the programme runs alone; at the board every shell waits for
## the hand, and goes up by itself when the hand lets it pass.

const WARM_UP: float = 1.4
const ANSWER_KEYS: PackedStringArray = ["", "ANSWER_ONE", "ANSWER_THREE"]
const ANSWER_HORNS: Array[StringName] = [&"", &"boat_horn", &"boat_horns"]
const ANSWER_TOP: int = 70

var run: ShowRun
## What the harbour sends up after a finale that was fired well. Null until the last shell is up.
var answer: FinaleAnswer

var _rail: FiringRail
var _feeling: float = 0.0
var _excitement: Excitement
var _music: ShowMusic
var _hints: HintBar = HintBar.new()
var _beacon: Beacon
var _over: bool = false
var _from_tip: bool = false
var _is_answered: bool = false


func _begin() -> void:
	world.send_home()
	world.travel(campaign.show_place())
	world.gather_crowd(World.CROWD.size())
	world.go("crowd")
	world.frame_show(campaign.programme, campaign.show_recipes())
	world.crowd_feels(Verdict.Mood.KIND)
	run = ShowRun.new(campaign.programme, campaign.show_recipes(), campaign.by_hand)
	run.window = ShowRun.WINDOW + campaign.helped_by(Keepsakes.Effect.WIDER_BEAT)
	_excitement = Excitement.of(campaign.programme, campaign.show_recipes())
	_music = ShowMusic.new(run.last_burst(), run.time)
	_beacon = Beacon.new(campaign.programme.beacon)
	_rail = FiringRail.new(run, campaign, _excitement)
	add_child(_rail)
	if campaign.by_hand:
		_hints.set_hints([&"use"], ["HINT_FIRE"])
	else:
		_hints.set_hints([&"advance"], ["HINT_CAMERA"])
	Ui.place(self, _hints, Ui.END, Ui.END, 26)


## The show brings its own, see ShowMusic.
func music() -> StringName:
	return &""


func _process(delta: float) -> void:
	if _over:
		return
	for shot: ShowRun.Shot in run.step(delta):
		_send(shot)
		if campaign.by_hand:
			_rail.show_miss()
	_answer(delta)
	world.bay.set_beacon(_beacon.light_at(run.time))
	_music.follow(_felt_now(), run.time, delta)
	_feeling += delta
	if _feeling > 1.0 and not _is_answered:
		_feeling = 0.0
		var level: float = _excitement.value_at(run.time)
		world.crowd_feels(Verdict.Mood.MOVED if level > 0.8 else Verdict.Mood.KIND)
	if run.is_over() and run.time > answer.ends_at():
		_over = true
		if not _is_answered:
			Audio.play_sfx(&"applause")
		campaign.finish_show(run)


## Horns over the water when the first of it leaves, and everybody claps when the last of it opens.
func _answer(delta: float) -> void:
	if answer == null:
		if run.next() != null:
			return
		answer = FinaleAnswer.of(run, campaign.programme.mortars)
	var before: float = run.time - delta
	for shot: ShowTape.Shot in answer.between(before, run.time):
		world.launch_volley(shot.bloom, shot.mortar, campaign.programme.mortars, shot.volley)
		if shot == answer.shots[0]:
			_is_answered = true
			Audio.play_sfx(ANSWER_HORNS[answer.kind])
			world.crowd_feels(Verdict.Mood.MOVED)
			_say_answer()
	if before < answer.last_burst() and run.time >= answer.last_burst():
		Audio.play_sfx(&"applause")


func _say_answer() -> void:
	_hints.visible = false
	var words: Label = Ui.label(ANSWER_KEYS[answer.kind], &"HeaderLabel")
	words.name = "Answer"
	Ui.place(self, words, Ui.MIDDLE, Ui.START, ANSWER_TOP)
	Juice.fade_in(words, 0.6)


## What the crowd feels, a little ahead, so that the music rises with the burst and not after it.
func _felt_now() -> float:
	return _excitement.value_at(maxf(run.time, 0.0) + 0.3)


func _unhandled_input(event: InputEvent) -> void:
	if campaign.by_hand and event.is_action_pressed(&"use"):
		get_viewport().set_input_as_handled()
		var shot: ShowRun.Shot = run.fire()
		if shot != null:
			_send(shot)
			_rail.show_hit(shot)
			if shot.accuracy >= ShowRun.ON_TIME:
				Audio.play_ui(&"ui_confirm")
	elif event.is_action_pressed(&"advance"):
		get_viewport().set_input_as_handled()
		_from_tip = not _from_tip
		world.go("tip" if _from_tip else "crowd")
		world.frame_show(campaign.programme, campaign.show_recipes())


func _send(shot: ShowRun.Shot) -> void:
	var recipe: Recipe = campaign.show_recipes()[shot.cue.recipe]
	var bloom: Bloom = recipe.bloom()
	_beacon.note(shot.fired_at, shot.fired_at + bloom.burst_at, recipe.traits().loudness)
	world.launch_volley(bloom, shot.cue.mortar, campaign.programme.mortars, shot.cue.volley)
