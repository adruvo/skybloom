class_name DevTools
extends RefCounted
## Starts development tools from user command line arguments (after "--"):
##   --autoplay=week    plays the first week with real input, screenshots (tools/autoplay.gd)
##   --bench=all        frame times of the finale (tools/bench.gd)
##   --flashes=calm     counts flashes of the finale (tools/flash_check.gd)
##   --lab=families     pictures of one part of the look (tools/look_lab.gd)
##   --film=heart       a scene for the trailer and the store pictures (tools/film.gd)
##   --start=patient    how long the menu and "Continue" take (tools/start_bench.gd)
## The tools folder is not in release exports, so those ignore these arguments.

const TOOLS: Dictionary[String, String] = {
	"--autoplay": "res://tools/autoplay.gd",
	"--bench": "res://tools/bench.gd",
	"--flashes": "res://tools/flash_check.gd",
	"--lab": "res://tools/look_lab.gd",
	"--film": "res://tools/film.gd",
	"--start": "res://tools/start_bench.gd",
}

## Tests set this so a window that loses focus does not open the pause menu mid-test.
static var force_automated: bool = false


## Value of "--name=value" in the arguments, "" when absent. "--name" alone gives "1".
static func argument(arguments: PackedStringArray, name: String) -> String:
	for raw: String in arguments:
		if raw == name:
			return "1"
		if raw.begins_with(name + "="):
			return raw.substr(name.length() + 1)
	return ""


## True when a script drives the game instead of a player: a dev tool from the command
## line, or a test that set force_automated. The game then does not pause itself when
## the window loses focus.
static func is_automated() -> bool:
	if force_automated:
		return true
	var arguments: PackedStringArray = OS.get_cmdline_user_args()
	for flag: String in TOOLS:
		if not argument(arguments, flag).is_empty():
			return true
	return false


## True when no person plays: a dev tool, or a tree that is a script of its own (the test runner
## and every tool started with -s).
static func is_scripted(tree: SceneTree) -> bool:
	return is_automated() or tree.get_script() != null


## Runs from the project open a window that does not take the keyboard away from whoever is
## working on this computer (see no_focus in project.godot). A person who plays gets it.
static func take_focus(window: Window) -> void:
	if is_automated() or not window.unfocusable:
		return
	window.unfocusable = false
	window.grab_focus()


static func attach_if_requested(host: Node) -> void:
	var arguments: PackedStringArray = OS.get_cmdline_user_args()
	for flag: String in TOOLS:
		var value: String = argument(arguments, flag)
		if value.is_empty() or not ResourceLoader.exists(TOOLS[flag]):
			continue
		var script: GDScript = load(TOOLS[flag])
		var tool_node: Node = script.new()
		tool_node.set("argument", value)
		host.add_child.call_deferred(tool_node)
