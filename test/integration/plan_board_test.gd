extends GdUnitTestSuite
## The programme board under the hand: it says why it does not take something, passages are marked
## and laid again with mouse and keys, and nobody needs a keyboard to skip.

const GAME: String = "res://src/game/game.tscn"
const QUIET_NIGHT: String = "MIDSUMMER"

var _dir: String
var _runner: GdUnitSceneRunner


func before() -> void:
	_dir = create_temp_dir("plan_board")
	Settings.use_path(_dir.path_join("settings.cfg"))
	Settings.set_reduced_motion(true)


func after() -> void:
	Settings.set_reduced_motion(false)
	InputHints.set_device(InputGlyphs.Device.KEYBOARD)


func before_test() -> void:
	SceneRouter.to_bay = false
	Save.use_path(_dir.path_join("save.json"))
	Save.data = SaveMigrations.defaults()


## The board of a night. The first shell in the box is loud, the second one is not.
func _open(night: String) -> PlanStage:
	var story: Campaign = Campaign.new()
	var loud: ShellDesign = Shells.design(Shells.plan(Shells.kind(StarFamilies.Id.CRACKLE)))
	var plan: ShellPlan = Shells.plan(
		Shells.kind(StarFamilies.Id.WILLOW), Catalogue.Tool.RING, 0.0, Casings.Id.THREE
	)
	story.recipes.append(Recipe.new(Wishes.ids()[0], loud, 1.0))
	story.recipes.append(Recipe.new(Wishes.ids()[1], Shells.design(plan), 1.0))
	story.evening = Calendar.evening_of(night)
	story.phase = Campaign.Phase.SHOW_PLAN
	Save.data["story"] = story.to_dict()
	_runner = scene_runner(GAME)
	await _runner.simulate_frames(3)
	return (_runner.scene() as Game).stage


func _mouse(board: PlanBoard, at: Vector2, button: MouseButton, pressed: bool) -> void:
	var event: InputEventMouseButton = InputEventMouseButton.new()
	event.position = at
	event.button_index = button
	event.pressed = pressed
	board._gui_input(event)


func _move(board: PlanBoard, at: Vector2) -> void:
	var event: InputEventMouseMotion = InputEventMouseMotion.new()
	event.position = at
	event.button_mask = MOUSE_BUTTON_MASK_LEFT
	board._gui_input(event)


func _click(board: PlanBoard, at: Vector2, button: MouseButton = MOUSE_BUTTON_LEFT) -> void:
	_mouse(board, at, button, true)
	_mouse(board, at, button, false)


## A place on the line of time, above the strings.
func _above(board: PlanBoard, second: float) -> Vector2:
	return Vector2(board.spot(second, 0).x, 20.0)


func test_a_loud_shell_in_the_quiet_minute_gets_an_answer() -> void:
	var stage: PlanStage = await _open(QUIET_NIGHT)
	var board: PlanBoard = stage.board
	assert_bool(stage.campaign.programme.may_open(0, 10.0)).is_false()
	assert_bool(stage.campaign.programme.may_open(1, 10.0)).is_true()
	_move(board, board.spot(10.0, 1))
	assert_bool(stage.cards._faded.has(0)).is_true()
	assert_bool(stage.cards._faded.has(1)).is_false()
	_click(board, board.spot(10.0, 1))
	assert_str(board.words).is_equal("PLAN_NO_LOUD_EARLY")
	assert_array(stage.campaign.programme.cues).is_empty()
	_click(board, board.spot(70.0, 1))
	assert_str(board.words).is_empty()
	assert_bool(stage.cards._faded.is_empty()).is_true()
	assert_int(stage.campaign.programme.cues.size()).is_equal(1)
	_click(board, board.spot(72.0, 1))
	assert_int(stage.campaign.programme.cues.size()).is_equal(2)
	_click(board, board.spot(30.0, 2), MOUSE_BUTTON_RIGHT)
	assert_str(board.words).is_equal("PLAN_NOTHING_HERE")


func test_a_shell_that_is_dragged_too_near_says_so() -> void:
	var stage: PlanStage = await _open("FIRST_LIGHT")
	var board: PlanBoard = stage.board
	var programme: ShowProgramme = stage.campaign.programme
	programme.add(0, 10.0, 0)
	programme.add(0, 20.0, 0)
	_mouse(board, board.spot(20.0, 0), MOUSE_BUTTON_LEFT, true)
	_move(board, board.spot(10.5, 0))
	assert_str(board.words).is_equal("PLAN_NO_LOADING")
	_move(board, board.spot(15.0, 0))
	assert_str(board.words).is_empty()
	_mouse(board, board.spot(15.0, 0), MOUSE_BUTTON_LEFT, false)
	assert_float(programme.cues[1].at).is_equal(15.0)


