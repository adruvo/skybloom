class_name PlanBoard
extends Control
## The line of time: one string per mortar, shells pinned at the moment they burst. What it
## looks like is in PlanSheet; here is what the hands do. A mouse drags; keys and stick move
## a cursor and pick up. The wheel or a key changes how many shells of one design go up together. A
## passage is marked by dragging over the curve or with its key, and then laid as often as wanted.
## Whatever the board does not take, it says why, in words at the place.

signal changed
signal chosen_changed
## The next or the previous shell of those that lie on the board.
signal walk_wanted(way: int)
## The cursor is at another moment, or what hangs there has changed.
signal pointed
## A passage is being marked, lies in the hand, or was put away.
signal passage_changed

const GRAB_SECONDS: float = 1.1
## A preview shows a little of what comes before.
const BEFORE: float = 2.0
## Shorter than this is a click on the line of time and not a passage.
const SWEEP_SECONDS: float = 1.0
const WORDS_SECONDS: float = 3.0
const REFUSALS: Dictionary[ShowProgramme.Refusal, String] = {
	ShowProgramme.Refusal.NO_ENTRIES: "PLAN_NO_ENTRIES",
	ShowProgramme.Refusal.NO_SHELLS: "PLAN_NO_SHELLS",
	ShowProgramme.Refusal.ALONE: "PLAN_NO_ALONE",
	ShowProgramme.Refusal.TWICE: "PLAN_NO_TWICE",
	ShowProgramme.Refusal.LOUD_EARLY: "PLAN_NO_LOUD_EARLY",
	ShowProgramme.Refusal.LOUD_LATE: "PLAN_NO_LOUD_LATE",
	ShowProgramme.Refusal.LOADING: "PLAN_NO_LOADING",
	ShowProgramme.Refusal.TOO_LONG: "PLAN_NO_TOO_LONG",
}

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
## Where a passage begins that is being marked, below 0 when none is.
var mark: float = -1.0
## The passage in the hand, null when there is none.
var passage: ShowPassage
## Key of what the board has just answered, "" when it is silent.
var words: String = ""

var _campaign: Campaign
var _recipes: Array[Recipe] = []
var _excitement: Excitement
var _held: ShowProgramme.Cue
## Where the mouse went down on the line of time, below 0 when it is up.
var _sweep: float = -1.0
## False while the button has asked for a passage and nobody has pointed at its beginning.
var _is_marked: bool = false
var _silence: SceneTreeTimer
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
	put_passage_away()
	changed.emit()


## Puts what is in the hand where the cursor is, or picks up the shell that is there.
func use_cursor() -> void:
	if mark >= 0.0:
		end_passage()
		return
	if passage != null:
		_lay_passage()
		return
	if _held != null:
		_held = null
	else:
		_held = _campaign.programme.nearest(time, mortar, GRAB_SECONDS)
		if _held != null:
			time = _held.at
		elif _campaign.programme.add(chosen, time, mortar, volley) == null:
			_refuse(REFUSALS[why_not()])
			return
	_take_it()


## Why the chosen shell cannot open at the cursor, or NONE.
func why_not() -> ShowProgramme.Refusal:
	return _campaign.programme.why_not(chosen, time, mortar, volley)


## The next step with a passage: from here, up to here, away with it.
func step_passage() -> void:
	if mark >= 0.0:
		end_passage()
	elif passage != null:
		put_passage_away()
	else:
		begin_passage(time)


func begin_passage(from: float) -> void:
	_held = null
	passage = null
	mark = from
	_is_marked = true
	_be_silent()
	Audio.play_sfx(&"wood_tap", 0.05)
	passage_changed.emit()


## The same by a button: whoever uses a mouse still has to point at the beginning.
func ask_for_passage() -> void:
	step_passage()
	_is_marked = false


## Takes a copy of everything between the mark and the cursor into the hand.
func end_passage() -> void:
	var marked: ShowPassage = ShowPassage.between(_campaign.programme, mark, time)
	mark = -1.0
	if marked.is_empty():
		_refuse("PLAN_NO_PASSAGE")
	else:
		passage = marked
		Audio.play_sfx(&"paper_strip", 0.05)
	passage_changed.emit()
	queue_redraw()


func put_passage_away() -> void:
	if mark < 0.0 and passage == null:
		return
	mark = -1.0
	passage = null
	passage_changed.emit()
	queue_redraw()


func _lay_passage() -> void:
	if not passage.lay(_campaign.programme, time):
		_refuse(REFUSALS[passage.why_not(_campaign.programme, time)])
		return
	_take_it()


## The board has taken something.
func _take_it() -> void:
	start = maxf(time - BEFORE, 0.0)
	_be_silent()
	Audio.play_sfx(&"wood_tap", 0.08)
	changed.emit()
	pointed.emit()


