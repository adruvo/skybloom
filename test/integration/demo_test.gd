extends GdUnitTestSuite
## The demo: its first week ends on a friendly page, its bay is a small one, and the full game
## goes on where it stopped.

const GAME: String = "res://src/game/game.tscn"
const MENU: String = "res://src/ui/main_menu/main_menu.tscn"

var _dir: String
var _before: Entitlements


func before() -> void:
	_dir = create_temp_dir("demo")
	_before = Platform.entitlements
	Settings.use_path(_dir.path_join("settings.cfg"))
	Settings.set_reduced_motion(true)
	Settings.data.light_notice_seen = true


func after() -> void:
	Platform.entitlements = _before
	Settings.set_reduced_motion(false)
	SceneRouter.to_bay = false


func before_test() -> void:
	Save.use_path(_dir.path_join("save.json"))
	Save.data = SaveMigrations.defaults()
	SceneRouter.to_bay = false
	_play_as(true)


func test_the_first_week_ends_on_a_page_of_its_own() -> void:
	var runner: GdUnitSceneRunner = await _after_the_first_week()
	assert_object(_game(runner).stage).is_instanceof(DemoEndStage)
	assert_object(get_viewport().gui_get_focus_owner()).is_not_null()
	SceneRouter.to_bay = true
	runner = scene_runner(GAME)
	await runner.simulate_frames(3)
	var bay: OpenBay = _game(runner).campaign
	assert_bool(bay.is_small).is_true()
	assert_int(bay.box().size()).is_equal(3)


func test_the_full_game_goes_on_from_there() -> void:
	await _after_the_first_week()
	_play_as(false)
	var runner: GdUnitSceneRunner = scene_runner(GAME)
	await runner.simulate_frames(3)
	assert_object(_game(runner).stage).is_instanceof(PageStage)
	assert_int(_game(runner).campaign.evening).is_equal(Calendar.WEEK)
	assert_int(_game(runner).campaign.recipes.size()).is_equal(3)


func test_the_full_game_opens_the_bay_after_its_own_story() -> void:
	await _after_the_first_week()
	assert_bool(await _offers_bay()).is_true()
	_play_as(false)
	assert_bool(await _offers_bay()).is_false()
	var story: Campaign = Campaign.from_dict(Fields.table(Save.data, "story"))
	Save.data["bay"] = OpenBay.opened_by(story, Fields.table(Save.data, "bay"))
	assert_bool(await _offers_bay()).is_true()
	# The demo next to the full game takes nothing away from it.
	Save.data["bay"] = OpenBay.opened_by(story, Fields.table(Save.data, "bay"), true)
	assert_bool(await _offers_bay()).is_true()


func _offers_bay() -> bool:
	var runner: GdUnitSceneRunner = scene_runner(MENU)
	await runner.simulate_frames(2)
	var bay: Button = runner.find_child("Bay")
	return bay.visible


func _after_the_first_week() -> GdUnitSceneRunner:
	var story: Campaign = Campaign.new()
	story.recipes = Shells.recipes(3)
	story.evening = Calendar.WEEK - 1
	story.phase = Campaign.Phase.WEEK_END
	Save.data["story"] = story.to_dict()
	var runner: GdUnitSceneRunner = scene_runner(GAME)
	await runner.simulate_frames(3)
	assert_object(_game(runner).stage).is_instanceof(WeekEndStage)
	_game(runner).campaign.go_on()
	await runner.simulate_frames(3)
	return runner


func _play_as(demo: bool) -> void:
	Platform.entitlements = Entitlements.new(Platform.backend, demo, {})


func _game(runner: GdUnitSceneRunner) -> Game:
	return runner.scene() as Game
