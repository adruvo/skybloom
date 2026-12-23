class_name PlanSheet
extends RefCounted
## Draws the programme for PlanBoard: a long sheet of paper, a string for every mortar with
## the shells pinned to it, and the excitement of the town as a red string above.

const CURVE_SHARE: float = 0.4
const CURVE_TOP: float = 60.0
const CHIP: float = 58.0
## In a crowded finale the pictures get smaller, but not smaller than this.
const LEAST_CHIP: float = 36.0
const BADGE: int = 22
const TWINE: Color = Color(0.66, 0.53, 0.35)
const RED_STRING: Color = Color(0.76, 0.2, 0.14)
## Words are shown for what happens this close to the cursor.
const NEAR_SECONDS: float = 2.5
const TEXT_SIZE: int = 22
const START_FLAG: Vector2 = Vector2(24.0, 22.0)
const FLAG: Vector2 = Vector2(17.0, 13.0)
const QUIET_LIGHT: Color = Color(0.25, 0.47, 0.55)
## Height of the words about the curve and the quiet part, under those of the seconds.
const WORDS_LINE: float = 56.0
const SLIP_HIGH: float = 34.0
const INK: Color = Palette.TEAL_INK
const GRAB: float = PlanBoard.GRAB_SECONDS

var _board: PlanBoard
var _font: Font


func _init(board: PlanBoard) -> void:
	_board = board


func draw(
	programme: ShowProgramme,
	recipes: Array[Recipe],
	excitement: Excitement,
	held: ShowProgramme.Cue
) -> void:
	_font = _board.get_theme_font(&"font", &"InkDimLabel")
	var area: Rect2 = Rect2(Vector2.ZERO, _board.size)
	CorkBoard.draw_paper(_board, area)
	_draw_quiet(programme)
	_draw_marked()
	_draw_seconds(programme)
	_draw_curve(programme, excitement)
	for row: int in programme.mortars:
		var left: Vector2 = Vector2(0.0, _board.spot(0.0, row).y)
		var right: Vector2 = Vector2(_board.size.x, left.y)
		CorkBoard.draw_string_line(_board, [left, right], TWINE, 5.0)
		CorkBoard.draw_pin(_board, left, Palette.TEAL_INK)
		CorkBoard.draw_pin(_board, right, Palette.TEAL_INK)
	for cue: ShowProgramme.Cue in programme.cues:
		if cue != held:
			_draw_cue(cue, recipes, _side_of(cue, programme))
	if held != null:
		_draw_cue(held, recipes, CHIP * 1.1, true)
	_draw_start()
	_draw_cursor(programme, held)
	_draw_passage(programme, recipes)
	_draw_words()
	if _board.play_head >= 0.0:
		var x: float = _board.spot(_board.play_head, 0).x
		_board.draw_line(Vector2(x, 0.0), Vector2(x, _board.size.y), Palette.INK_RED, 4.0)
	if _board.has_focus():
		_board.draw_rect(area.grow(3.0), Palette.ACCENT, false, 4.0)


## The part of the night in which nothing may make a noise lies in another light.
func _draw_quiet(programme: ShowProgramme) -> void:
	if not programme.has_quiet_part():
		return
	var from: float = 0.0 if programme.quiet_until > 0.0 else programme.quiet_from
	var to: float = programme.quiet_until if programme.quiet_until > 0.0 else programme.seconds
	var left: float = _board.spot(from, 0).x
	var right: float = _board.spot(to, 0).x
	var area: Rect2 = Rect2(left, 0.0, right - left, _board.size.y)
	_board.draw_rect(area, Color(QUIET_LIGHT, 0.2))
	var border: float = right if from == 0.0 else left
	_board.draw_dashed_line(
		Vector2(border, 0.0), Vector2(border, _board.size.y), Color(QUIET_LIGHT, 0.9), 3.0, 10.0
	)
	var text: String = _board.tr("PLAN_QUIET")
	var at: Vector2 = Vector2(right - _wide(text) - 12.0, WORDS_LINE)
	_write(at, text, Palette.TEAL_INK)


## Where the words about the curve begin: behind the quiet part when both do not fit into it.
func _words_from(programme: ShowProgramme) -> float:
	if not programme.has_quiet_part():
		return 12.0
	var border: float = _board.spot(programme.quiet_until, 0).x
	var both: float = _wide(_board.tr("PLAN_QUIET")) + _wide(_board.tr("PLAN_CURVE")) + 48.0
	return border + 12.0 if border > 0.0 and both > border else 12.0


## What would be repeated, while it is being marked.
func _draw_marked() -> void:
	if _board.mark < 0.0:
		return
	var one: float = _board.spot(_board.mark, 0).x
	var other: float = _board.spot(_board.time, 0).x
	var area: Rect2 = Rect2(minf(one, other), 0.0, absf(other - one), _board.size.y)
	_board.draw_rect(area, Color(Palette.ACCENT, 0.24))
	for x: float in [one, other]:
		_board.draw_line(Vector2(x, 0.0), Vector2(x, _board.size.y), Palette.ACCENT, 3.0)