## Says why not, where the hand is. A hand that drags on hears it once.
func _refuse(answer: String) -> void:
	if words != answer:
		Audio.play_ui(&"ui_error")
	words = answer
	if _silence != null:
		_silence.timeout.disconnect(_be_silent)
	_silence = get_tree().create_timer(WORDS_SECONDS)
	_silence.timeout.connect(_be_silent)
	queue_redraw()


func _be_silent() -> void:
	if _silence != null:
		_silence.timeout.disconnect(_be_silent)
		_silence = null
	words = ""
	queue_redraw()


## More or fewer shells together: in the entry under the cursor, and in the next ones.
func step_volley(way: int) -> void:
	var cue: ShowProgramme.Cue = _held
	if cue == null:
		cue = _campaign.programme.nearest(time, mortar, GRAB_SECONDS)
	volley = ShowProgramme.next_volley(volley if cue == null else cue.volley, way)
	if cue != null and not _campaign.programme.set_volley(cue, volley):
		_refuse(REFUSALS[_campaign.programme.why_not(cue.recipe, cue.at, cue.mortar, volley, cue)])
		volley = cue.volley
		return
	_be_silent()
	Audio.play_sfx(&"wood_tap", 0.08)
	chosen_changed.emit()
	changed.emit()


func erase_at_cursor() -> void:
	if mark >= 0.0 or passage != null:
		put_passage_away()
		return
	var cue: ShowProgramme.Cue = _campaign.programme.nearest(time, mortar, GRAB_SECONDS)
	if cue == null:
		_refuse("PLAN_NOTHING_HERE")
		return
	_held = null
	_be_silent()
	_campaign.programme.remove(cue)
	Audio.play_sfx(&"star_pick")
	changed.emit()
	pointed.emit()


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
		if _sweep >= 0.0 and mark < 0.0 and absf(time - _sweep) >= SWEEP_SECONDS:
			begin_passage(_sweep)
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
	elif event.is_action_pressed(&"tool_next"):
		step_passage()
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
	pointed.emit()
	queue_redraw()
	return true


func _click(button: InputEventMouseButton) -> void:
	_point(button.position)
	if button.button_index == MOUSE_BUTTON_LEFT:
		grab_focus()
		if mark >= 0.0 or _sweep >= 0.0 or _is_on_the_curve(button.position):
			_sweep_over(button.pressed)
		elif button.pressed:
			_press()
		else:
			_held = null
	elif button.button_index == MOUSE_BUTTON_RIGHT and button.pressed:
		erase_at_cursor()
	elif button.button_index == MOUSE_BUTTON_WHEEL_UP and button.pressed:
		step_volley(1)
	elif button.button_index == MOUSE_BUTTON_WHEEL_DOWN and button.pressed:
		step_volley(-1)


func _press() -> void:
	if passage == null:
		_held = _campaign.programme.nearest(time, mortar, GRAB_SECONDS)
	if _held == null:
		use_cursor()


func _is_on_the_curve(at: Vector2) -> bool:
	return at.y < size.y * PlanSheet.CURVE_SHARE and _held == null and passage == null


## A click on the line of time says from where to try out, a drag over it marks a passage. After
## the button was asked for one, it can be marked anywhere on the sheet, also with two clicks.
func _sweep_over(pressed: bool) -> void:
	if pressed and mark < 0.0:
		_sweep = time
		start = time
		Audio.play_sfx(&"wood_tap", 0.05)
	elif pressed and not _is_marked:
		mark = time
		_is_marked = true
	elif mark >= 0.0 and absf(time - mark) >= SWEEP_SECONDS:
		_sweep = -1.0
		end_passage()
	else:
		_sweep = -1.0


func _point(at: Vector2) -> void:
	var seconds: float = at.x / maxf(size.x, 1.0) * _campaign.programme.seconds
	time = clampf(ShowProgramme.snapped_time(seconds), 0.0, _campaign.programme.seconds)
	var top: float = size.y * PlanSheet.CURVE_SHARE
	var share: float = (at.y - top) / maxf(size.y - top, 1.0)
	mortar = clampi(
		floori(share * float(_campaign.programme.mortars)), 0, _campaign.programme.mortars - 1
	)
	pointed.emit()
	queue_redraw()


func _drag() -> void:
	if _held.at == time and _held.mortar == mortar:
		return
	if _campaign.programme.move(_held, time, mortar):
		_be_silent()
		changed.emit()
		return
	_refuse(REFUSALS[_campaign.programme.why_not(_held.recipe, time, mortar, _held.volley, _held)])


func _draw() -> void:
	_sheet.draw(_campaign.programme, _recipes, _excitement, _held)


func _exit_tree() -> void:
	_be_silent()
