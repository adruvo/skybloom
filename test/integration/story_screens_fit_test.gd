extends GdUnitTestSuite
## Every screen of the story and the menu at every size of the interface, in every language, on a
## wide screen and on that of a Steam Deck. The sizes change while the screen is open, as they do
## in the settings.

const GAME: String = "res://src/game/game.tscn"
const SETTINGS: PackedScene = preload("res://src/ui/settings/settings_screen.tscn")
const MENU: String = "res://src/ui/main_menu/main_menu.tscn"
## Commissions with the longest slip, a drawing beside the words, or the most to read on the card.
const WORDY: PackedStringArray = ["ODA_SIGNAL", "ANSELM_PHOTO", "LENE_SEVEN", "CASIMIR_THOUSAND"]

var _dir: String
var _window: Vector2i
var _runner: GdUnitSceneRunner
var _faults: PackedStringArray = PackedStringArray()


func before() -> void:
	_window = get_window().size
	_dir = create_temp_dir("story_screens_fit")
	Settings.use_path(_dir.path_join("settings.cfg"))
	Settings.set_reduced_motion(true)
	Settings.answer_light_notice(false)
	Save.use_path(_dir.path_join("save.json"))


func before_test() -> void:
	SceneRouter.to_bay = false
	Save.data = SaveMigrations.defaults()
	_faults.clear()


func after_test() -> void:
	get_tree().paused = false
	Settings.set_ui_scale(1.0)
	TranslationServer.set_locale("en")


func after() -> void:
	Settings.set_reduced_motion(false)
	get_window().size = _window


func _open(story: Campaign) -> Game:
	Save.data["story"] = story.to_dict()
	_runner = scene_runner(GAME)
	await _runner.simulate_frames(3)
	return _runner.scene() as Game


## A story that stands at a commission, with everything before it done and every machine bought.
func _story_at(id: String, phase: Campaign.Phase) -> Campaign:
	var story: Campaign = Campaign.new()
	for evening: int in Calendar.size():
		var place: int = Calendar.visits(evening).find(id)
		if place >= 0:
			story.evening = evening
			story.visit = place
	for wish_id: String in ["LENE_SEVEN", "MARTA_OVEN"]:
		story.verdicts[wish_id] = Verdict.new()
	story.recipes = Shells.recipes(12)
	for kind: int in Catalogue.kinds(story.evening):
		story.stock.add_stars(kind, Catalogue.BAG)
	for casing: int in Catalogue.casings(story.evening):
		story.stock.add_casings(casing, 1)
	BenchSetup.open(story)
	story.phase = phase
	return story


func test_the_talk_and_the_store() -> void:
	for id: String in WORDY:
		var room: Game = await _open(_story_at(id, Campaign.Phase.VISIT))
		await _look_at(room.stage, "visit " + id)
	var shop: Game = await _open(_story_at("LENE_SEVEN", Campaign.Phase.SHOP))
	await _look_at(shop.stage, "store at night")
	var bench: Game = await _open(_story_at("CASIMIR_THOUSAND", Campaign.Phase.BENCH))
	(bench.stage as BenchStage)._on_store()
	await _runner.simulate_frames(3)
	await _look_at(get_tree().root.find_child("ShopOverlay", true, false), "store from the bench")
	_assert_clean()


func test_every_step_of_the_bench() -> void:
	for id: String in WORDY:
		var room: Game = await _open(_story_at(id, Campaign.Phase.BENCH))
		var bench: BenchState = room.campaign.bench
		var hud: BenchHud = (room.stage as BenchStage).hud
		await _look_at(hud, id + " casing")
		bench.advance()
		var kind: int = bench.stock.stars.keys()[0]
		for place: Vector2 in PlanPacker.circle_places(9, bench.design.casing):
			bench.lay(Catalogue.Tool.HAND, BenchGeometry.Layer.PLATE, place, kind)
		await _look_at(hud, id + " stars")
		bench.advance()
		bench.pour_charge(0.4)
		await _look_at(hud, id + " charge")
		bench.advance()
		await _look_at(hud, id + " close")
		bench.close()
		await _look_at(hud, id + " wrap")
		bench.wrap()
		bench.advance()
		await _look_at(hud, id + " fuse")
		bench.advance()
		hud.show_flight(BloomAnalyser.measure(BloomBuilder.build(bench.design)))
		await _look_at(hud, id + " ready")
	_assert_clean()


