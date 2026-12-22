extends GdUnitTestSuite
## The game scene itself: every phase has a stage that opens with a focus, and the bench
## answers to real events.

const GAME: String = "res://src/game/game.tscn"

var _dir: String


func before() -> void:
	_dir = create_temp_dir("game_flow")
	Settings.use_path(_dir.path_join("settings.cfg"))
	Settings.set_reduced_motion(true)


func after() -> void:
	Settings.set_reduced_motion(false)
	Settings.set_toggle_holds(false)
	get_tree().paused = false


func before_test() -> void:
	get_tree().paused = false
	Settings.set_toggle_holds(false)
	Save.use_path(_dir.path_join("save.json"))
	Save.data = SaveMigrations.defaults()


func _game(runner: GdUnitSceneRunner) -> Game:
	return runner.scene() as Game


func test_every_phase_has_its_stage() -> void:
	var story: Campaign = Campaign.new()
	story.recipes = Shells.recipes(6)
	story.programme.add(0, 10.0, 0)
	story.verdicts["MARTA_OVEN"] = WishJudge.judge(
		Wishes.find("MARTA_OVEN"), story.recipes[0].traits()
	)
	var stages: Dictionary[int, String] = {
		Campaign.Phase.PAGE: "PageStage",
		Campaign.Phase.VISIT: "VisitStage",
		Campaign.Phase.BENCH: "BenchStage",
		Campaign.Phase.REACTION: "ReactionStage",
		Campaign.Phase.SHOP: "ShopStage",
		Campaign.Phase.SHOW_PLAN: "PlanStage",
		Campaign.Phase.SHOW_RESULT: "ResultStage",
		Campaign.Phase.WEEK_END: "WeekEndStage",
	}
	for phase: int in stages:
		story.phase = phase as Campaign.Phase
		Save.data["story"] = story.to_dict()
		var runner: GdUnitSceneRunner = scene_runner(GAME)
		await runner.simulate_frames(3)
		var script: Script = _game(runner).stage.get_script()
		assert_str(script.get_global_name()).is_equal(stages[phase])
		if phase not in [Campaign.Phase.BENCH, Campaign.Phase.REACTION]:
			assert_object(get_viewport().gui_get_focus_owner()).is_not_null()


func test_pause_and_notebook_stop_the_game_and_give_it_back() -> void:
	var story: Campaign = Campaign.new()
	story.go_on()
	story.go_on()
	Save.data["story"] = story.to_dict()
	var runner: GdUnitSceneRunner = scene_runner(GAME)
	await runner.simulate_frames(3)
	_game(runner).open_notebook()
	assert_bool(get_tree().paused).is_true()
	var book: Notebook = runner.find_child("NotebookOverlay")
	book.close()
	assert_bool(get_tree().paused).is_false()
	_game(runner).open_pause()
	assert_bool(get_tree().paused).is_true()
	var menu: PauseMenu = runner.find_child("PauseMenu")
	menu.resume()
	assert_bool(get_tree().paused).is_false()


func test_the_bench_is_worked_with_keys_alone() -> void:
	var story: Campaign = Campaign.new()
	story.go_on()
	story.go_on()
	Save.data["story"] = story.to_dict()
	var runner: GdUnitSceneRunner = scene_runner(GAME)
	await runner.simulate_frames(3)
	var bench: BenchState = _game(runner).campaign.bench
	await _key(runner, KEY_ENTER)
	assert_int(bench.step).is_equal(BenchState.Step.STARS)
	await _key(runner, KEY_E)
	await _key(runner, KEY_SPACE)
	assert_int(bench.points().size()).is_greater(0)
	var laid: int = bench.points().size()
	await _key(runner, KEY_Z)
	assert_int(bench.points().size()).is_less(laid)
	await _key(runner, KEY_Y)
	assert_int(bench.points().size()).is_equal(laid)
	await _key(runner, KEY_ENTER)
	assert_int(bench.step).is_equal(BenchState.Step.CHARGE)
	_game(runner).store()
	var saved: Campaign = Campaign.from_dict(Fields.table(Save.data, "story"))
	assert_int(saved.bench.step).is_equal(BenchState.Step.CHARGE)


func _key(runner: GdUnitSceneRunner, key: Key) -> void:
	runner.simulate_key_pressed(key)
	await runner.await_input_processed()
	await runner.simulate_frames(2)


func test_stars_and_tools_are_taken_from_the_bench_itself() -> void:
	var story: Campaign = Campaign.new()
	story.evening = 1
	story.phase = Campaign.Phase.BENCH
	Save.data["story"] = story.to_dict()
	var runner: GdUnitSceneRunner = scene_runner(GAME)
	await runner.simulate_frames(3)
	var view: BenchView = (_game(runner).stage as BenchStage).view
	assert_bool(view.shelf.visible).is_false()
	view.state.advance()
	await runner.simulate_frames(3)
	assert_bool(view.shelf.visible).is_true()
	assert_int(view.shelf.items().size()).is_greater(view.kinds.size() + view.tools.size())
	for kind: int in view.kinds:
		view.shelf.hover(view.shelf.place_of_kind(kind), 0.1)
		assert_str(view.shelf.title()).is_equal(Ui.star_name(kind))
		assert_bool(view.shelf.take()).is_true()
		assert_int(view.kind).is_equal(kind)
	for tool: int in view.tools:
		view.shelf.hover(view.shelf.place_of_tool(tool as Catalogue.Tool), 0.1)
		assert_bool(view.shelf.take()).is_true()
		assert_int(view.tool).is_equal(tool)
	view.shelf.hover(view.centre(), 0.1)
	assert_bool(view.shelf.take()).is_false()
	view.next_folds()
	assert_int(view.folds).is_equal(BenchState.FOLDS[1])
	view.step_folds(-1)
	assert_int(view.folds).is_equal(BenchState.FOLDS[0])