## The passage in the hand as it would hang, pale until it is laid.
func _draw_passage(programme: ShowProgramme, recipes: Array[Recipe]) -> void:
	if _board.mark >= 0.0:
		_draw_slip(Vector2(_board.size.x * 0.5, 6.0), _board.tr("PLAN_PASSAGE_MARK"), INK)
	if _board.passage == null:
		return
	var fits: bool = _board.passage.why_not(programme, _board.time) == ShowProgramme.Refusal.NONE
	var side: float = minf(CHIP * 0.8, _board.row_height() - 6.0)
	for cue: ShowProgramme.Cue in _board.passage.cues:
		var middle: Vector2 = _board.spot(_board.time + cue.at, cue.mortar)
		if middle.x > _board.size.x:
			continue
		var area: Rect2 = Rect2(middle - Vector2(side, side) * 0.5, Vector2(side, side))
		var rim: Color = Palette.ACCENT if fits else Palette.INK_RED
		_board.draw_circle(middle, side * 0.5 + 3.0, Color(rim, 0.55), true, -1.0, true)
		BloomPicture.draw_picture(_board, recipes[cue.recipe].bloom(), area)
		_board.draw_circle(middle, side * 0.5, Color(Palette.PAPER, 0.35), true, -1.0, true)
	var says: String = _board.tr("PLAN_PASSAGE_HAND") % _board.passage.shells()
	_draw_slip(Vector2(_board.size.x * 0.5, 6.0), says, INK)


## The answer of the board, over the place it is about.
func _draw_words() -> void:
	if _board.words.is_empty():
		return
	var at: Vector2 = _board.spot(_board.time, _board.mortar)
	_draw_slip(
		at - Vector2(0.0, CHIP * 0.5 + SLIP_HIGH + 10.0), _board.tr(_board.words), Palette.INK_RED
	)


## A strip of paper with words, its upper edge in the middle at a place and all of it on the sheet.
func _draw_slip(at: Vector2, text: String, ink: Color) -> void:
	var most: float = _board.size.x - 40.0
	var words: Vector2 = _font.get_multiline_string_size(
		text, HORIZONTAL_ALIGNMENT_LEFT, minf(_wide(text) + 1.0, most), TEXT_SIZE
	)
	var area: Vector2 = Vector2(words.x + 24.0, words.y + 8.0)
	var left: float = clampf(at.x - area.x * 0.5, 6.0, maxf(_board.size.x - area.x - 6.0, 6.0))
	var slip: Rect2 = Rect2(Vector2(left, maxf(at.y, 6.0)), area)
	CorkBoard.draw_paper(_board, slip, Palette.PAPER.lightened(0.4))
	_board.draw_multiline_string(
		_font,
		slip.position + Vector2(12.0, 4.0 + _font.get_ascent(TEXT_SIZE)),
		text,
		HORIZONTAL_ALIGNMENT_LEFT,
		words.x + 1.0,
		TEXT_SIZE,
		-1,
		ink
	)


func _wide(text: String) -> float:
	return _font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, TEXT_SIZE).x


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


## Height of the excitement on the paper, from calm to nobody breathes.
func _height(share: float) -> float:
	var bottom: float = _board.size.y * CURVE_SHARE - 26.0
	return lerpf(bottom, CURVE_TOP, share)


func _draw_seconds(programme: ShowProgramme) -> void:
	for second: int in range(5, int(programme.seconds), 5):
		var x: float = _board.spot(float(second), 0).x
		var strong: bool = second % 10 == 0
		var ink: Color = Color(Palette.INK_DIM, 0.42 if strong else 0.16)
		_board.draw_line(Vector2(x, 6.0), Vector2(x, _board.size.y - 6.0), ink, 1.5)
		if strong:
			_write(Vector2(x + 6.0, 26.0), "%d s" % second, Palette.INK_DIM)
	var line: float = _board.size.y * CURVE_SHARE
	_board.draw_dashed_line(
		Vector2(8.0, line),
		Vector2(_board.size.x - 8.0, line),
		Color(Palette.INK_DIM, 0.6),
		2.0,
		9.0
	)


func _draw_curve(programme: ShowProgramme, excitement: Excitement) -> void:
	_write(Vector2(_words_from(programme), WORDS_LINE), _board.tr("PLAN_CURVE"), Palette.INK_RED)
	if excitement == null or excitement.curve.size() < 2:
		return
	var line: PackedVector2Array = PackedVector2Array()
	for index: int in excitement.curve.size():
		var x: float = _board.spot(float(index) * Excitement.STEP, 0).x
		if x > _board.size.x:
			break
		line.append(Vector2(x, _height(excitement.curve[index])))
	var bottom: float = _height(0.0) + 1.0
	for index: int in line.size() - 1:
		var piece: PackedVector2Array = [
			line[index],
			line[index + 1],
			Vector2(line[index + 1].x, bottom),
			Vector2(line[index].x, bottom)
		]
		_board.draw_colored_polygon(piece, Color(RED_STRING, 0.13))
	CorkBoard.draw_string_line(_board, line, RED_STRING, 5.0)
	_draw_notes(excitement)


