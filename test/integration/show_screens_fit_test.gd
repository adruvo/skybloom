extends GdUnitTestSuite
## The screens around a show at every size of the interface, in both languages, on a wide screen and
## on that of a Steam Deck: every button and every word lies on the screen, nothing covers anything
## and no text is cut. The sizes change while the screen is open, as they do in the settings.

const GAME: String = "res://src/game/game.tscn"
const SCALES: Array[float] = [1.0, 1.1, 1.25, 1.3, 1.5]
const WINDOWS: Array[Vector2i] = [Vector2i(1920, 1080), Vector2i(1280, 800)]
## Edges may touch.
const SLACK: float = 2.0

var _dir: String
var _window: Vector2i
var _runner: GdUnitSceneRunner


func before() -> void:
	_window = get_window().size
	_dir = create_temp_dir("show_screens_fit")
	Settings.use_path(_dir.path_join("settings.cfg"))
	Settings.set_reduced_motion(true)
	Save.use_path(_dir.path_join("save.json"))


func before_test() -> void:
	SceneRouter.to_bay = false
	Save.data = SaveMigrations.defaults()
	InputHints.set_device(InputGlyphs.Device.MOUSE)


func after_test() -> void:
	SceneRouter.to_bay = false
	get_tree().paused = false
	Settings.set_ui_scale(1.0)
	TranslationServer.set_locale("en")


func after() -> void:
	InputHints.set_device(InputGlyphs.Device.KEYBOARD)
	Settings.set_reduced_motion(false)
	get_window().size = _window


## The whole story behind it and a full programme for a night.
func _story(show: String, phase: Campaign.Phase) -> Campaign:
	var story: Campaign = LastShow.story()
	story.evening = Calendar.evening_of(show)
	story.programme = story.new_programme()
	ShowComposer.compose(story.programme, story.show_recipes())
	story.phase = phase
	return story


func _open(story: Campaign) -> Game:
	Save.data["story"] = story.to_dict()
	_runner = scene_runner(GAME)
	await _runner.simulate_frames(3)
	return _runner.scene() as Game


## Everything on time, a moment before the harbour answers.
func _fire_all(run: ShowRun, programme: ShowProgramme) -> void:
	var late: PackedFloat32Array = PackedFloat32Array()
	late.resize(programme.cues.size())
	run.recall(programme, late)
	run.time = run.dark_at() - FinaleAnswer.bloom().burst_at + FinaleAnswer.PAUSE - 0.01


func test_the_board() -> void:
	for locale: String in ["en", "sk"]:
		TranslationServer.set_locale(locale)
		var room: Game = await _open(_story("MIDSUMMER", Campaign.Phase.SHOW_PLAN))
		var stage: PlanStage = room.stage
		await _assert_fits(stage, locale + " board")
		stage.board.choose(_longest_name(room.campaign.show_recipes()))
		stage.board.begin_passage(64.0)
		await _assert_fits(stage, locale + " board with a long name")
		stage._toggle_preview()
		await _assert_fits(stage, locale + " trial")


func test_the_night_and_its_result() -> void:
	for locale: String in ["en", "sk"]:
		TranslationServer.set_locale(locale)
		var story: Campaign = _story("MIDSUMMER", Campaign.Phase.SHOW_PLAN)
		var room: Game = await _open(story)
		room.campaign.by_hand = true
		room.campaign.go_on()
		await _runner.simulate_frames(2)
		var stage: ShowStage = room.stage
		_fire_all(stage.run, room.campaign.programme)
		await _runner.simulate_frames(4)
		assert_int(stage.answer.kind).is_equal(FinaleAnswer.Kind.THREE)
		assert_object(stage.find_child("Answer", true, false)).is_not_null()
		await _assert_fits(stage, locale + " answer")
		room.campaign.finish_show(stage.run)
		await _runner.simulate_frames(2)
		assert_object(room.stage).is_instanceof(ResultStage)
		await _assert_fits(room.stage, locale + " result")


