extends GdUnitTestSuite
## The end of a night on the screen: the harbour answers a finale that was fired well, and nobody
## who let the board fire, or fired badly, hears a word about it.

const GAME: String = "res://src/game/game.tscn"
const TIMES: Array[float] = [6.0, 8.0, 10.0, 12.0]
const FRAME: float = 0.05

var _dir: String
var _runner: GdUnitSceneRunner


func before() -> void:
	_dir = create_temp_dir("finale_answer")
	Settings.use_path(_dir.path_join("settings.cfg"))
	Settings.set_reduced_motion(true)
	Save.use_path(_dir.path_join("save.json"))


func after() -> void:
	Settings.set_reduced_motion(false)


func before_test() -> void:
	SceneRouter.to_bay = false
	Save.data = SaveMigrations.defaults()


## Plays a short night to its end. late: seconds after its moment at which every shell is fired.
func _play(by_hand: bool, late: float) -> Dictionary[String, int]:
	var story: Campaign = Campaign.new()
	story.recipes = Shells.recipes(3)
	story.evening = Calendar.evening_of("FIRST_LIGHT")
	story.phase = Campaign.Phase.SHOW_PLAN
	for index: int in TIMES.size():
		story.programme.add(index % 3, TIMES[index], index % 3)
	Save.data["story"] = story.to_dict()
	_runner = scene_runner(GAME)
	await _runner.simulate_frames(2)
	var room: Game = _runner.scene()
	room.campaign.by_hand = by_hand
	room.campaign.go_on()
	await _runner.simulate_frames(1)
	var stage: ShowStage = room.stage
	stage.set_process(false)
	var times: PackedFloat32Array = PackedFloat32Array()
	times.resize(TIMES.size())
	times.fill(late)
	stage.run.recall(room.campaign.programme, times)
	stage.run.time = stage.run.dark_at() - FinaleAnswer.bloom().burst_at
	var seen: Dictionary[String, int] = {"words": 0}
	for frame: int in 600:
		if room.stage != stage:
			break
		stage._process(FRAME)
		seen["words"] = maxi(seen["words"], int(stage.find_child("Answer", true, false) != null))
		seen["kind"] = stage.answer.kind
	await _runner.simulate_frames(2)
	assert_object(room.stage).is_instanceof(ResultStage)
	seen["told"] = 0
	for node: Node in room.stage.find_children("*", "Label", true, false):
		seen["told"] += int((node as Label).text.begins_with("RESULT_ANSWER"))
	seen["points"] = room.campaign.show_score
	return seen


func test_the_harbour_answers_a_finale_on_time() -> void:
	var seen: Dictionary[String, int] = await _play(true, 0.0)
	assert_int(seen["kind"]).is_equal(FinaleAnswer.Kind.THREE)
	assert_int(seen["words"]).is_equal(1)
	assert_int(seen["told"]).is_equal(1)


func test_nothing_is_said_and_nothing_is_lost_otherwise() -> void:
	var by_hand: Dictionary[String, int] = await _play(true, 0.0)
	var missed: Dictionary[String, int] = await _play(true, ShowRun.WINDOW)
	var watched: Dictionary[String, int] = await _play(false, 0.0)
	for seen: Dictionary[String, int] in [missed, watched]:
		assert_int(seen["kind"]).is_equal(FinaleAnswer.Kind.NONE)
		assert_int(seen["words"]).is_equal(0)
		assert_int(seen["told"]).is_equal(0)
		assert_int(seen["points"]).is_equal(by_hand["points"])