## Starts a game on the first evening whose bench stands at the stars.
func _at_the_stars() -> GdUnitSceneRunner:
	var story: Campaign = Campaign.new()
	story.go_on()
	story.go_on()
	Save.data["story"] = story.to_dict()
	var runner: GdUnitSceneRunner = scene_runner(GAME)
	await runner.simulate_frames(3)
	_game(runner).campaign.bench.advance()
	await runner.simulate_frames(2)
	return runner


func _pad(runner: GdUnitSceneRunner, button: JoyButton) -> void:
	for down: bool in [true, false]:
		var event: InputEventJoypadButton = InputEventJoypadButton.new()
		event.button_index = button
		event.pressed = down
		Input.parse_input_event(event)
		await runner.await_input_processed()
		await runner.simulate_frames(2)


func test_the_bench_is_worked_with_a_gamepad() -> void:
	var runner: GdUnitSceneRunner = await _at_the_stars()
	var bench: BenchState = _game(runner).campaign.bench
	await _pad(runner, JOY_BUTTON_A)
	assert_int(bench.points().size()).is_greater(0)
	for pull: float in [1.0, 0.0]:
		var trigger: InputEventJoypadMotion = InputEventJoypadMotion.new()
		trigger.axis = JOY_AXIS_TRIGGER_RIGHT
		trigger.axis_value = pull
		Input.parse_input_event(trigger)
		await runner.await_input_processed()
		await runner.simulate_frames(2)
	assert_int(bench.step).is_equal(BenchState.Step.CHARGE)


func test_pouring_can_be_switched_on_and_off_instead_of_held() -> void:
	Settings.set_toggle_holds(true)
	var runner: GdUnitSceneRunner = await _at_the_stars()
	var bench: BenchState = _game(runner).campaign.bench
	await _key(runner, KEY_SPACE)
	bench.advance()
	await runner.simulate_frames(2)
	await _key(runner, KEY_SPACE)
	var begun: float = bench.design.charge
	await runner.simulate_frames(20)
	assert_float(bench.design.charge).is_greater(begun)
	await _key(runner, KEY_SPACE)
	var poured: float = bench.design.charge
	await runner.simulate_frames(20)
	assert_float(bench.design.charge).is_equal(poured)


func test_volleys_are_composed_with_keys_and_fly_together() -> void:
	var story: Campaign = Campaign.new()
	story.recipes = Shells.recipes(6)
	story.phase = Campaign.Phase.SHOW_PLAN
	Save.data["story"] = story.to_dict()
	var runner: GdUnitSceneRunner = scene_runner(GAME)
	await runner.simulate_frames(3)
	var game: Game = _game(runner)
	await _key(runner, KEY_SPACE)
	await _key(runner, KEY_SPACE)
	var programme: ShowProgramme = game.campaign.programme
	assert_int(programme.shells()).is_equal(1)
	await _key(runner, KEY_E)
	await _key(runner, KEY_E)
	assert_int(programme.shells()).is_equal(5)
	await _key(runner, KEY_C)
	assert_int((game.stage as PlanStage).board.chosen).is_equal(1)
	await _key(runner, KEY_ENTER)
	var deadline: int = Time.get_ticks_msec() + 8000
	while game.world.bay.sky.flights().is_empty() and Time.get_ticks_msec() < deadline:
		await runner.simulate_frames(1)
	assert_int(game.world.bay.sky.flights().size()).is_equal(5)
	for button: Node in game.stage.find_children("*", "Button", true, false):
		var control: Button = button
		if not (control.get_parent() is VBoxContainer):
			var right: float = control.get_global_rect().end.x
			assert_float(right).is_less_equal(game.stage.get_viewport_rect().size.x)


func test_the_camera_says_when_it_has_arrived() -> void:
	var rig: CameraRig = auto_free(CameraRig.new())
	add_child(rig)
	rig.cut_to("crowd")
	rig.glide_to("pier", 0.1)
	assert_bool(rig.is_gliding()).override_failure_message("reduced motion cuts").is_false()
	Settings.set_reduced_motion(false)
	rig.glide_to("crowd", 0.1)
	Settings.set_reduced_motion(true)
	assert_bool(rig.is_gliding()).is_true()
	await get_tree().create_timer(0.3).timeout
	assert_bool(rig.is_gliding()).is_false()
	assert_vector(rig.global_position).is_equal_approx(
		CameraRig.place("crowd").origin, Vector3.ONE * 0.01
	)
