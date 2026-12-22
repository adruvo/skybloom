class_name ShowPlayer
extends RefCounted
## Composes a show on the board with the mouse and fires it by hand on the beat.

## Shares of the show at which a picture is taken.
const PICTURES: PackedFloat32Array = [0.18, 0.5, 0.7, 0.88, 0.94, 0.975, 0.995]

var _eyes: PlayerEyes
var _hands: PlayerHands
var _name: String = ""


func _init(eyes: PlayerEyes) -> void:
	_eyes = eyes
	_hands = eyes.hands


func play() -> void:
	_name = _eyes.campaign().show_id().to_lower()
	await _eyes.expect(Campaign.Phase.SHOW_PLAN)
	await _hands.wait(1.2)
	await _shoot("empty")
	var stage: PlanStage = _eyes.game().stage
	await _compose(stage)
	await _shoot("plan")
	await _hands.key(KEY_HOME)
	if not await _hands.click_button(_eyes.game(), "PLAN_FIRE"):
		_eyes.fail("the show does not start")
		return
	await _eyes.expect(Campaign.Phase.SHOW_RUN)
	await _fire()
	await _eyes.expect(Campaign.Phase.SHOW_RESULT)
	await _hands.wait(1.5)
	await _shoot("result")
	var story: Campaign = _eyes.campaign()
	print("SHOW %s: %d of 100, paid %d" % [_name, story.show_score, story.show_money])
	await _hands.key(KEY_ENTER)
	await _eyes.expect(Campaign.Phase.WEEK_END)
	await _hands.wait(2.2)
	await _shoot("morning")


func _shoot(what: String) -> void:
	await _eyes.shot.call("%s_%s" % [_name, what])


func _compose(stage: PlanStage) -> void:
	var story: Campaign = _eyes.campaign()
	var goal: ShowProgramme = Shows.programme(story.show_id())
	goal.mortars = story.programme.mortars
	goal.reload = story.programme.reload
	ShowComposer.compose(goal, story.show_recipes())
	var board: PlanBoard = stage.board
	for cue: ShowProgramme.Cue in goal.cues:
		if board.chosen != cue.recipe:
			var card: Vector2 = stage.cards.place_of(cue.recipe).get_center()
			await _hands.click(_eyes.on_control(stage.cards, card))
		await _hands.click(_eyes.on_control(board, board.spot(cue.at, cue.mortar)))
		for turn: int in ShowProgramme.VOLLEYS.size():
			if board.volley == cue.volley:
				break
			await _hands.key(KEY_E)
	print("PLANNED %d shells in %d entries" % [story.programme.shells(), goal.cues.size()])
	if story.programme.to_dict() != goal.to_dict():
		_eyes.fail("%s: the board did not take the whole programme" % _name)


## Presses the button when a shell reaches the mark.
func _fire() -> void:
	var stage: ShowStage = _eyes.game().stage
	var seconds: float = _eyes.campaign().programme.seconds
	var taken: int = 0
	while _eyes.campaign().phase == Campaign.Phase.SHOW_RUN:
		var next: ShowRun.Shot = stage.run.next()
		if next != null and stage.run.time >= next.due - 0.03:
			await _hands.key(KEY_SPACE)
		if taken < PICTURES.size() and stage.run.time >= PICTURES[taken] * seconds:
			taken += 1
			await _shoot("sky_%d" % taken)
		await _eyes.tree.process_frame
