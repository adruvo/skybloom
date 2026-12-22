class_name Replay
extends Control
## A show that has already flown, from anywhere over the bay: stop it, turn the time back, fly
## about, take photographs. A long exposure leaves the shutter open and turns every spark into
## a line of light, as in the pictures people hang on walls.

signal closed

const SPEEDS: PackedFloat32Array = [1.0, 0.5, 0.25, 0.1]
const SPEED_NAMES: PackedStringArray = ["1x", "1/2", "1/4", "1/10"]
const SEEK_SPEED: float = 8.0
const ZOOM_SPEED: float = 5.0
## Seconds of the show that a long exposure takes in, and how much of it each picture adds.
const EXPOSURE: float = 2.6
const EXPOSURE_STEP: float = 1.0 / 90.0
## Light that a long exposure lets in, so that crossing lines stay lines.
const APERTURE: float = 0.36
const PRINT_WIDE: float = 420.0
const PRINT_SECONDS: float = 3.5

var moment: float
var is_running: bool = true
var camera: FreeCamera

var _world: World
var _tape: ShowTape
var _sky: ReplaySky
var _speed: int = 0
var _bar: Control
var _line: TimeLine
var _pause: Button
var _speed_button: Button
var _is_drawn: bool = false
## The shutter is open: nothing else may move.
var _is_busy: bool = false
var _old_shot: String
## The screen the replay was opened from.
var _below: Control


func _init(world: World, tape: ShowTape) -> void:
	name = "Replay"
	process_mode = Node.PROCESS_MODE_ALWAYS
	_world = world
	_tape = tape
	moment = tape.starts_at()


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_old_shot = _world.rig.shot
	_below = get_meta(UiOverlay.META_BLOCKED)
	_below.visible = false
	_world.travel(_tape.place)
	_world.go("crowd", true)
	_sky = ReplaySky.new(_world, _tape)
	_world.rig.frame(_sky.targets(), true)
	camera = FreeCamera.new(_world.rig.global_transform, _world.rig.camera.fov)
	_add_bar()
	_sky.show_at(moment)


func _process(delta: float) -> void:
	if _is_busy:
		return
	var seek: float = Input.get_axis(&"seek_back", &"seek_on")
	if seek != 0.0:
		_go_to(moment + seek * SEEK_SPEED * delta)
	elif is_running:
		_go_to(moment + SPEEDS[_speed] * delta)
		if moment >= _tape.ends_at():
			_set_running(false)
	var walk: Vector3 = Vector3(
		Input.get_axis(&"cursor_left", &"cursor_right"),
		Input.get_axis(&"sink", &"rise"),
		Input.get_axis(&"cursor_up", &"cursor_down")
	)
	var look: Vector2 = Input.get_vector(&"look_left", &"look_right", &"look_down", &"look_up")
	camera.zoom(Input.get_axis(&"zoom_out", &"zoom_in") * ZOOM_SPEED * delta)
	camera.fly(walk, look, delta)
	_world.rig.hold(camera.pose(), camera.view)


func _gui_input(event: InputEvent) -> void:
	if _is_busy:
		return
	if event is InputEventMouseMotion and _is_drawn:
		camera.drag((event as InputEventMouseMotion).relative)
	var button: InputEventMouseButton = event as InputEventMouseButton
	if button == null:
		return
	match button.button_index:
		MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT:
			_is_drawn = button.pressed
			if button.pressed and not _bar.visible:
				_bar.visible = true
		MOUSE_BUTTON_WHEEL_UP:
			camera.zoom(1.0)
		MOUSE_BUTTON_WHEEL_DOWN:
			camera.zoom(-1.0)


func _unhandled_input(event: InputEvent) -> void:
	var answers: Dictionary[StringName, Callable] = {
		&"replay_pause": toggle,
		&"replay_photo": take_photo,
		&"replay_long": expose,
		&"replay_hide": _hide_bar,
		&"replay_speed": _next_speed,
		&"ui_cancel": close,
	}
	for action: StringName in answers:
		if event.is_action_pressed(action):
			get_viewport().set_input_as_handled()
			if not _is_busy:
				answers[action].call()
			return


func toggle() -> void:
	if moment >= _tape.ends_at():
		_go_to(_tape.starts_at())
	_set_running(not is_running)


func close() -> void:
	if is_queued_for_deletion():
		return
	_sky.close()
	_below.visible = true
	_world.go(_old_shot, true)
	UiOverlay.close(self)
	closed.emit()


## What is on the screen, without the bar.
func take_photo() -> void:
	await _open_shutter()
	_close_shutter(get_viewport().get_texture().get_image())


