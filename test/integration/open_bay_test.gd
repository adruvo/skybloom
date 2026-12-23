extends GdUnitTestSuite
## The open bay as the player finds it: from the menu to the box, bench, board and back, and the
## replay over the bay.

const GAME: String = "res://src/game/game.tscn"
const MENU: String = "res://src/ui/main_menu/main_menu.tscn"

var _dir: String


func before() -> void:
	_dir = create_temp_dir("open_bay")
	Settings.use_path(_dir.path_join("settings.cfg"))
	Settings.set_reduced_motion(true)
	Settings.data.light_notice_seen = true


func after() -> void:
	Settings.set_reduced_motion(false)
	SceneRouter.to_bay = false
	PhotoAlbum.root = ""
	get_tree().paused = false


func before_test() -> void:
	get_tree().paused = false
	Save.use_path(_dir.path_join("save.json"))
	Save.data = SaveMigrations.defaults()
	SceneRouter.to_bay = true


func test_the_menu_offers_the_bay_only_after_the_story() -> void:
	var story: Campaign = _story()
	var runner: GdUnitSceneRunner = scene_runner(MENU)
	await runner.simulate_frames(3)
	var bay: Button = runner.find_child("Bay")
	assert_bool(bay.visible).is_false()
	story.phase = Campaign.Phase.CREDITS
	Save.data["story"] = story.to_dict()
	runner = scene_runner(MENU)
	await runner.simulate_frames(3)
	bay = runner.find_child("Bay")
	var go_on: Button = runner.find_child("Continue")
	assert_bool(bay.visible).is_true()
	assert_bool(go_on.visible).is_false()
	assert_object(get_viewport().gui_get_focus_owner()).is_same(bay)


func test_the_credits_open_the_bay() -> void:
	SceneRouter.to_bay = false
	var story: Campaign = _story()
	story.phase = Campaign.Phase.CREDITS
	Save.data["story"] = story.to_dict()
	var runner: GdUnitSceneRunner = scene_runner(GAME)
	await runner.simulate_frames(2)
	_game(runner).campaign.moved.emit()
	var kept: Dictionary = Fields.table(Save.data, "bay")
	assert_int(OpenBay.open(kept, false).box().size()).is_equal(story.recipes.size())


func test_a_shell_goes_from_the_bench_into_the_box() -> void:
	var runner: GdUnitSceneRunner = await _open_bay()
	var bay: OpenBay = _game(runner).campaign
	assert_object(_game(runner).stage).is_instanceof(BayStage)
	assert_object(get_viewport().gui_get_focus_owner()).is_not_null()
	bay.make_shell()
	await runner.simulate_frames(3)
	assert_object(_game(runner).stage).is_instanceof(BenchStage)
	bay.bench.load_design(Shells.recipes(1)[0].design)
	bay.deliver()
	await runner.simulate_frames(3)
	var stage: BayStage = _game(runner).stage
	assert_int(stage.box.chosen().design.star_count()).is_equal(bay.recipes[0].design.star_count())
	assert_int(_game(runner).world.bay.sky.flights().size()).is_equal(1)
	var kept: Dictionary = Fields.table(Save.data, "bay")
	assert_int(Fields.list(kept, "shells").size()).is_equal(1)


func test_a_new_shell_is_seen_in_the_box_from_wherever_one_left() -> void:
	var runner: GdUnitSceneRunner = await _open_bay()
	var bay: OpenBay = _game(runner).campaign
	(_game(runner).stage as BayStage)._open_page(true)
	bay.make_shell()
	bay.put_back()
	assert_object((_game(runner).stage as BayStage).shelf).is_not_null()
	bay.make_shell()
	bay.make_shell()
	bay.bench.load_design(Shells.recipes(1)[0].design)
	bay.deliver()
	bay.deliver()
	var stage: BayStage = _game(runner).stage
	assert_int(bay.recipes.size()).is_equal(1)
	assert_object(stage.box.chosen()).is_same(bay.recipes[0])


