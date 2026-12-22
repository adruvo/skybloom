class_name PlanBoard
extends Control
## The line of time: one row per mortar, shells as small pictures at the moment they burst,
## the curve of excitement above. A mouse drags; keys and stick move a cursor and pick up.
## The wheel or a key changes how many shells of one design go up together.

signal changed
signal chosen_changed

const CURVE_SHARE: float = 0.4
const CHIP: float = 56.0
const GRAB_SECONDS: float = 1.1
const BADGE: int = 22

var chosen: int = 0
## Shells that go up together in the next entry.
var volley: int = 1
## Cursor of the keys and start of a preview.
var time: float = 4.0
var mortar: int = 1
## Second of the running preview, below 0 when nothing runs.
var play_head: float = -1.0:
	set(value):
		play_head = value
		queue_redraw()

var _campaign: Campaign
var _recipes: Array[Recipe] = []
var _excitement: Excitement
var _held: ShowProgramme.Cue
var _held_from: Vector2 = Vector2.ZERO


func _init(campaign: Campaign) -> void:
	_campaign = campaign
	_recipes = campaign.show_recipes()
	focus_mode = Control.FOCUS_ALL
	custom_minimum_size = Vector2(600.0, 390.0)
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)
	resized.connect(queue_redraw)


static func rule_colour(rule: int) -> Color:
	var bad: bool = (
		rule in [Excitement.Rule.REPETITION, Excitement.Rule.WASHED_OUT, Excitement.Rule.WEAK_END]
	)
	return Palette.MISS if bad else Palette.GOOD


func choose(recipe: int) -> void:
	chosen = clampi(recipe, 0, _recipes.size() - 1)
	chosen_changed.emit()
	queue_redraw()


func show_excitement(excitement: Excitement) -> void:
	_excitement = excitement
	queue_redraw()


func clear() -> void:
	_campaign.programme.cues.clear()
	changed.emit()


## Puts the chosen shell where the cursor is, or picks up the one that is there.
func use_cursor() -> void:
	if _held != null:
		_held = null
	else:
		_held = _campaign.programme.nearest(time, mortar, GRAB_SECONDS)
		if _held != null:
			time = _held.at
		elif _campaign.programme.add(chosen, time, mortar, volley) == null:
			Audio.play_ui(&"ui_error")
			return
	Audio.play_sfx(&"wood_tap", 0.08)
	changed.emit()


## More or fewer shells together: in the entry under the cursor, and in the next ones.
func step_volley(way: int) -> void:
	var cue: ShowProgramme.Cue = _held
	if cue == null:
		cue = _campaign.programme.nearest(time, mortar, GRAB_SECONDS)
	volley = ShowProgramme.next_volley(volley if cue == null else cue.volley, way)
	if cue != null and not _campaign.programme.set_volley(cue, volley):
		volley = cue.volley
		Audio.play_ui(&"ui_error")
		return
	Audio.play_sfx(&"wood_tap", 0.08)
	chosen_changed.emit()
	changed.emit()


func erase_at_cursor() -> void:
	var cue: ShowProgramme.Cue = _campaign.programme.nearest(time, mortar, GRAB_SECONDS)
	if cue == null:
		return
	_held = null
	_campaign.programme.remove(cue)
	Audio.play_sfx(&"star_pick")
	changed.emit()