func test_every_refusal_has_words_in_both_languages() -> void:
	for refusal: int in ShowProgramme.Refusal.values():
		if refusal == ShowProgramme.Refusal.NONE:
			continue
		var key: String = PlanBoard.REFUSALS[refusal]
		for language: String in GameConfig.SUPPORTED_LOCALES:
			TranslationServer.set_locale(language)
			assert_str(tr(key)).is_not_equal(key)
	TranslationServer.set_locale("en")


func test_a_drag_over_the_curve_takes_a_passage() -> void:
	var stage: PlanStage = await _open("FIRST_LIGHT")
	var board: PlanBoard = stage.board
	var programme: ShowProgramme = stage.campaign.programme
	programme.add(0, 10.0, 0)
	programme.add(1, 12.0, 1, 3)
	_mouse(board, _above(board, 8.0), MOUSE_BUTTON_LEFT, true)
	_move(board, _above(board, 11.0))
	assert_float(board.mark).is_equal(8.0)
	_move(board, _above(board, 14.0))
	_mouse(board, _above(board, 14.0), MOUSE_BUTTON_LEFT, false)
	assert_int(board.passage.cues.size()).is_equal(2)
	assert_str(stage._passage_button.text).is_equal("PLAN_PASSAGE_AWAY")
	_click(board, board.spot(30.0, 0))
	_click(board, board.spot(40.0, 0))
	assert_int(programme.cues.size()).is_equal(6)
	assert_int(programme.shells()).is_equal(12)
	_click(board, board.spot(59.0, 0))
	assert_str(board.words).is_equal("PLAN_NO_TOO_LONG")
	_click(board, board.spot(50.0, 0), MOUSE_BUTTON_RIGHT)
	assert_object(board.passage).is_null()
	assert_int(programme.cues.size()).is_equal(6)


func test_a_click_on_the_curve_still_only_says_where_to_begin() -> void:
	var stage: PlanStage = await _open("FIRST_LIGHT")
	_click(stage.board, _above(stage.board, 25.0))
	assert_float(stage.board.start).is_equal(25.0)
	assert_float(stage.board.mark).is_less(0.0)
	assert_object(stage.board.passage).is_null()


func test_the_button_and_two_clicks_take_a_passage() -> void:
	var stage: PlanStage = await _open("FIRST_LIGHT")
	var board: PlanBoard = stage.board
	stage.campaign.programme.add(0, 10.0, 0)
	stage._passage_button.pressed.emit()
	assert_str(stage._passage_button.text).is_equal("PLAN_PASSAGE_END")
	_click(board, board.spot(9.0, 1))
	assert_float(board.mark).is_equal(9.0)
	_click(board, board.spot(13.0, 1))
	assert_int(board.passage.cues.size()).is_equal(1)
	stage._passage_button.pressed.emit()
	assert_object(board.passage).is_null()


func test_keys_take_a_passage_too() -> void:
	var stage: PlanStage = await _open("FIRST_LIGHT")
	var board: PlanBoard = stage.board
	stage.campaign.programme.add(0, 10.0, 0)
	board.time = 9.0
	_press(board, &"tool_next")
	for step: int in 4:
		_press(board, &"ui_right")
	_press(board, &"tool_next")
	assert_int(board.passage.cues.size()).is_equal(1)
	for step: int in 20:
		_press(board, &"ui_right")
	_press(board, &"use")
	assert_int(stage.campaign.programme.cues.size()).is_equal(2)
	_press(board, &"erase")
	assert_object(board.passage).is_null()
	assert_int(stage.campaign.programme.cues.size()).is_equal(2)
	board.time = 40.0
	_press(board, &"tool_next")
	board.time = 45.0
	_press(board, &"use")
	assert_str(board.words).is_equal("PLAN_NO_PASSAGE")


func _press(board: PlanBoard, action: StringName) -> void:
	var event: InputEventAction = InputEventAction.new()
	event.action = action
	event.pressed = true
	board._gui_input(event)


func test_the_hints_know_the_mouse() -> void:
	InputHints.set_device(InputGlyphs.Device.MOUSE)
	var bar: HintBar = HintBar.new()
	auto_free(bar)
	bar.mouse = {&"symmetry_next": MOUSE_BUTTON_WHEEL_UP}
	bar.set_hints(
		[&"advance", &"symmetry_next", &"use"], ["HINT_SKIP", "HINT_VOLLEY", "HINT_PLACE"]
	)
	add_child(bar)
	assert_array(Array(bar.shown_glyphs())).is_equal(["Mouse 1", "Mouse 4", "Mouse 1"])
	assert_int(bar.find_children("*", "Button", true, false).size()).is_equal(1)
	InputHints.set_device(InputGlyphs.Device.GAMEPAD)
	assert_int(bar.find_children("*", "Button", true, false).size()).is_equal(0)
	assert_str(bar.shown_glyphs()[0]).is_equal("RT")
	InputHints.set_device(InputGlyphs.Device.KEYBOARD)
	assert_str(bar.shown_glyphs()[0]).is_equal("Enter")
