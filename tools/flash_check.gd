extends Node
## Measures how much the finale flashes, frame by frame, with the definition of WCAG 2.3.1:
## a flash is a pair of opposing changes of a tenth of full luminance with the darker side
## below 0.8. More than three in one second over an area of about 2.8 percent of the picture
## (a quarter of ten degrees of sight) can cause seizures.
##
## Calm is held to more than that: nowhere in the picture more than three in a second.
##
## Run: tools\flash_check.cmd calm   (or normal, calm:show, normal:show, calm:midsummer,
## calm:answer:show). Plays the finale of the bench, the first or the last show of the story as the
## crowd sees it, or what the harbour sends up after a finale fired well.
## Exit code 1 over the limit.

const COLUMNS: int = 48
const ROWS: int = 27
const HALVINGS: int = 5
const FRAMES_PER_SECOND: int = 30
## From and until, in seconds: the finale of the bench and the end of the first show.
const FINALE: Vector2 = Vector2(6.0, 16.0)
const SHOW: Vector2 = Vector2(48.0, 65.0)
## The three shells with which the harbour answers a finale.
const ANSWER: Vector2 = Vector2(0.0, 10.0)
const CHANGE: float = 0.1
const DARK: float = 0.8
const MOST_FLASHES: int = 3
const MOST_AREA: float = 0.028
const WARMUP: int = 30

var argument: String = ""

var _calm: bool = false
var _span: Vector2 = FINALE
var _bay: Bay
var _frame: int = 0
## Per cell: last turning point, direction of the last change, frames of opposing changes.
var _turn: PackedFloat32Array = PackedFloat32Array()
var _way: PackedInt32Array = PackedInt32Array()
var _changes: Array[PackedInt32Array] = []
var _worst_area: float = 0.0
var _worst_count: int = 0
## Per cell: the most flashes it had within one second.
var _most: PackedInt32Array = PackedInt32Array()


func _ready() -> void:
	get_tree().current_scene.queue_free()
	Settings.use_path("user://flash_check.cfg")
	_calm = argument.begins_with("calm")
	Settings.set_photosensitive(_calm)
	_bay = Bay.new()
	add_child(_bay)
	_bay.sky.calm = _calm
	if argument.contains("winter"):
		_bay.set_season(1.0, 1.0)
	var rig: CameraRig = CameraRig.new()
	add_child(rig)
	var is_last: bool = argument.contains("midsummer")
	var is_show: bool = argument.ends_with("show") or is_last
	rig.cut_to("crowd" if is_show else "pier")
	rig.camera.make_current()
	_span = SHOW if is_show else FINALE
	if is_last:
		_span = LastShow.FINALE
		LastShow.launch(_bay.sky)
	elif argument.contains("answer"):
		_span = ANSWER
		_launch_answer()
	elif is_show:
		FirstShow.launch(_bay.sky)
	else:
		Finale.launch(_bay.sky, 60)
	_prepare()
	_run()


func _launch_answer() -> void:
	_bay.sky.keep_flights = true
	for index: int in 3:
		var from: Vector3 = Bay.volley_place(index * 3, 7, 0)
		_bay.sky.launch(FinaleAnswer.bloom(), from, FinaleAnswer.APART * float(index))


func _prepare() -> void:
	_turn.resize(COLUMNS * ROWS)
	_way.resize(COLUMNS * ROWS)
	_most.resize(COLUMNS * ROWS)
	for cell: int in COLUMNS * ROWS:
		_changes.append(PackedInt32Array())


func _run() -> void:
	var frames: int = int((_span.y - _span.x) * float(FRAMES_PER_SECOND))
	for frame: int in frames + WARMUP:
		_frame = frame - WARMUP
		_bay.set_time(_span.x + float(maxi(_frame, 0)) / float(FRAMES_PER_SECOND))
		await RenderingServer.frame_post_draw
		if _frame >= 0:
			_look(get_viewport().get_texture().get_image())
	var over: bool = _worst_area > MOST_AREA or (_calm and _worst_count > MOST_FLASHES)
	print(
		(
			"FLASHES %s: at most %d in a second in one place, area over the limit %.2f %% (%s)"
			% [argument, _worst_count, _worst_area * 100.0, "too much" if over else "fine"]
		)
	)
	var places: PackedInt32Array = PackedInt32Array()
	places.resize(_worst_count + 1)
	for count: int in _most:
		places[count] += 1
	print("FLASHES places by their most flashes in a second, from 0: %s" % str(places))
	@warning_ignore("integer_division")
	var where: Vector2i = Vector2i(
		_most.find(_worst_count) % COLUMNS, _most.find(_worst_count) / COLUMNS
	)
	print("FLASHES the first of the worst places, of %d x %d: %s" % [COLUMNS, ROWS, where])
	get_tree().quit(1 if over else 0)


func _look(picture: Image) -> void:
	_average(picture)
	var flashing: int = 0
	for cell: int in COLUMNS * ROWS:
		@warning_ignore("integer_division")
		_follow(cell, picture.get_pixel(cell % COLUMNS, cell / COLUMNS).get_luminance())
		var recent: int = 0
		for at: int in _changes[cell]:
			if at > _frame - FRAMES_PER_SECOND:
				recent += 1
		@warning_ignore("integer_division")
		var flashes: int = recent / 2
		_most[cell] = maxi(_most[cell], flashes)
		_worst_count = maxi(_worst_count, flashes)
		if flashes > MOST_FLASHES:
			flashing += 1
	_worst_area = maxf(_worst_area, float(flashing) / float(COLUMNS * ROWS))


## Shrinks the picture to one pixel per cell, the mean light of everything in it. A plain resize
## picks single pixels, and then a cell full of steady sparks seems to flash.
static func _average(picture: Image) -> void:
	picture.convert(Image.FORMAT_RGB8)
	picture.srgb_to_linear()
	picture.resize(COLUMNS << HALVINGS, ROWS << HALVINGS, Image.INTERPOLATE_BILINEAR)
	for step: int in HALVINGS:
		picture.shrink_x2()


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