## Where a second and a mortar are on the board.
func spot(at: float, row: int) -> Vector2:
	var top: float = size.y * CURVE_SHARE
	var high: float = (size.y - top) / float(_campaign.programme.mortars)
	return Vector2(size.x * at / _campaign.programme.seconds, top + high * (float(row) + 0.5))


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var motion: InputEventMouseMotion = event
		_point(motion.position)
		if _held != null and motion.button_mask & MOUSE_BUTTON_MASK_LEFT != 0:
			_drag()
	elif event is InputEventMouseButton:
		var button: InputEventMouseButton = event
		_click(button)
	elif event.is_action_pressed(&"star_next", true):
		choose(posmod(chosen + 1, _recipes.size()))
	elif event.is_action_pressed(&"star_prev", true):
		choose(posmod(chosen - 1, _recipes.size()))
	elif event.is_action_pressed(&"symmetry_next"):
		step_volley(1)
	elif event.is_action_pressed(&"symmetry_prev"):
		step_volley(-1)
	elif event.is_action_pressed(&"use"):
		use_cursor()
	elif event.is_action_pressed(&"erase"):
		erase_at_cursor()
	elif not _steer(event):
		return
	accept_event()


## Moves the cursor. False at the edge, so focus can leave the board.
func _steer(event: InputEvent) -> bool:
	var step: Vector2i = Vector2i.ZERO
	if event.is_action_pressed(&"ui_left", true):
		step.x = -1
	elif event.is_action_pressed(&"ui_right", true):
		step.x = 1
	elif event.is_action_pressed(&"ui_up", true):
		step.y = -1
	elif event.is_action_pressed(&"ui_down", true):
		step.y = 1
	if step == Vector2i.ZERO:
		return false
	var row: int = mortar + step.y
	if row < 0 or row >= _campaign.programme.mortars:
		return false
	mortar = row
	var next: float = time + float(step.x) * ShowProgramme.GRID * 2.0
	time = clampf(ShowProgramme.snapped_time(next), 0.0, _campaign.programme.seconds)
	if _held != null:
		_drag()
	queue_redraw()
	return true


func _click(button: InputEventMouseButton) -> void:
	_point(button.position)
	if button.button_index == MOUSE_BUTTON_LEFT:
		grab_focus()
		if button.pressed:
			_held = _campaign.programme.nearest(time, mortar, GRAB_SECONDS)
			_held_from = button.position
			if _held == null:
				use_cursor()
		else:
			_held = null
	elif button.button_index == MOUSE_BUTTON_RIGHT and button.pressed:
		erase_at_cursor()
	elif button.button_index == MOUSE_BUTTON_WHEEL_UP and button.pressed:
		step_volley(1)
	elif button.button_index == MOUSE_BUTTON_WHEEL_DOWN and button.pressed:
		step_volley(-1)


func _point(at: Vector2) -> void:
	var seconds: float = at.x / maxf(size.x, 1.0) * _campaign.programme.seconds
	time = clampf(ShowProgramme.snapped_time(seconds), 0.0, _campaign.programme.seconds)
	var top: float = size.y * CURVE_SHARE
	var share: float = (at.y - top) / maxf(size.y - top, 1.0)
	mortar = clampi(
		floori(share * float(_campaign.programme.mortars)), 0, _campaign.programme.mortars - 1
	)
	queue_redraw()


func _drag() -> void:
	if _held.at == time and _held.mortar == mortar:
		return
	if _campaign.programme.move(_held, time, mortar):
		changed.emit()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(Palette.NIGHT_DEEP, 0.75))
	_draw_grid()
	_draw_curve()
	for cue: ShowProgramme.Cue in _campaign.programme.cues:
		_draw_cue(cue)
	_draw_cursor()
	if play_head >= 0.0:
		var x: float = spot(play_head, 0).x
		draw_line(Vector2(x, 0.0), Vector2(x, size.y), Palette.ACCENT_BRIGHT, 3.0)
	if has_focus():
		draw_rect(Rect2(Vector2.ZERO, size), Palette.ACCENT, false, 3.0)