func test_the_answer_of_the_customer() -> void:
	for id: String in WORDY:
		var story: Campaign = _story_at(id, Campaign.Phase.BENCH)
		var design: ShellDesign = PlanPacker.pack(KnownPlans.of("MARTA_OVEN")).design
		story.recipes.append(Recipe.new(id, design, 0.4))
		story.verdicts[id] = WishJudge.judge(story.wish(), story.recipes[-1].traits())
		story.phase = Campaign.Phase.REACTION
		var room: Game = await _open(story)
		var stage: ReactionStage = room.stage
		stage._speak()
		for line: int in story.wish().traits.size() + 1:
			stage._on_line_started()
		await _look_at(stage, "reaction " + id)
	_assert_clean()


func test_pages_notebook_pause_and_the_end() -> void:
	for phase: Campaign.Phase in [
		Campaign.Phase.PAGE, Campaign.Phase.WEEK_END, Campaign.Phase.ENDING
	]:
		var story: Campaign = _story_at("LENE_SEVEN", phase)
		story.verdicts["LENE_SEVEN"] = WishJudge.judge(
			Wishes.find("LENE_SEVEN"), story.recipes[0].traits()
		)
		if phase == Campaign.Phase.ENDING:
			story.evening = Calendar.size() - 1
		var room: Game = await _open(story)
		await _look_at(room.stage, "phase %d" % phase)
	var book: Game = await _open(_story_at("LENE_SEVEN", Campaign.Phase.VISIT))
	book.open_notebook()
	await _runner.simulate_frames(2)
	var notebook: Notebook = get_tree().root.find_child("NotebookOverlay", true, false)
	for tab: Notebook.Tab in Notebook.Tab.values():
		notebook._show_tab(tab)
		await _look_at(notebook, "notebook %d" % tab)
	get_tree().paused = false
	book = await _open(_story_at("LENE_SEVEN", Campaign.Phase.VISIT))
	book.open_pause()
	await _runner.simulate_frames(2)
	await _look_at(get_tree().root.find_children("*", "PauseMenu", true, false)[0], "pause")
	_assert_clean()


func test_menu_and_settings() -> void:
	Save.data["story"] = _story_at("LENE_SEVEN", Campaign.Phase.VISIT).to_dict()
	_runner = scene_runner(MENU)
	await _runner.simulate_frames(4)
	await _look_at(_runner.scene(), "menu")
	var settings: SettingsScreen = SETTINGS.instantiate()
	_runner.scene().add_child(settings)
	await _runner.simulate_frames(3)
	await _look_at(settings, "settings")
	_assert_clean()


## All faults of a screen, once for every place where they show.
func _look_at(screen: Node, where: String) -> void:
	for locale: String in GameConfig.SUPPORTED_LOCALES:
		TranslationServer.set_locale(locale)
		for window: Vector2i in ScreenFit.WINDOWS:
			get_window().size = window
			for scale: float in ScreenFit.SCALES:
				Settings.set_ui_scale(scale)
				await _runner.simulate_frames(4)
				for fault: String in ScreenFit.faults(screen):
					_faults.append(
						"%s, %s, %s at %d %%: %s" % [where, locale, window, scale * 100.0, fault]
					)
	Settings.set_ui_scale(1.0)
	get_window().size = ScreenFit.WINDOWS[0]
	TranslationServer.set_locale("en")
	await _runner.simulate_frames(2)


func _assert_clean() -> void:
	(
		assert_array(Array(_faults))
		. override_failure_message("%d faults:\n%s" % [_faults.size(), "\n".join(_faults)])
		. is_empty()
	)
