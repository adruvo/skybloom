extends GdUnitTestSuite
## Nothing that must be read or pressed may lie outside of the screen, in both languages and
## with the biggest interface.

const GAME: String = "res://src/game/game.tscn"

var _dir: String
var _window: Vector2i


func before() -> void:
	# Without a display the window is a small square, which no screen is.
	_window = get_window().size
	get_window().size = Vector2i(1920, 1080)
	_dir = create_temp_dir("screens_fit")
	Settings.use_path(_dir.path_join("settings.cfg"))
	Settings.set_reduced_motion(true)
	Save.use_path(_dir.path_join("save.json"))


func after() -> void:
	Settings.set_reduced_motion(false)
	Settings.set_ui_scale(1.0)
	TranslationServer.set_locale("en")
	get_tree().paused = false
	get_window().size = _window


func after_test() -> void:
	Settings.set_ui_scale(1.0)
	TranslationServer.set_locale("en")


func _letter(title: String, text: String) -> Letter:
	var screen: Control = auto_free(Control.new())
	add_child(screen)
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var letter: Letter = Letter.new(title, text, PageStage.MARGIN)
	if text.begins_with("PAGE_"):
		letter.add_heading(Ui.label("PAGE_CLOSE", &"InkDimLabel"))
	letter.add_button(Ui.button("PAGE_CLOSE", letter.queue_free, &"PaperButton"))
	Ui.place(screen, letter, Ui.END, Ui.MIDDLE, PageStage.MARGIN)
	return letter


func _long_texts() -> Array[PackedStringArray]:
	var result: Array[PackedStringArray] = []
	for evening: int in Calendar.size():
		var page: String = Calendar.page(evening)
		result.append(PackedStringArray([page + "_TITLE", page + "_TEXT"]))
		var show: String = Calendar.show_of(evening)
		if show.is_empty():
			continue
		var parts: PackedStringArray = ["AFTER_TEXT"]
		if Shows.is_optional(show):
			parts.append("SKIPPED")
		for part: String in parts:
			result.append(
				PackedStringArray([Shows.text_key(show, "AFTER_TITLE"), Shows.text_key(show, part)])
			)
	return result


func test_every_letter_of_the_story_is_seen_whole() -> void:
	for locale: String in GameConfig.SUPPORTED_LOCALES:
		TranslationServer.set_locale(locale)
		for keys: PackedStringArray in _long_texts():
			var letter: Letter = _letter(keys[0], keys[1])
			await await_idle_frame()
			await await_idle_frame()
			var area: Rect2 = letter.get_viewport_rect()
			(
				assert_bool(area.encloses(letter.get_global_rect()))
				. override_failure_message("%s %s leaves the screen" % [locale, keys[1]])
				. is_true()
			)
			(
				assert_bool(letter.scroll.is_cut())
				. override_failure_message("%s %s is cut" % [locale, keys[1]])
				. is_false()
			)
			letter.get_parent().get_parent().free()


func test_a_letter_longer_than_the_screen_scrolls_with_keys() -> void:
	Settings.set_ui_scale(SettingsData.UI_SCALE_MAX)
	var letter: Letter = _letter("PAGE_2_TITLE", "PAGE_2_TEXT")
	await await_idle_frame()
	await await_idle_frame()
	assert_bool(letter.get_viewport_rect().encloses(letter.get_global_rect())).is_true()
	assert_bool(letter.scroll.is_cut()).is_true()
	Input.action_press(&"ui_down")
	await get_tree().create_timer(0.3).timeout
	Input.action_release(&"ui_down")
	assert_int(letter.scroll.scroll_vertical).is_greater(0)


func test_buttons_of_every_phase_stay_on_the_biggest_interface() -> void:
	Settings.set_ui_scale(SettingsData.UI_SCALE_MAX)
	var story: Campaign = Campaign.new()
	story.recipes = Shells.recipes(12)
	for name: String in ["MARTA_OVEN", "ADA_JONAS"]:
		story.verdicts[name] = WishJudge.judge(Wishes.find(name), story.recipes[0].traits())
	for phase: int in [
		Campaign.Phase.PAGE,
		Campaign.Phase.VISIT,
		Campaign.Phase.BENCH,
		Campaign.Phase.REACTION,
		Campaign.Phase.SHOW_PLAN,
		Campaign.Phase.SHOW_RESULT,
		Campaign.Phase.WEEK_END,
	]:
		story.phase = phase as Campaign.Phase
		story.evening = Calendar.WEEK - 1 if phase >= Campaign.Phase.SHOW_PLAN else 0
		Save.data["story"] = story.to_dict()
		var runner: GdUnitSceneRunner = scene_runner(GAME)
		await runner.simulate_frames(4)
		_assert_buttons_inside(runner.scene(), "phase %d" % phase)
		if phase == Campaign.Phase.VISIT:
			(runner.scene() as Game).open_notebook()
			await runner.simulate_frames(3)
			_assert_buttons_inside(runner.scene(), "notebook")
			get_tree().paused = false


## Both boards of the open bay, the replay and the last page of the demo.
func test_the_bay_fits_on_the_biggest_interface() -> void:
	Settings.set_ui_scale(SettingsData.UI_SCALE_MAX)
	var story: Campaign = Campaign.new()
	story.recipes = Shells.recipes(12)
	Save.data["story"] = story.to_dict()
	Save.data["bay"] = OpenBay.opened_by(story, {})
	for locale: String in GameConfig.SUPPORTED_LOCALES:
		TranslationServer.set_locale(locale)
		SceneRouter.to_bay = true
		var runner: GdUnitSceneRunner = scene_runner(GAME)
		await runner.simulate_frames(4)
		_assert_buttons_inside(runner.scene(), locale + " box")
		var stage: BayStage = (runner.scene() as Game).stage
		stage._open_page(true)
		await runner.simulate_frames(3)
		_assert_buttons_inside(runner.scene(), locale + " shows")
		SceneRouter.to_bay = false
		var tape: ShowTape = ShowTape.of_programme(_one_shell(), story.recipes, Shows.Place.PIER)
		var replay: Replay = Replay.new((runner.scene() as Game).world, tape)
		stage.overlay_wanted.emit(replay)
		await runner.simulate_frames(3)
		_assert_buttons_inside(replay, locale + " replay")
		replay.queue_free()
		await runner.simulate_frames(2)
		var end: DemoEndStage = auto_free(DemoEndStage.new((runner.scene() as Game).world, story))
		stage.add_sibling(end)
		await runner.simulate_frames(3)
		_assert_buttons_inside(end, locale + " demo")


func _one_shell() -> ShowProgramme:
	var board: ShowProgramme = Shows.programme("FIRST_LIGHT")
	board.add(0, 6.0, 0, 1)
	return board


func _assert_buttons_inside(screen: Node, where: String) -> void:
	for node: Node in screen.find_children("*", "Button", true, false):
		var button: Button = node
		if not button.is_visible_in_tree():
			continue
		var area: Rect2 = button.get_viewport_rect().grow(1.0)
		(
			assert_bool(area.encloses(button.get_global_rect()))
			. override_failure_message(
				"%s: %s at %s, screen %s" % [where, button.text, button.get_global_rect(), area]
			)
			. is_true()
		)
