extends Node
## Measures how much the finale flashes, frame by frame, with the definition of WCAG 2.3.1:
## a flash is a pair of opposing changes of a tenth of full luminance with the darker side
## below 0.8. More than three in one second over an area of about 2.8 percent of the picture
## (a quarter of ten degrees of sight) can cause seizures.
##
## Run: tools\flash_check.cmd calm   (or normal). Exit code 1 when calm is over the limit.

const COLUMNS: int = 48
const ROWS: int = 27
const FRAMES_PER_SECOND: int = 30
const FROM: float = 6.0
const UNTIL: float = 16.0
const CHANGE: float = 0.1
const DARK: float = 0.8
const MOST_FLASHES: int = 3
const MOST_AREA: float = 0.028
const WARMUP: int = 30

var argument: String = ""

var _bay: Bay
var _frame: int = 0
## Per cell: last turning point, direction of the last change, frames of opposing changes.
var _turn: PackedFloat32Array = PackedFloat32Array()
var _way: PackedInt32Array = PackedInt32Array()
var _changes: Array[PackedInt32Array] = []
var _worst_area: float = 0.0
var _worst_count: int = 0


func _ready() -> void:
	get_tree().current_scene.queue_free()
	Settings.use_path("user://flash_check.cfg")
	Settings.set_photosensitive(argument == "calm")
	_bay = Bay.new()
	add_child(_bay)
	_bay.sky.calm = argument == "calm"
	var rig: CameraRig = CameraRig.new()
	add_child(rig)
	rig.cut_to("pier")
	rig.camera.make_current()
	Finale.launch(_bay.sky, 60)
	_turn.resize(COLUMNS * ROWS)
	_way.resize(COLUMNS * ROWS)
	for cell: int in COLUMNS * ROWS:
		_changes.append(PackedInt32Array())
	_run()


func _run() -> void:
	var frames: int = int((UNTIL - FROM) * float(FRAMES_PER_SECOND))
	for frame: int in frames + WARMUP:
		_frame = frame - WARMUP
		_bay.set_time(FROM + float(maxi(_frame, 0)) / float(FRAMES_PER_SECOND))
		await RenderingServer.frame_post_draw
		if _frame >= 0:
			_look(get_viewport().get_texture().get_image())
	var over: bool = _worst_area > MOST_AREA
	print(
		(
			"FLASHES %s: at most %d in a second in one place, area over the limit %.2f %% (%s)"
			% [argument, _worst_count, _worst_area * 100.0, "too much" if over else "fine"]
		)
	)
	get_tree().quit(1 if over and argument == "calm" else 0)


func _look(picture: Image) -> void:
	picture.resize(COLUMNS, ROWS, Image.INTERPOLATE_TRILINEAR)
	var flashing: int = 0
	for cell: int in COLUMNS * ROWS:
		@warning_ignore("integer_division")
		var colour: Color = picture.get_pixel(cell % COLUMNS, cell / COLUMNS)
		_follow(cell, colour.srgb_to_linear().get_luminance())
		var recent: int = 0
		for at: int in _changes[cell]:
			if at > _frame - FRAMES_PER_SECOND:
				recent += 1
		@warning_ignore("integer_division")
		var flashes: int = recent / 2
		_worst_count = maxi(_worst_count, flashes)
		if flashes > MOST_FLASHES:
			flashing += 1
	_worst_area = maxf(_worst_area, float(flashing) / float(COLUMNS * ROWS))


## Keeps the last extreme and notes every opposing change that is large enough.
func _follow(cell: int, level: float) -> void:
	var last: float = _turn[cell]
	var way: int = _way[cell]
	var change: float = level - last
	if (way >= 0 and change > 0.0) or (way <= 0 and change < 0.0):
		if absf(change) < CHANGE and way == 0:
			return
		_turn[cell] = level
		_way[cell] = 1 if change > 0.0 else -1
		return
	if absf(change) >= CHANGE and minf(level, last) < DARK:
		_turn[cell] = level
		_way[cell] = -way
		_changes[cell].append(_frame)
