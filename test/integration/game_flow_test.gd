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
		var is_show: bool = phase >= Campaign.Phase.SHOW_PLAN
		story.evening = Calendar.WEEK - 1 if is_show else 0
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


## One key is enough to reach every casing, wherever the choice stands.
func test_the_same_key_goes_round_all_casings() -> void:
	var story: Campaign = Campaign.new()
	story.stock.add_casings(Casings.Id.SIX, 1)
	story.go_on()
	story.go_on()
	Save.data["story"] = story.to_dict()
	var runner: GdUnitSceneRunner = scene_runner(GAME)
	await runner.simulate_frames(3)
	var bench: BenchState = _game(runner).campaign.bench
	var first: int = bench.design.casing
	await _key(runner, KEY_C)
	assert_int(bench.design.casing).is_not_equal(first)
	for turn: int in Casings.COUNT:
		if bench.design.casing == first:
			break
		await _key(runner, KEY_C)
	assert_int(bench.design.casing).is_equal(first)


## What was lifted with a key or the D-pad is what the next press takes, wherever the hand was.
func test_the_lifted_casing_is_the_one_that_is_used() -> void:
	var story: Campaign = Campaign.new()
	story.stock.add_casings(Casings.Id.FOUR, 1)
	story.go_on()
	story.go_on()
	Save.data["story"] = story.to_dict()
	var runner: GdUnitSceneRunner = scene_runner(GAME)
	await runner.simulate_frames(3)
	var bench: BenchState = _game(runner).campaign.bench
	await _key(runner, KEY_C)
	assert_int(bench.design.casing).is_equal(Casings.Id.FOUR)
	await _key(runner, KEY_SPACE)
	assert_int(bench.design.casing).is_equal(Casings.Id.FOUR)
	assert_int(bench.step).is_equal(BenchState.Step.STARS)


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
	var without_stars: int = view.shelf.items().size()
	view.state.advance()
	await runner.simulate_frames(3)
	assert_bool(view.shelf.visible).is_true()
	assert_int(view.shelf.items().size()).is_greater_equal(without_stars + view.kinds.size())
	assert_int(view.shelf.items().size()).is_greater(view.kinds.size() + view.tools.size())
	for kind: int in view.kinds:
		view.shelf.hover(view.shelf.place_of_kind(kind), 0.1)
		assert_str(view.shelf.title()).starts_with(Ui.star_name(kind))
		assert_bool(view.shelf.take()).is_true()
		assert_int(view.kind).is_equal(kind)
	for tool: int in view.tools:
		view.shelf.hover(view.shelf.place_of_tool(tool as Catalogue.Tool), 0.1)
		assert_bool(view.shelf.take()).is_true()
		assert_int(view.tool).is_equal(tool)
	view.shelf.hover(view.centre(), 0.1)
	assert_bool(view.shelf.take()).is_false()
	view.turn_folds(1)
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


## The bowl is tall: seen from the chair, things behind it lie under its rim.
func test_the_hand_over_the_bowl_takes_nothing_behind_it() -> void:
	var runner: GdUnitSceneRunner = await _at_the_stars()
	var view: BenchView = (_game(runner).stage as BenchStage).view
	var camera: Camera3D = view.get_viewport().get_camera_3d()
	for casing: int in Casings.Id.size():
		view.state.design.casing = casing as Casings.Id
		for turn: int in 24:
			var rim: Vector2 = Vector2.from_angle(TAU * turn / 24.0) * 0.9
			var place: Vector3 = BenchGeometry.on_layer(BenchGeometry.Layer.OUTER, rim)
			place = view.centre() + place * view.bowl()
			view.pointer.place(camera.unproject_position(view.to_global(place)))
			view._process(0.0)
			assert_str(view.shelf.title()).is_empty()
		for item: ShelfItem in view.shelf.items():
			var seen: Vector2 = camera.unproject_position(view.to_global(item.at))
			if item.is_tall:
				# Its foot may stand behind the bowl, its upper part has to be free.
				var outline: Rect2 = item.outline(camera)
				seen = outline.position + outline.size * Vector2(0.5, 0.2)
			view.pointer.place(seen)
			view._process(0.0)
			(
				assert_str(view.shelf.title())
				. override_failure_message("casing %d hides %s" % [casing, item.title.call()])
				. is_not_empty()
			)


## A button under the mouse takes the release for itself; the hand must let go all the same.
func test_the_hand_lets_go_when_the_release_never_arrives() -> void:
	var runner: GdUnitSceneRunner = await _at_the_stars()
	var stage: BenchStage = _game(runner).stage
	var view: BenchView = stage.view
	view.choose_tool(Catalogue.Tool.POUR)
	var press: InputEventAction = InputEventAction.new()
	press.action = &"use"
	press.pressed = true
	Input.action_press(&"use")
	view.handle(press)
	await runner.simulate_frames(2)
	var laid: int = view.state.points().size()
	assert_int(laid).is_greater(0)
	Input.action_release(&"use")
	await runner.simulate_frames(2)
	view.pointer.place(view.pointer.position + Vector2(180.0, 0.0))
	await runner.simulate_frames(3)
	assert_int(view.state.points().size()).is_equal(laid)