func _draw_grid() -> void:
	var font: Font = get_theme_font(&"font", &"DimLabel")
	for second: int in range(0, int(_campaign.programme.seconds) + 1, 5):
		var x: float = spot(float(second), 0).x
		var strong: bool = second % 10 == 0
		draw_line(
			Vector2(x, 0.0), Vector2(x, size.y), Color(Palette.OUTLINE, 0.6 if strong else 0.28)
		)
		if strong and second < int(_campaign.programme.seconds):
			draw_string(
				font,
				Vector2(x + 6.0, size.y - 6.0),
				"%d s" % second,
				HORIZONTAL_ALIGNMENT_LEFT,
				-1,
				20,
				Palette.TEXT_DIM
			)
	for row: int in _campaign.programme.mortars:
		var y: float = spot(0.0, row).y
		draw_line(Vector2(0.0, y), Vector2(size.x, y), Color(Palette.OUTLINE_BRIGHT, 0.45), 2.0)


func _draw_curve() -> void:
	if _excitement == null or _excitement.curve.size() < 2:
		return
	var high: float = size.y * CURVE_SHARE - 14.0
	var most: float = 1.0
	for value: float in _excitement.curve:
		most = maxf(most, value)
	var line: PackedVector2Array = PackedVector2Array()
	for index: int in _excitement.curve.size():
		var x: float = spot(float(index) * Excitement.STEP, 0).x
		if x > size.x:
			break
		line.append(Vector2(x, 8.0 + high * (1.0 - _excitement.curve[index] / most)))
	for index: int in line.size() - 1:
		var floor_y: float = high + 10.0
		var piece: PackedVector2Array = [
			line[index],
			line[index + 1],
			Vector2(line[index + 1].x, floor_y + 1.0),
			Vector2(line[index].x, floor_y + 1.0)
		]
		draw_colored_polygon(piece, Color(Palette.ACCENT, 0.16))
	draw_polyline(line, Palette.ACCENT, 3.0, true)
	for note: Excitement.Note in _excitement.notes:
		var spot_x: float = spot(note.at, 0).x
		var colour: Color = rule_colour(note.rule)
		var up: float = -1.0 if colour == Palette.GOOD else 1.0
		var y: float = high + 2.0
		var arrow: PackedVector2Array = [
			Vector2(spot_x - 7.0, y - up * 5.0),
			Vector2(spot_x + 7.0, y - up * 5.0),
			Vector2(spot_x, y + up * 7.0)
		]
		draw_colored_polygon(arrow, colour)


func _draw_cue(cue: ShowProgramme.Cue) -> void:
	var middle: Vector2 = spot(cue.at, cue.mortar)
	var side: float = minf(
		CHIP, (size.y * (1.0 - CURVE_SHARE)) / float(_campaign.programme.mortars) - 4.0
	)
	var area: Rect2 = Rect2(middle - Vector2(side, side) * 0.5, Vector2(side, side))
	BloomPicture.draw_picture(self, _recipes[cue.recipe].bloom(), area)
	var ring: Color = Palette.ACCENT_BRIGHT if cue == _held else Palette.OUTLINE_BRIGHT
	draw_arc(middle, side * 0.5, 0.0, TAU, 40, ring, 4.0 if cue == _held else 2.0, true)
	if cue.volley > 1:
		draw_volley(self, middle + Vector2(side, side) * 0.3, cue.volley)


## The small number on the picture of a volley.
static func draw_volley(canvas: Control, at: Vector2, volley: int) -> void:
	canvas.draw_circle(at, BADGE * 0.62, Palette.ACCENT, true, -1.0, true)
	var font: Font = canvas.get_theme_font(&"font", &"AccentLabel")
	canvas.draw_string(
		font,
		at + Vector2(-BADGE, BADGE * 0.36),
		str(volley),
		HORIZONTAL_ALIGNMENT_CENTER,
		BADGE * 2.0,
		BADGE,
		Palette.ACCENT_TEXT
	)


func _draw_cursor() -> void:
	var at: Vector2 = spot(time, mortar)
	draw_line(Vector2(at.x, 0.0), Vector2(at.x, size.y), Color(Palette.TEXT, 0.35), 1.5)
	draw_arc(at, 9.0, 0.0, TAU, 20, Palette.TEXT, 2.0, true)
