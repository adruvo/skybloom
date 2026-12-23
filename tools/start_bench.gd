extends Node
## How long a player waits: from the start of the program to a menu that answers and to the bay
## behind it, and from "Continue" to a workshop in which something can be done.
##
## Run: tools\start_bench.cmd [hasty]             (or: godot --path . -- --start=patient)
## "patient" presses when the other thread has read everything, "hasty" as soon as the bay is there.

const SETTINGS_PATH: String = "user://start_bench.cfg"
const SAVE_PATH: String = "user://start_bench.json"
## A frame of this many seconds or more is told on its own.
const LONG_FRAME: float = 0.04

var argument: String = ""

var _before: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_process(false)
	for path: String in [SAVE_PATH, SAVE_PATH + ".bak"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	Settings.use_path(SETTINGS_PATH)
	Settings.answer_light_notice(false)
	Save.use_path(SAVE_PATH)
	var story: Campaign = Campaign.new()
	story.phase = Campaign.Phase.BENCH
	Save.data["story"] = story.to_dict()
	await get_tree().process_frame
	print("START menu after %d ms" % Time.get_ticks_msec())
	var sky: MenuSky = get_tree().current_scene.find_children("*", "MenuSky", true, false)[0]
	await sky.opened
	print("START bay behind the menu after %d ms" % Time.get_ticks_msec())
	if argument != "hasty":
		await get_tree().create_timer(3.0).timeout
		while not Depot.is_quiet():
			await get_tree().process_frame
		print("START everything read after %d ms" % Time.get_ticks_msec())
	await _continue()
	get_tree().quit()


func _continue() -> void:
	var pressed: int = Time.get_ticks_msec()
	_before = pressed
	set_process(true)
	SceneRouter.go_to_game()
	await get_tree().scene_changed
	print("START the game is there %d ms after Continue" % (Time.get_ticks_msec() - pressed))
	await RenderingServer.frame_post_draw
	print("START first picture %d ms after Continue" % (Time.get_ticks_msec() - pressed))
	await SceneRouter.scene_changed
	print("START the workshop answers %d ms after Continue" % (Time.get_ticks_msec() - pressed))


func _process(_delta: float) -> void:
	var now: int = Time.get_ticks_msec()
	if float(now - _before) >= LONG_FRAME * 1000.0:
		print("START a frame of %d ms" % (now - _before))
	_before = now
