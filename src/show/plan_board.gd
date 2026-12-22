class_name PlanBoard
extends Control
## The line of time: one string per mortar, shells pinned at the moment they burst. What it
## looks like is in PlanSheet; here is what the hands do. A mouse drags; keys and stick move
## a cursor and pick up. The wheel or a key changes how many shells of one design go up together.

signal changed
signal chosen_changed
## The next or the previous shell of those that lie on the board.
signal walk_wanted(way: int)

const GRAB_SECONDS: float = 1.1
## A preview shows a little of what comes before.
const BEFORE: float = 2.0

var chosen: int = 0
## Shells that go up together in the next entry.
var volley: int = 1
## Cursor of the hand.
var time: float = 4.0
## Where a preview begins: the place that was last worked on, or a click on the line of time.
## It does not follow the mouse, which has to travel to the button.
var start: float = 0.0:
	set(value):
		start = value
		queue_redraw()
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
var _sheet: PlanSheet = PlanSheet.new(self)


func _init(campaign: Campaign) -> void:
	_campaign = campaign
	_recipes = campaign.show_recipes()
	focus_mode = Control.FOCUS_ALL
	custom_minimum_size = Vector2(600.0, 280.0)
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)
	resized.connect(queue_redraw)


static func is_bad(rule: int) -> bool:
	return (
		rule in [Excitement.Rule.REPETITION, Excitement.Rule.WASHED_OUT, Excitement.Rule.WEAK_END]
	)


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
	start = maxf(time - BEFORE, 0.0)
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
	var top: float = size.y * PlanSheet.CURVE_SHARE
	var down: float = top + row_height() * (float(row) + 0.5)
	return Vector2(size.x * at / _campaign.programme.seconds, down)


func row_height() -> float:
	return size.y * (1.0 - PlanSheet.CURVE_SHARE) / float(_campaign.programme.mortars)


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
		walk_wanted.emit(1)
	elif event.is_action_pressed(&"star_prev", true):
		walk_wanted.emit(-1)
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
	start = maxf(time - BEFORE, 0.0)
	if _held != null:
		_drag()
	queue_redraw()
	return true


func _click(button: InputEventMouseButton) -> void:
	_point(button.position)
	if button.button_index == MOUSE_BUTTON_LEFT:
		grab_focus()
		if button.position.y < size.y * PlanSheet.CURVE_SHARE and _held == null:
			if button.pressed:
				start = time
				Audio.play_sfx(&"wood_tap", 0.05)
			return
		if button.pressed:
			_held = _campaign.programme.nearest(time, mortar, GRAB_SECONDS)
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
	var top: float = size.y * PlanSheet.CURVE_SHARE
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
	_sheet.draw(_campaign.programme, _recipes, _excitement, _held)