## Lets the show go on for a moment with the shutter open.
func expose() -> void:
	await _open_shutter()
	var sheet: LongExposure = LongExposure.new()
	add_child(sheet)
	_world.bay.aperture = APERTURE
	var before: float = moment
	while moment < before + EXPOSURE and moment < _tape.ends_at():
		_go_to(moment + EXPOSURE_STEP)
		await get_tree().process_frame
		sheet.add_frame()
	await RenderingServer.frame_post_draw
	_world.bay.aperture = 1.0
	_close_shutter(sheet.develop())
	sheet.queue_free()
	_set_running(false)


func _open_shutter() -> void:
	_is_busy = true
	_bar.visible = false
	for old: Node in get_tree().get_nodes_in_group(&"print"):
		old.queue_free()
	SceneRouter.hide_toast()
	Audio.play_sfx(&"wood_tap", 0.0)
	await get_tree().process_frame
	await RenderingServer.frame_post_draw


func _close_shutter(picture: Image) -> void:
	_is_busy = false
	_bar.visible = true
	Audio.play_sfx(&"page", 0.0)
	var file: String = PhotoAlbum.keep(picture)
	if file.is_empty():
		Events.toast_requested.emit("REPLAY_FAILED")
		return
	Events.toast_requested.emit(tr("REPLAY_SAVED") % file)
	_show_print(picture)


## The photograph lies on the screen for a moment, as from an instant camera.
func _show_print(picture: Image) -> void:
	var paper: PanelContainer = PanelContainer.new()
	paper.theme_type_variation = &"SlipPanel"
	paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var photo: TextureRect = TextureRect.new()
	photo.texture = ImageTexture.create_from_image(picture)
	photo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	var tall: float = float(picture.get_height()) / float(picture.get_width())
	photo.custom_minimum_size = Vector2(PRINT_WIDE, PRINT_WIDE * tall)
	paper.add_child(photo)
	var frame: MarginContainer = Ui.place(self, paper, Ui.END, Ui.START, 40)
	frame.add_to_group(&"print")
	Juice.fade_in(paper, 0.3)
	var wait: Tween = frame.create_tween()
	wait.tween_interval(PRINT_SECONDS)
	wait.tween_property(paper, "modulate:a", 0.0, 0.5)
	wait.tween_callback(frame.queue_free)


func _go_to(target: float) -> void:
	moment = clampf(target, _tape.starts_at(), _tape.ends_at())
	_sky.show_at(moment)
	_line.set_now(moment)


func _set_running(on: bool) -> void:
	is_running = on
	_world.sound.silence()
	_pause.text = "REPLAY_PAUSE" if on else "REPLAY_PLAY"


func _next_speed() -> void:
	_speed = (_speed + 1) % SPEEDS.size()
	_name_speed()


func _name_speed() -> void:
	_speed_button.text = tr("REPLAY_SPEED") % SPEED_NAMES[_speed]


func _hide_bar() -> void:
	_bar.visible = not _bar.visible


## None of the buttons takes the focus: the keys belong to the camera, and each button has one.
func _add_bar() -> void:
	var column: VBoxContainer = Ui.column(10)
	_line = TimeLine.new(_tape)
	_line.sought.connect(_go_to)
	column.add_child(_line)
	var row: HFlowContainer = HFlowContainer.new()
	row.add_theme_constant_override("h_separation", 12)
	row.add_theme_constant_override("v_separation", 8)
	_pause = _add_button(row, "REPLAY_PAUSE", toggle, &"replay_pause")
	_speed_button = _add_button(row, "", _next_speed, &"replay_speed")
	_add_button(row, "REPLAY_PHOTO", take_photo, &"replay_photo")
	_add_button(row, "REPLAY_LONG", expose, &"replay_long")
	_add_button(row, "REPLAY_HIDE", _hide_bar, &"replay_hide")
	_add_button(row, "REPLAY_BACK", close, &"ui_cancel")
	column.add_child(row)
	var hints: HintBar = HintBar.new()
	hints.set_hints(
		[&"cursor_up", &"look_right", &"rise", &"zoom_in", &"seek_on"],
		["HINT_FLY", "HINT_LOOK", "HINT_RISE", "HINT_ZOOM", "HINT_SEEK"]
	)
	column.add_child(hints)
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_bar = Ui.place(self, Ui.panel(&"HudPanel", column), Ui.FILL, Ui.END, 26)
	_name_speed()


func _add_button(row: Control, text: String, action: Callable, key: StringName) -> Button:
	var pair: HBoxContainer = Ui.row(6)
	var hint: HintBar = HintBar.new()
	hint.set_hints([key], [""])
	pair.add_child(hint)
	var button: Button = Ui.button(text, action, &"SmallButton")
	button.focus_mode = Control.FOCUS_NONE
	pair.add_child(button)
	row.add_child(pair)
	return button