func test_the_bay_opens_with_the_box_after_the_menu() -> void:
	var runner: GdUnitSceneRunner = await _open_bay()
	(_game(runner).stage as BayStage)._open_page(true)
	runner = await _open_bay()
	assert_object((_game(runner).stage as BayStage).box).is_not_null()


func test_codes_from_a_friend() -> void:
	var runner: GdUnitSceneRunner = await _open_bay()
	var bay: OpenBay = _game(runner).campaign
	var stage: BayStage = _game(runner).stage
	stage.take_code("good evening")
	assert_int(bay.recipes.size()).is_equal(0)
	stage.take_code(ShareCode.of_shell(Shells.recipes(1)[0]))
	assert_int(bay.recipes.size()).is_equal(1)
	assert_str(bay.recipes[0].wish_id).is_empty()
	stage.take_code(ShareCode.of_show(_night()))
	assert_int(bay.book.nights.size()).is_equal(1)
	await runner.simulate_frames(2)
	assert_object(stage.shelf).is_not_null()


func test_shows_of_the_story_hang_beside_the_own_ones() -> void:
	var runner: GdUnitSceneRunner = await _open_bay(_played())
	var bay: OpenBay = _game(runner).campaign
	var stage: BayStage = _game(runner).stage
	stage._open_page(true)
	await runner.simulate_frames(2)
	var show: StoryShow = bay.story_shows()[0]
	assert_bool(_action(stage, "BAY_THROW").disabled).is_true()
	assert_bool(_action(stage, "BAY_RENAME").disabled).is_true()
	_action(stage, "BAY_COPY").pressed.emit()
	assert_str(Platform.clipboard.paste()).is_equal(ShareCode.of_show(show.night))
	_action(stage, "BAY_PASTE").pressed.emit()
	await runner.simulate_frames(2)
	assert_int(bay.book.nights.size()).is_equal(1)
	assert_str(bay.book.nights[0].story).is_equal("FIRST_LIGHT")
	assert_bool(_action(stage, "BAY_THROW").disabled).is_false()
	assert_int(bay.story_shows().size()).is_equal(1)


func test_a_show_of_the_story_flies_under_its_own_weather() -> void:
	var runner: GdUnitSceneRunner = await _open_bay(_played())
	var room: Game = _game(runner)
	(room.stage as BayStage)._open_page(true)
	await runner.simulate_frames(2)
	_action(room.stage as BayStage, "BAY_WATCH").pressed.emit()
	await runner.simulate_frames(3)
	var replay: Replay = room.find_child("Replay", true, false)
	assert_int(room.world.bay.place).is_equal(Shows.place("FIRST_LIGHT"))
	replay.close()
	await runner.simulate_frames(2)
	assert_object(room.stage).is_instanceof(BayStage)


func test_a_story_from_before_brings_its_last_show_into_the_bay() -> void:
	var story: Campaign = _played()
	story.phase = Campaign.Phase.SHOW_RESULT
	var old: Dictionary = story.to_dict()
	old.erase("kept_shows")
	var ended: Campaign = Campaign.from_dict(old)
	ended.phase = Campaign.Phase.CREDITS
	old = ended.to_dict()
	old.erase("kept_shows")
	Save.data["story"] = old
	Save.data["bay"] = OpenBay.opened_by(ended, {})
	Fields.table(Fields.table(Save.data, "bay"), "story").erase("kept_shows")
	scene_runner(MENU).invoke("_open_bay_for_good")
	var bay: OpenBay = OpenBay.open(Fields.table(Save.data, "bay"), false)
	assert_int(bay.story_shows().size()).is_equal(1)


func test_the_notebook_has_the_shows_of_the_story() -> void:
	var book: Notebook = Notebook.new(_played())
	auto_free(book)
	add_child(book)
	book._show_tab(Notebook.Tab.SHOWS)
	var texts: PackedStringArray = PackedStringArray()
	for label: Label in book.find_children("*", "Label", true, false):
		texts.append(label.text)
	assert_array(Array(texts)).contains(["SHOW_FIRST_LIGHT_TITLE"])
	for button: Button in book.find_children("*", "Button", true, false):
		if button.text == "BAY_COPY":
			button.pressed.emit()
	assert_int(ShareCode.read(Platform.clipboard.paste()).problem).is_equal(ShareCode.Problem.NONE)


