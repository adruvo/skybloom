class_name ShowStage
extends Stage
## The night itself. Watched, the programme runs alone; at the board every shell waits for
## the hand, and goes up by itself when the hand lets it pass.

const WARM_UP: float = 1.4

var run: ShowRun

var _rail: FiringRail
var _feeling: float = 0.0
var _excitement: Excitement
var _music: ShowMusic
var _beacon: Beacon
var _over: bool = false
var _from_tip: bool = false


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
	var hints: HintBar = HintBar.new()
	if campaign.by_hand:
		hints.set_hints([&"use"], ["HINT_FIRE"])
	else:
		hints.set_hints([&"advance"], ["HINT_CAMERA"])
	Ui.place(self, hints, Ui.END, Ui.END, 26)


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
	world.bay.set_beacon(_beacon.light_at(run.time))
	_music.follow(_felt_now(), run.time, delta)
	_feeling += delta
	if _feeling > 1.0:
		_feeling = 0.0
		var level: float = _excitement.value_at(run.time)
		world.crowd_feels(Verdict.Mood.MOVED if level > 0.8 else Verdict.Mood.KIND)
	if run.is_over():
		_over = true
		Audio.play_sfx(&"applause")
		campaign.finish_show(run)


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
