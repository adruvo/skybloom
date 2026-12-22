class_name PlanCards
extends Control
## Every shell there is for tonight, all at once: small photographs pinned in rows. They
## shrink as the collection grows, so nothing ever has to be scrolled.

signal picked(index: int)

const GAP: float = 7.0
const LARGEST: float = 118.0
const TILT: float = 0.035
const PIN_COLOURS: Array[Color] = [Palette.INK_RED, Palette.TEAL_INK, Palette.ACCENT]

var chosen: int = 0:
	set(value):
		chosen = value
		queue_redraw()

var _recipes: Array[Recipe] = []
var _under_mouse: int = -1


func _init(recipes: Array[Recipe]) -> void:
	_recipes = recipes
	focus_mode = Control.FOCUS_ALL
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	resized.connect(queue_redraw)
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)
	mouse_exited.connect(_point_at.bind(-1))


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


func place_of(index: int) -> Rect2:
	var grid: Vector2 = fit(_recipes.size(), size)
	var across: int = int(grid.x)
	var cell: Vector2 = Vector2(float(index % across), float(index / across))
	return Rect2(cell * (grid.y + GAP) + Vector2(GAP, GAP) * 0.5, Vector2(grid.y, grid.y))


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_point_at(_find((event as InputEventMouseMotion).position))
		return
	var button: InputEventMouseButton = event as InputEventMouseButton
	if button != null and button.pressed and button.button_index == MOUSE_BUTTON_LEFT:
		var index: int = _find(button.position)
		if index >= 0:
			picked.emit(index)
			accept_event()
		return
	var across: int = int(fit(_recipes.size(), size).x)
	var steps: Dictionary[StringName, int] = {
		&"ui_left": -1, &"ui_right": 1, &"ui_up": -across, &"ui_down": across
	}
	for action: StringName in steps:
		var next: int = chosen + steps[action]
		var leaves: bool = action == &"ui_right" and next % across == 0
		if event.is_action_pressed(action, true) and not leaves:
			if next >= 0 and next < _recipes.size():
				picked.emit(next)
				accept_event()


func _find(at: Vector2) -> int:
	for index: int in _recipes.size():
		if place_of(index).has_point(at):
			return index
	return -1


func _point_at(index: int) -> void:
	if index != _under_mouse:
		_under_mouse = index
		queue_redraw()


func _draw() -> void:
	for index: int in _recipes.size():
		if index != chosen:
			_draw_card(index)
	if chosen < _recipes.size():
		_draw_card(chosen)


func _draw_card(index: int) -> void:
	var area: Rect2 = place_of(index)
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
	if is_chosen:
		var ring: Color = Palette.ACCENT_BRIGHT if has_focus() else Palette.ACCENT
		draw_rect(local.grow(2.0), ring, false, 5.0 if has_focus() else 3.5)
	draw_set_transform(Vector2.ZERO)
	var pin: Vector2 = area.get_center() - Vector2(0.0, area.size.y * 0.5 * zoom - 2.0)
	CorkBoard.draw_pin(self, pin, PIN_COLOURS[index % PIN_COLOURS.size()])