## Flags where something helped (up) or hurt (down); the one at the cursor says what.
func _draw_notes(excitement: Excitement) -> void:
	var y: float = _board.size.y * CURVE_SHARE - 12.0
	var nearest: Excitement.Note = null
	for note: Excitement.Note in excitement.notes:
		_draw_flag(Vector2(_board.spot(note.at, 0).x, y), note.rule)
		var away: float = absf(note.at - _board.time)
		if away < NEAR_SECONDS and (nearest == null or away < absf(nearest.at - _board.time)):
			nearest = note
	if nearest == null or not _board.words.is_empty():
		return
	var text: String = _board.tr(Excitement.RULE_KEYS[nearest.rule])
	_draw_slip(Vector2(_board.spot(nearest.at, 0).x, y - 54.0), text, _ink(nearest.rule))


func _draw_flag(at: Vector2, rule: int) -> void:
	var up: float = 1.0 if PlanBoard.is_bad(rule) else -1.0
	var arrow: PackedVector2Array = [
		at + Vector2(-FLAG.x * 0.5, -up * FLAG.y * 0.5),
		at + Vector2(FLAG.x * 0.5, -up * FLAG.y * 0.5),
		at + Vector2(0.0, up * FLAG.y * 0.5)
	]
	_board.draw_colored_polygon(arrow, _ink(rule))


static func _ink(rule: int) -> Color:
	return Palette.INK_RED if PlanBoard.is_bad(rule) else Palette.TEAL_INK


## Room up to the next shell on the same string.
func _side_of(cue: ShowProgramme.Cue, programme: ShowProgramme) -> float:
	var nearest: float = INF
	for other: ShowProgramme.Cue in programme.cues:
		if other != cue and other.mortar == cue.mortar:
			nearest = minf(nearest, absf(other.at - cue.at))
	var room: float = nearest * _board.size.x / programme.seconds - 4.0
	return minf(clampf(room, LEAST_CHIP, CHIP), _board.row_height() - 6.0)


func _draw_cue(
	cue: ShowProgramme.Cue, recipes: Array[Recipe], side: float, is_held: bool = false
) -> void:
	var middle: Vector2 = _board.spot(cue.at, cue.mortar)
	if is_held:
		middle.y -= 5.0
	var half: float = side * 0.5
	var drop: float = 9.0 if is_held else 4.0
	_board.draw_circle(
		middle + Vector2(2.0, drop), half + 3.0, Color(0.0, 0.0, 0.0, 0.3), true, -1.0, true
	)
	var rim: Color = Palette.ACCENT if is_held else Color.WHITE
	_board.draw_circle(middle, half + 3.0, rim, true, -1.0, true)
	var area: Rect2 = Rect2(middle - Vector2(half, half), Vector2(side, side))
	BloomPicture.draw_picture(_board, recipes[cue.recipe].bloom(), area)
	if cue.volley > 1:
		draw_volley(_board, middle + Vector2(side, side) * 0.32, cue.volley)


## A small pennant on the line of time: from here a passage is tried out.
func _draw_start() -> void:
	var x: float = _board.spot(_board.start, 0).x
	_board.draw_line(Vector2(x, 0.0), Vector2(x, _curve_line()), Palette.TEAL_INK, 3.0)
	_board.draw_colored_polygon(
		[Vector2(x, 0.0), Vector2(x + START_FLAG.x, START_FLAG.y * 0.5), Vector2(x, START_FLAG.y)],
		Palette.TEAL_INK
	)


func _curve_line() -> float:
	return _board.size.y * CURVE_SHARE


## The ring is crossed out where the chosen shell would not be taken.
func _draw_cursor(programme: ShowProgramme, held: ShowProgramme.Cue) -> void:
	var at: Vector2 = _board.spot(_board.time, _board.mortar)
	_board.draw_line(
		Vector2(at.x, 0.0), Vector2(at.x, _board.size.y), Color(Palette.INK_RED, 0.55), 2.0
	)
	_board.draw_arc(at, 11.0, 0.0, TAU, 24, Palette.INK_RED, 3.5, true)
	var is_free_hand: bool = held == null and _board.mark < 0.0 and _board.passage == null
	if not is_free_hand or programme.nearest(_board.time, _board.mortar, GRAB) != null:
		return
	if _board.why_not() != ShowProgramme.Refusal.NONE:
		var slash: Vector2 = Vector2(8.0, 8.0)
		_board.draw_line(at - slash, at + slash, Palette.INK_RED, 3.5, true)


func _write(at: Vector2, text: String, ink: Color) -> void:
	_board.draw_string(_font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, TEXT_SIZE, ink)
