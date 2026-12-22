class_name FiringRail
extends Control
## A slim strip at the bottom of the show. By hand: shells slide towards the mark and want
## to be fired when they reach it. Watching: only the curve with the present moment.

const AHEAD: float = 7.0
const HIGH: float = 86.0
const MARK_AT: float = 0.16
const HIT_SECONDS: float = 0.9
const WORD_AT: Vector2 = Vector2(-40.0, -64.0)

var _run: ShowRun
var _campaign: Campaign
var _recipes: Array[Recipe] = []
var _excitement: Excitement
var _hit: float = 0.0
var _hit_accuracy: float = 0.0
var _word: Label = Ui.label("", &"HeaderLabel")


func _init(run: ShowRun, campaign: Campaign, excitement: Excitement) -> void:
	_run = run
	_campaign = campaign
	_recipes = campaign.show_recipes()
	_excitement = excitement
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	offset_top = -HIGH - 26.0
	offset_bottom = -26.0
	offset_left = 60.0
	offset_right = -420.0
	_word.visible = false
	_word.position = Vector2(size.x * MARK_AT + WORD_AT.x, WORD_AT.y)
	add_child(_word)


## The answer to a press, at once: a ring at the mark and a word above it.
func show_hit(shot: ShowRun.Shot) -> void:
	_hit = HIT_SECONDS
	_hit_accuracy = shot.accuracy
	if shot.accuracy >= ShowRun.ON_TIME:
		_say("HIT_ON_TIME", Palette.GOOD)
	else:
		_say("HIT_EARLY" if shot.late < 0.0 else "HIT_LATE", Palette.ACCENT_BRIGHT)


## Nobody pressed, so the crew did.
func show_miss() -> void:
	_hit = HIT_SECONDS
	_hit_accuracy = 0.0
	_say("HIT_CREW", Palette.TEXT_DIM)


func _say(word: String, colour: Color) -> void:
	_word.text = word
	_word.add_theme_color_override("font_color", colour)


func _process(delta: float) -> void:
	_hit = maxf(_hit - delta, 0.0)
	_word.visible = _hit > 0.0
	_word.modulate.a = minf(_hit / HIT_SECONDS * 2.0, 1.0)
	queue_redraw()


func _draw() -> void:
	if _run.by_hand:
		_draw_shells()
	else:
		_draw_progress()


func _draw_shells() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(Palette.NIGHT_DEEP, 0.5))
	var mark: float = size.x * MARK_AT
	var good: float = size.x * (1.0 - MARK_AT) * ShowRun.EXACT / AHEAD
	draw_rect(Rect2(mark - good, 0.0, good * 2.0, size.y), Color(Palette.ACCENT, 0.3))
	draw_line(Vector2(mark, 0.0), Vector2(mark, size.y), Palette.ACCENT_BRIGHT, 3.0)
	for shot: ShowRun.Shot in _run.shots:
		var away: float = shot.due - _run.time
		if shot.fired_at != INF or away > AHEAD or away < -1.0:
			continue
		var x: float = mark + away / AHEAD * size.x * (1.0 - MARK_AT)
		var side: float = size.y - 16.0
		var area: Rect2 = Rect2(x - side * 0.5, 8.0, side, side)
		BloomPicture.draw_picture(self, _recipes[shot.cue.recipe].bloom(), area)
		draw_arc(area.get_center(), side * 0.5, 0.0, TAU, 40, Palette.OUTLINE_BRIGHT, 2.0, true)
		if shot.cue.volley > 1:
			PlanSheet.draw_volley(self, area.end - Vector2(12.0, 12.0), shot.cue.volley)
	if _hit > 0.0:
		var share: float = 1.0 - _hit / HIT_SECONDS
		var colour: Color = Palette.MISS.lerp(Palette.GOOD, _hit_accuracy)
		var ring: float = 24.0 + 46.0 * share
		draw_arc(
			Vector2(mark, size.y * 0.5), ring, 0.0, TAU, 40, Color(colour, 1.0 - share), 6.0, true
		)


func _draw_progress() -> void:
	var line: PackedVector2Array = PackedVector2Array()
	var passed: PackedVector2Array = PackedVector2Array()
	var most: float = 1.0
	for value: float in _excitement.curve:
		most = maxf(most, value)
	for index: int in _excitement.curve.size():
		var at: float = float(index) * Excitement.STEP
		var x: float = size.x * at / _campaign.programme.seconds
		if x > size.x:
			break
		var place: Vector2 = Vector2(x, size.y * (1.0 - 0.9 * _excitement.curve[index] / most))
		line.append(place)
		if at <= _run.time:
			passed.append(place)
	if line.size() > 1:
		draw_polyline(line, Color(Palette.TEXT_DIM, 0.35), 2.0, true)
	if passed.size() > 1:
		draw_polyline(passed, Palette.ACCENT, 3.0, true)
