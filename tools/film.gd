extends Node
## Plays short scenes of the real game for the store: trailer, loops and screenshots. Everything
## goes through the same screens and the same input as a player's game.
##
## With the movie writer of the engine every take is a film with a fixed 60 frames a second, however
## slow this machine is: tools\film.cmd heart. A list next to the film says at which frame what
## happens, and store/trailer.py cuts by it. "still" pictures are written as PNG on the way.
##   heart    the last stars of a heart, and the heart over the bay
##   ada      a commission from the first word to the thanks
##   craft    one shell from the empty bowl to its test flight, with mouse and keys
##   people   what three others ask for                  store   along the shelves
##   board    a programme is put together                show    midsummer, fired by hand
##   ice      the longest night, over the frozen bay     bay     the open bay and the replay
##   plates   the bay and single bursts for the capsules, larger than the screen

const OUT: String = "res://out/film"
const SAVE_PATH: String = "user://film_save.json"
const TAKES: PackedStringArray = [
	"heart", "ada", "craft", "people", "store", "board", "show", "ice", "bay", "plates"
]

## Frames in which the last sounds are given back. They lie behind the mark at which films are cut.
const LAST_FRAMES: int = 6

var argument: String = "heart"

var _marks: Dictionary[String, int] = {}
var _hands: PlayerHands = PlayerHands.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	Settings.use_path("user://film_settings.cfg")
	Settings.set_language("en")
	Settings.data.light_notice_seen = true
	Settings.set_quality(FireworkSky.Quality.HIGH)
	Save.use_path(SAVE_PATH)
	# The trailer has its own music, and one piece cannot be cut into another.
	AudioServer.set_bus_mute(AudioServer.get_bus_index(&"Music"), true)
	add_child(_hands)
	if not TAKES.has(argument):
		push_error("no take %s" % argument)
		get_tree().quit(1)
		return
	var takes: FilmTakes = FilmTakes.new(_hands, mark, still)
	await takes.play(argument)
	mark("end")
	_write_marks()
	Audio.stop_everything()
	for frame: int in LAST_FRAMES:
		await get_tree().process_frame
	get_tree().quit(0 if takes.eyes.is_fine() else 1)


## Remembers the frame at which something happens.
func mark(what: String) -> void:
	var name: String = what
	var again: int = 2
	while _marks.has(name):
		name = "%s_%d" % [what, again]
		again += 1
	_marks[name] = Engine.get_process_frames()
	print("FILM %s %d" % [name, _marks[name]])


## Keeps the picture as it is on the screen.
func still(what: String) -> void:
	await RenderingServer.frame_post_draw
	var image: Image = get_viewport().get_texture().get_image()
	image.convert(Image.FORMAT_RGB8)
	image.save_png(ProjectSettings.globalize_path("%s/still_%s.png" % [OUT, what]))


func _write_marks() -> void:
	var file: FileAccess = FileAccess.open("%s/%s.json" % [OUT, argument], FileAccess.WRITE)
	file.store_string(JSON.stringify(_marks, "\t", false))