func test_the_replay_turns_time_both_ways() -> void:
	var runner: GdUnitSceneRunner = await _open_bay()
	var room: Game = _game(runner)
	var tape: ShowTape = ShowTape.of_night(_night())
	var replay: Replay = Replay.new(room.world, tape)
	room.open_overlay(replay)
	await runner.simulate_frames(3)
	var sky: FireworkSky = room.world.bay.sky
	replay._go_to(20.0)
	var then: Array[Flight] = sky.flights().duplicate()
	assert_int(then.size()).is_greater(0)
	replay._go_to(tape.ends_at())
	replay._go_to(20.0)
	assert_int(sky.flights().size()).is_equal(then.size())
	replay.close()
	await runner.simulate_frames(3)
	assert_int(sky.flights().size()).is_equal(0)
	assert_bool(get_tree().paused).is_false()
	assert_float(room.world.pace).is_equal(1.0)
	assert_object(room.stage).is_instanceof(BayStage)


func test_the_camera_stays_over_the_bay() -> void:
	var camera: FreeCamera = FreeCamera.new(Transform3D.IDENTITY, 60.0)
	for step: int in 400:
		camera.fly(Vector3(1.0, -1.0, -1.0), Vector2(0.0, 1.0), 0.1)
	assert_float(camera.place.y).is_equal(FreeCamera.FROM.y)
	assert_float(camera.tilt).is_equal(FreeCamera.STEEPEST)
	(
		assert_bool(
			AABB(FreeCamera.FROM, FreeCamera.TO - FreeCamera.FROM).grow(0.1).has_point(camera.place)
		)
		. is_true()
	)
	camera.zoom(1000.0)
	assert_float(camera.view).is_equal(FreeCamera.NARROWEST)


func test_photographs_never_overwrite_each_other() -> void:
	PhotoAlbum.root = _dir
	var picture: Image = Image.create_empty(8, 8, false, Image.FORMAT_RGB8)
	var first: String = PhotoAlbum.keep(picture)
	var second: String = PhotoAlbum.keep(picture)
	assert_str(first).is_not_empty()
	assert_str(second).is_not_equal(first)
	assert_bool(FileAccess.file_exists(_dir.path_join("Skybloom").path_join(second))).is_true()
	assert_str(PhotoAlbum.keep(null)).is_empty()


func _open_bay(story: Campaign = _story()) -> GdUnitSceneRunner:
	Save.data["bay"] = OpenBay.opened_by(story, {})
	var runner: GdUnitSceneRunner = scene_runner(GAME)
	await runner.simulate_frames(3)
	return runner


## Its first show was played by hand.
func _played() -> Campaign:
	var story: Campaign = _story()
	story.evening = Calendar.evening_of("FIRST_LIGHT")
	story.phase = Campaign.Phase.SHOW_PLAN
	story.programme = story.new_programme()
	for index: int in 5:
		story.programme.add(index % 3, 4.0 + float(index) * 3.0, index % 3, 1)
	PlayedShows.play(story, true)
	return story


func _action(stage: BayStage, text: String) -> Button:
	for button: Node in stage.shelf.actions.get_children():
		if (button as Button).text == text:
			return button
	return null


func _story() -> Campaign:
	var story: Campaign = Campaign.new()
	story.recipes = Shells.recipes(3)
	story.evening = Calendar.size() - 1
	Save.data["story"] = story.to_dict()
	return story


func _night() -> OpenNight:
	var night: OpenNight = OpenNight.new()
	var board: ShowProgramme = night.programme()
	var box: Array[Recipe] = Shells.recipes(3)
	for index: int in 12:
		board.add(index % 3, 4.0 + float(index) * 3.0, index % 5, 1)
	night.take(board, box)
	return night


func _game(runner: GdUnitSceneRunner) -> Game:
	return runner.scene() as Game
