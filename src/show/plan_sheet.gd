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
	_draw_seconds(programme)
	_draw_curve(excitement)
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
	_draw_cursor()
	if _board.play_head >= 0.0:
		var x: float = _board.spot(_board.play_head, 0).x
		_board.draw_line(Vector2(x, 0.0), Vector2(x, _board.size.y), Palette.INK_RED, 4.0)
	if _board.has_focus():
		_board.draw_rect(area.grow(3.0), Palette.ACCENT, false, 4.0)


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


func _draw_curve(excitement: Excitement) -> void:
	_write(Vector2(12.0, 52.0), _board.tr("PLAN_CURVE"), Palette.INK_RED)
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
	if nearest == null:
		return
	var text: String = _board.tr(Excitement.RULE_KEYS[nearest.rule])
	var wide: float = _font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, TEXT_SIZE).x + 24.0
	var x: float = _board.spot(nearest.at, 0).x
	var left: float = clampf(x - wide * 0.5, 6.0, _board.size.x - wide - 6.0)
	var slip: Rect2 = Rect2(left, y - 54.0, wide, 34.0)
	CorkBoard.draw_paper(_board, slip, Palette.PAPER.lightened(0.4))
	_write(slip.position + Vector2(12.0, 25.0), text, _ink(nearest.rule))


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


func _draw_cursor() -> void:
	var at: Vector2 = _board.spot(_board.time, _board.mortar)
	_board.draw_line(
		Vector2(at.x, 0.0), Vector2(at.x, _board.size.y), Color(Palette.INK_RED, 0.55), 2.0
	)
	_board.draw_arc(at, 11.0, 0.0, TAU, 24, Palette.INK_RED, 3.5, true)


func _write(at: Vector2, text: String, ink: Color) -> void:
	_board.draw_string(_font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, TEXT_SIZE, ink)