func test_the_credits() -> void:
	for locale: String in ["en", "sk"]:
		TranslationServer.set_locale(locale)
		var story: Campaign = _story("MIDSUMMER", Campaign.Phase.CREDITS)
		var room: Game = await _open(story)
		var stage: CreditsStage = room.stage
		stage._send(story.recipes[_longest_name(story.recipes)])
		await _assert_fits(stage, locale + " credits")
		stage._close()
		await _assert_fits(stage, locale + " end")


func test_the_kept_shows() -> void:
	for locale: String in ["en", "sk"]:
		TranslationServer.set_locale(locale)
		var story: Campaign = PlayedShows.story()
		Save.data["bay"] = OpenBay.opened_by(story, {})
		SceneRouter.to_bay = true
		var room: Game = await _open(story)
		(room.stage as BayStage)._open_page(true)
		await _assert_fits(room.stage, locale + " shows of the bay")
		SceneRouter.to_bay = false
		story.phase = Campaign.Phase.WEEK_END
		room = await _open(story)
		room.open_notebook()
		await _runner.simulate_frames(2)
		var book: Notebook = get_tree().root.find_child("NotebookOverlay", true, false)
		book._show_tab(Notebook.Tab.SHOWS)
		await _assert_fits(book, locale + " notebook")
		get_tree().paused = false


func _longest_name(recipes: Array[Recipe]) -> int:
	var result: int = 0
	for index: int in recipes.size():
		if tr(recipes[index].name_key()).length() > tr(recipes[result].name_key()).length():
			result = index
	return result


func _assert_fits(screen: Node, where: String) -> void:
	for window: Vector2i in WINDOWS:
		get_window().size = window
		for scale: float in SCALES:
			Settings.set_ui_scale(scale)
			await _runner.simulate_frames(4)
			var place: String = "%s, %s at %d %%" % [where, window, roundi(scale * 100.0)]
			(
				assert_array(_faults(screen))
				. override_failure_message("%s:\n%s" % [place, "\n".join(_faults(screen))])
				. is_empty()
			)
	Settings.set_ui_scale(1.0)
	get_window().size = WINDOWS[0]
	await _runner.simulate_frames(2)


## Everything wrong with what is on the screen now.
func _faults(screen: Node) -> PackedStringArray:
	var result: PackedStringArray = PackedStringArray()
	var parts: Array[Control] = []
	for node: Node in screen.find_children("*", "Control", true, false):
		var part: Control = node
		if _is_seen(part) and _area(part).has_area():
			parts.append(part)
	for part: Control in parts:
		if not part.get_viewport_rect().grow(SLACK).encloses(_area(part)):
			result.append("%s leaves the screen: %s" % [_name(part), _area(part)])
		var least: Vector2 = part.get_combined_minimum_size()
		if part.size.x + SLACK < least.x or part.size.y + SLACK < least.y:
			result.append("%s is cut: %s of %s" % [_name(part), part.size, least])
	for one: int in parts.size():
		for other: int in range(one + 1, parts.size()):
			var both: Rect2 = _area(parts[one]).intersection(_area(parts[other]))
			if both.size.x > SLACK and both.size.y > SLACK:
				if not parts[one].is_ancestor_of(parts[other]):
					result.append(
						"%s covers %s: %s" % [_name(parts[other]), _name(parts[one]), both]
					)
	return result


## What is read, pressed or looked at. Papers and rows only hold these.
func _is_seen(part: Control) -> bool:
	if not part.is_visible_in_tree():
		return false
	if part is Label:
		return not (part as Label).text.is_empty()
	return part is Button or part is PlanBoard or part is PlanCards or part is GlyphIcon


## Its place on the screen, without what a scroll hides.
func _area(part: Control) -> Rect2:
	var result: Rect2 = part.get_global_rect()
	var above: Node = part.get_parent()
	while above is Control:
		if above is ScrollContainer:
			result = result.intersection((above as Control).get_global_rect())
		above = above.get_parent()
	return result


func _name(part: Control) -> String:
	if part is Label:
		return '"%s"' % (part as Label).text.left(40)
	if part is Button:
		return "[%s]" % (part as Button).text
	return str(part)
