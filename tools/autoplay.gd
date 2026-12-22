extends Node
## Scripted visual playtest with real input events. Saves a PNG of every screen to
## out/autoplay/. "week" walks menu -> settings -> the whole first week -> menu, "story" the
## same with all evenings there are, "resume" goes on where a story run stopped, "smoke" stops
## after the first commission is on the bench.
## Needs a real window (not --headless), screenshots come from the rendered viewport.
##
## Run: tools\autoplay.cmd            (or: godot --path . -- --autoplay=week)
## Exit code 0 means every step saw the screen it expected.

const OUT_DIR: String = "res://out/autoplay"
## Seconds until the bot gives up: with a graphics card, and without one.
const LONGEST: float = 1500.0
const LONGEST_ON_PROCESSOR: float = 20000.0
const LONGEST_STORY: float = 14000.0
## Longest wait for a screen. Without a graphics card one picture takes a second, and the first
## one of a new place much longer.
const PATIENCE: float = 30.0
const PATIENCE_ON_PROCESSOR: float = 300.0
const SETTINGS_PATH: String = "user://autoplay_settings.cfg"
const SAVE_PATH: String = "user://autoplay_save.json"

## Scenario name from --autoplay=NAME: week, story, resume or smoke.
var argument: String = "week"

var _hands: PlayerHands = PlayerHands.new()
var _shot_index: int = 0
var _patience: float = PATIENCE
var _failed: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	# Keeps Godot from importing the screenshots as project assets.
	FileAccess.open("res://out/.gdignore", FileAccess.WRITE).close()
	# Never touch the developer's real settings and save.
	var old: PackedStringArray = [SETTINGS_PATH]
	if argument != "resume":
		old.append_array([SAVE_PATH, SAVE_PATH + ".bak"])
		# Pictures of two runs in one folder show a game that never was.
		for picture: String in DirAccess.get_files_at(OUT_DIR):
			old.append(OUT_DIR.path_join(picture))
	for path: String in old:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	Settings.use_path(SETTINGS_PATH)
	Settings.set_language("en")
	# Build servers draw on the processor, where a frame at high quality takes seconds.
	var longest: float = LONGEST_STORY if _is_long() else LONGEST
	if RenderingServer.get_video_adapter_type() == RenderingDevice.DEVICE_TYPE_CPU:
		Settings.set_quality(FireworkSky.Quality.LOW)
		longest = LONGEST_ON_PROCESSOR
		_patience = PATIENCE_ON_PROCESSOR
	Save.use_path(SAVE_PATH)
	# The menu was built with the save of this machine; it has to look again.
	SceneRouter.go_to_menu()
	add_child(_hands)
	get_tree().create_timer(longest).timeout.connect(_give_up)
	await _menu()
	if _failed:
		get_tree().quit(1)
		return
	if argument == "smoke":
		await _first_minutes()
	else:
		var player: WeekPlayer = WeekPlayer.new(_hands, _shot)
		if _is_long():
			player.evenings = Calendar.size()
		await player.play()
		_failed = _failed or not player.eyes.is_fine()
		if not _failed:
			await _hands.click_button(get_tree().current_scene, "PAUSE_TO_MENU")
	if not _failed:
		await _leave()
	if _failed:
		get_tree().quit(1)


func _is_long() -> bool:
	return argument in ["story", "resume"]


func _give_up() -> void:
	_fail("still running, gave up")
	get_tree().quit(2)


func _menu() -> void:
	await _hands.wait(1.5)
	await _expect_scene("MainMenu")
	await _expect_node("ConfirmDialog")
	await _shot("light_notice")
	await _hands.key(KEY_ENTER)
	await _hands.wait(2.0)
	await _shot("menu")
	if argument == "resume":
		await _hands.key(KEY_ENTER)
		await _hands.wait(1.6)
		await _expect_scene("Game")
		return
	await _hands.key(KEY_DOWN)
	await _hands.pad(JOY_BUTTON_DPAD_DOWN)
	await _hands.pad(JOY_BUTTON_DPAD_UP)
	await _shot("menu_gamepad_hints")
	await _hands.key(KEY_ENTER)
	await _hands.wait(0.5)
	await _expect_node("SettingsScreen")
	await _shot("settings")
	# Every key press is two frames, and without a graphics card a frame takes seconds.
	if argument == "week":
		for part: String in ["accessibility", "controls"]:
			for step: int in 12:
				await _hands.key(KEY_DOWN)
			await _shot("settings_" + part)
	await _hands.key(KEY_ESCAPE)
	await _hands.wait(0.5)
	await _hands.key(KEY_UP)
	await _hands.key(KEY_ENTER)
	await _hands.wait(1.6)
	await _expect_scene("Game")


## Page, visit, bench, pause: enough to see that a build draws and answers.
func _first_minutes() -> void:
	await _hands.wait(1.5)
	await _shot("page")
	await _hands.key(KEY_ENTER)
	await _hands.wait(1.5)
	await _expect_rest()
	await _shot("visit")
	for step: int in 8:
		await _hands.key(KEY_ENTER)
	await _hands.wait(1.5)
	await _expect_node("BenchHud")
	await _expect_rest()
	await _shot("bench")
	await _hands.key(KEY_ESCAPE)
	await _hands.wait(0.5)
	await _expect_node("PauseMenu")
	await _shot("pause")
	await _hands.key(KEY_DOWN)
	await _hands.key(KEY_DOWN)
	await _hands.key(KEY_ENTER)
	await _hands.wait(0.5)
	await _expect_node("ConfirmDialog")
	await _hands.key(KEY_RIGHT)
	await _hands.key(KEY_ENTER)


## Back in the menu the story can be continued; then the game closes.
func _leave() -> void:
	await _hands.wait(1.6)
	await _expect_scene("MainMenu")
	await _shot("menu_continue")
	await _hands.key(KEY_ESCAPE)
	await _hands.wait(0.5)
	await _expect_node("ConfirmDialog")
	if _failed:
		return
	print("AUTOPLAY OK: %d screenshots in %s" % [_shot_index, OUT_DIR])
	await _hands.key(KEY_RIGHT)
	await _hands.key(KEY_ENTER)


func _shot(label: String) -> void:
	await RenderingServer.frame_post_draw
	var image: Image = get_viewport().get_texture().get_image()
	_shot_index += 1
	var file: String = "%s/%02d_%s.png" % [OUT_DIR, _shot_index, label]
	var error: Error = image.save_png(ProjectSettings.globalize_path(file))
	if error != OK:
		_fail("cannot save %s" % file)


func _expect_scene(scene_name: String) -> void:
	var there: Callable = func() -> bool:
		var scene: Node = get_tree().current_scene
		return scene != null and scene.name == scene_name and not SceneRouter.is_transitioning
	if not await _hands.until(there, _patience):
		_fail("expected scene %s" % scene_name)


func _expect_node(node_name: String) -> void:
	var there: Callable = func() -> bool:
		var scene: Node = get_tree().current_scene
		return scene != null and scene.find_child(node_name, true, false) != null
	if not await _hands.until(there, _patience):
		_fail("expected node %s on screen" % node_name)


## A picture taken on the way from one place to the next shows neither of them.
func _expect_rest() -> void:
	var still: Callable = func() -> bool:
		var game: Game = get_tree().current_scene as Game
		return game != null and not game.world.rig.is_gliding()
	if not await _hands.until(still, _patience):
		_fail("the camera never came to rest")


func _fail(message: String) -> void:
	_failed = true
	printerr("AUTOPLAY FAIL: %s" % message)
