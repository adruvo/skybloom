class_name PlanCards
extends Control
## The shells for tonight as photographs pinned in rows. The pictures stay large enough to tell
## apart; when there are more than fit, the wheel or the edge turns to the next board.

signal picked(index: int)
## The photograph under the mouse or in the hand has changed. -1: none.
signal looked_at(index: int)

const GAP: float = 7.0
const LARGEST: float = 126.0
const LEAST: float = 92.0
const TILT: float = 0.035
const FADED: float = 0.66
const PIN_COLOURS: Array[Color] = [Palette.INK_RED, Palette.TEAL_INK, Palette.ACCENT]

var chosen: int = 0:
	set(value):
		chosen = value
		_page = _page_of(value)
		queue_redraw()

var _recipes: Array[Recipe] = []
var _under_mouse: int = -1
## Numbers of the recipes that pass the filter.
var _shown: PackedInt32Array = PackedInt32Array()
var _faded: PackedInt32Array = PackedInt32Array()
var _page: int = 0


func _init(recipes: Array[Recipe]) -> void:
	_recipes = recipes
	_shown = PackedInt32Array(range(recipes.size()))
	focus_mode = Control.FOCUS_ALL
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	resized.connect(queue_redraw)
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)
	mouse_exited.connect(_point_at.bind(-1))


## Only the shells that a sieve lets through.
func filter(sieve: ShellSieve) -> void:
	_shown.clear()
	for index: int in _recipes.size():
		if sieve.passes(_recipes[index]):
			_shown.append(index)
	_under_mouse = -1
	_page = 0
	if _shown.has(chosen):
		chosen = chosen
	elif not _shown.is_empty():
		picked.emit(_shown[0])
	queue_redraw()


## Shells that the board would not take where the hand is now. They stay, but they fade.
func fade(unwanted: PackedInt32Array) -> void:
	if unwanted != _faded:
		_faded = unwanted
		queue_redraw()


## Picks the next or the previous one of those on the board.
func walk(way: int) -> void:
	if not _shown.is_empty():
		picked.emit(_shown[posmod(_shown.find(chosen) + way, _shown.size())])


func pages() -> int:
	return maxi(ceili(float(_shown.size()) / float(_a_page())), 1)


func page() -> int:
	return _page


func turn_page(way: int) -> void:
	_page = clampi(_page + way, 0, pages() - 1)
	_under_mouse = -1
	queue_redraw()


## Photographs on one board.
func _a_page() -> int:
	var across: int = maxi(floori(size.x / (LEAST + GAP)), 1)
	return maxi(across * maxi(floori(size.y / (LEAST + GAP)), 1), 1)


func _page_of(index: int) -> int:
	return maxi(_shown.find(index), 0) / _a_page()


## The recipes on the board now.
func on_page() -> PackedInt32Array:
	return _shown.slice(_page * _a_page(), (_page + 1) * _a_page())


## Largest square cards of which count fit into an area. Returns [cards in a row, side].
static func fit(count: int, area: Vector2) -> Vector2:
	var best: Vector2 = Vector2(1.0, 0.0)
	for across: int in range(1, count + 1):
		var down: int = ceili(float(count) / float(across))
		var side: float = minf(area.x / float(across), area.y / float(down)) - GAP
		side = minf(side, LARGEST)
		if side > best.y:
			best = Vector2(float(across), side)
	return best


## place counts the photographs on this board from the first.
func place_of(place: int) -> Rect2:
	var grid: Vector2 = _grid()
	var across: int = int(grid.x)
	var cell: Vector2 = Vector2(float(place % across), float(place / across))
	return Rect2(cell * (grid.y + GAP) + Vector2(GAP, GAP) * 0.5, Vector2(grid.y, grid.y))


## A full board and one with a rest on it have photographs of the same size.
func _grid() -> Vector2:
	return fit(_a_page() if pages() > 1 else _shown.size(), size)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_point_at(_find((event as InputEventMouseMotion).position))
		return
	if event is InputEventMouseButton:
		_click(event as InputEventMouseButton)
		return
	var across: int = int(_grid().x)
	var steps: Dictionary[StringName, int] = {
		&"ui_left": -1, &"ui_right": 1, &"ui_up": -across, &"ui_down": across
	}
	for action: StringName in steps:
		var at: int = _shown.find(chosen)
		var next: int = at + steps[action]
		var leaves: bool = action == &"ui_right" and (at % _a_page() + 1) % across == 0
		if event.is_action_pressed(action, true) and not leaves:
			if next >= 0 and next < _shown.size():
				picked.emit(_shown[next])
				accept_event()


func _click(button: InputEventMouseButton) -> void:
	if not button.pressed:
		return
	match button.button_index:
		MOUSE_BUTTON_LEFT:
			var index: int = _find(button.position)
			if index >= 0:
				picked.emit(index)
				accept_event()
		MOUSE_BUTTON_WHEEL_DOWN:
			turn_page(1)
			accept_event()
		MOUSE_BUTTON_WHEEL_UP:
			turn_page(-1)
			accept_event()


func _find(at: Vector2) -> int:
	var here: PackedInt32Array = on_page()
	for place: int in here.size():
		if place_of(place).has_point(at):
			return here[place]
	return -1


func _point_at(index: int) -> void:
	if index != _under_mouse:
		_under_mouse = index
		looked_at.emit(index)
		queue_redraw()


func _draw() -> void:
	if _shown.is_empty():
		_say_nothing_is_here()
	var here: PackedInt32Array = on_page()
	for place: int in here.size():
		if here[place] != chosen:
			_draw_card(here[place], place)
	if here.has(chosen):
		_draw_card(chosen, here.find(chosen))


func _say_nothing_is_here() -> void:
	var font: Font = get_theme_font(&"font", &"InkHandLabel")
	var letters: int = get_theme_font_size(&"font_size", &"CorkLabel")
	var place: Vector2 = Vector2(GAP, size.y * 0.4)
	draw_multiline_string(
		font, place, tr("SIEVE_NOTHING"), HORIZONTAL_ALIGNMENT_CENTER, size.x - GAP * 2.0, letters
	)


func _draw_card(index: int, place: int) -> void:
	var area: Rect2 = place_of(place)
	var is_chosen: bool = index == chosen
	var turn: float = 0.0 if is_chosen else sin(float(index) * 2.7) * TILT
	var zoom: float = 1.12 if is_chosen else (1.05 if index == _under_mouse else 1.0)
	draw_set_transform(area.get_center(), turn, Vector2.ONE * zoom)
	var local: Rect2 = Rect2(-area.size * 0.5, area.size)
	CorkBoard.draw_paper(self, local)
	var edge: float = maxf(area.size.x * 0.06, 3.0)
	var photo: Rect2 = local.grow(-edge)
	draw_rect(photo, Palette.NIGHT_DEEP)
	BloomPicture.draw_picture(self, _recipes[index].bloom(), photo)
	if _faded.has(index):
		draw_rect(photo, Color(Palette.PAPER, FADED))
		var slash: Vector2 = photo.size * 0.3
		draw_line(-slash, slash, Color(Palette.INK_RED, 0.8), 4.0, true)
	if is_chosen:
		var ring: Color = Palette.ACCENT_BRIGHT if has_focus() else Palette.ACCENT
		draw_rect(local.grow(2.0), ring, false, 5.0 if has_focus() else 3.5)
	draw_set_transform(Vector2.ZERO)
	var pin: Vector2 = area.get_center() - Vector2(0.0, area.size.y * 0.5 * zoom - 2.0)
	CorkBoard.draw_pin(self, pin, PIN_COLOURS[index % PIN_COLOURS.size()])