func test_volleys_are_composed_with_keys_and_fly_together() -> void:
	var story: Campaign = Campaign.new()
	story.recipes = Shells.recipes(6)
	story.evening = Calendar.WEEK - 1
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


func test_the_store_sells_what_stands_on_its_shelves() -> void:
	var story: Campaign = Campaign.new()
	story.evening = Calendar.size() - 2
	story.money = 5000
	story.phase = Campaign.Phase.SHOP
	Save.data["story"] = story.to_dict()
	var runner: GdUnitSceneRunner = scene_runner(GAME)
	await runner.simulate_frames(3)
	var game: Game = _game(runner)
	var kinds: Array[int] = Catalogue.kinds(story.evening)
	var view: StoreView = game.stage.get_child(0)
	assert_bool(game.world.store.visible).is_true()
	var plan: StorePlan = StorePlan.new(kinds)
	assert_float(StorePlan.jar_at(plan.cells[-1]).x).is_less(StorePlan.WIDE)
	for kind: int in kinds:
		assert_object(view.good_of(kind, Till.Shelf.STARS)).is_not_null()
	var good: StoreGood = view.good_of(kinds[-1], Till.Shelf.STARS)
	var money: int = game.campaign.money
	var before: int = good.owned()
	good.grab_focus()
	view._open_for = StoreView.AT_THE_DOOR
	await _key(runner, KEY_ENTER)
	assert_int(game.campaign.money).is_equal(money - good.price())
	assert_int(good.owned()).is_equal(before + Catalogue.BAG)
	for step: int in StorePlan.ROWS + 2:
		await _key(runner, KEY_DOWN)
	assert_object(game.get_viewport().gui_get_focus_owner()).is_instanceof(Button)
	assert_bool(game.get_viewport().gui_get_focus_owner() is StoreGood).is_false()
	await _key(runner, KEY_ENTER)
	assert_int(game.campaign.phase).is_not_equal(Campaign.Phase.SHOP)
	assert_bool(game.world.store.visible).is_false()


func test_the_workshop_fills_up_with_the_story() -> void:
	var room: Workshop = auto_free(Workshop.new())
	add_child(room)
	var story: Campaign = Campaign.new()
	room.furnishing.show_story(story)
	var empty: int = room.furnishing.get_child_count()
	for row: Array in Keepsakes.TABLE:
		var keepsake: String = row[0]
		var asked: String = row[1]
		assert_bool(room.part("Keep_" + keepsake).visible).is_false()
		story.verdicts[asked] = Verdict.new()
	story.evening = Calendar.size() - 1
	for comfort: int in Goods.TABLE.size():
		if Goods.group(comfort) != Goods.Group.GIFT:
			assert_bool(room.part("Comfort_" + Goods.name_of(comfort)).visible).is_false()
		var piece: MeshInstance3D = auto_free(room.furnishing.on_shelf(comfort))
		assert_object(piece.mesh).is_not_null()
		story.goods.append(Goods.name_of(comfort))
	for kind: int in Catalogue.kinds(story.evening):
		story.stock.add_stars(kind, Catalogue.BAG)
	room.furnishing.show_story(story)
	assert_bool(room.part("Comfort_RUG").visible).is_true()
	assert_int(room.furnishing.get_child_count()).is_greater(empty + 30)
	for row: Array in Keepsakes.TABLE:
		var keepsake: String = row[0]
		assert_bool(room.part("Keep_" + keepsake).visible).is_true()


func test_all_shells_of_a_long_story_fit_on_the_board_at_once() -> void:
	for count: int in [1, 9, 24, 56]:
		var area: Vector2 = Vector2(470.0, 400.0)
		var grid: Vector2 = PlanCards.fit(count, area)
		var down: float = ceilf(float(count) / grid.x)
		assert_float(grid.x * (grid.y + PlanCards.GAP)).is_less_equal(area.x + 0.01)
		assert_float(down * (grid.y + PlanCards.GAP)).is_less_equal(area.y + 0.01)
		assert_float(grid.y).is_greater(44.0)


func test_an_optional_show_can_be_left_out() -> void:
	var story: Campaign = Campaign.new()
	story.recipes = Shells.recipes(1)
	story.evening = Calendar.WEEK * 2 - 1
	story.phase = Campaign.Phase.SHOW_PLAN
	Save.data["story"] = story.to_dict()
	var runner: GdUnitSceneRunner = scene_runner(GAME)
	await runner.simulate_frames(3)
	var skip: Button = null
	for node: Node in _game(runner).stage.find_children("*", "Button", true, false):
		var button: Button = node
		if button.text == "PLAN_SKIP":
			skip = button
	assert_object(skip).is_not_null()
	skip.pressed.emit()
	assert_int(_game(runner).campaign.phase).is_equal(Campaign.Phase.WEEK_END)
