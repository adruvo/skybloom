class_name ShellFilter
extends HFlowContainer
## A row of swatches over the photographs: only the shells with this colour stay on the board.

signal filtered(colours: PackedInt32Array)

const SIDE: float = 40.0
## Colours that look alike from the pier share a swatch. The first one paints it.
const GROUPS: Array[Array] = [
	[StarColours.Id.RED, StarColours.Id.CRIMSON],
	[StarColours.Id.ORANGE, StarColours.Id.AMBER, StarColours.Id.PEACH],
	[StarColours.Id.GOLD, StarColours.Id.LEMON],
	[StarColours.Id.GREEN, StarColours.Id.MINT],
	[StarColours.Id.BLUE, StarColours.Id.TEAL, StarColours.Id.SKY, StarColours.Id.INDIGO],
	[StarColours.Id.VIOLET, StarColours.Id.LILAC],
	[StarColours.Id.PINK, StarColours.Id.ROSE],
	[StarColours.Id.WHITE, StarColours.Id.SILVER],
]


## One swatch, painted like the stars themselves.
class Swatch:
	extends Button
	var colour: int = -1

	func _init(id: int) -> void:
		colour = id
		toggle_mode = true
		theme_type_variation = &"PaperSmallButton"
		custom_minimum_size = Vector2(SIDE, SIDE)
		if id < 0:
			text = "PLAN_ALL"
		else:
			tooltip_text = StarColours.KEYS[id]

	func _draw() -> void:
		if colour < 0:
			return
		var middle: Vector2 = size * 0.5
		draw_circle(middle, SIDE * 0.29, Palette.NIGHT_DEEP, true, -1.0, true)
		draw_circle(middle, SIDE * 0.23, StarColours.PAINT[colour], true, -1.0, true)
		if Settings.data.star_marks:
			var ink: Color = Color(Palette.NIGHT_DEEP, 0.9)
			MarkPen.draw(self, StarColours.mark(colour), middle, SIDE * 0.15, ink)


var _swatches: Array[Swatch] = []


func _init(recipes: Array[Recipe]) -> void:
	add_theme_constant_override("h_separation", 6)
	add_theme_constant_override("v_separation", 6)
	var everything: PackedInt32Array = PackedInt32Array()
	_add(-1, everything)
	for group: Array in GROUPS:
		var colours: PackedInt32Array = PackedInt32Array(group)
		for recipe: Recipe in recipes:
			if shows(recipe, colours):
				_add(colours[0], colours)
				break
	_swatches[0].button_pressed = true


## True when the shell burns in one of the colours. Every shell does when none is given.
static func shows(recipe: Recipe, colours: PackedInt32Array) -> bool:
	if colours.is_empty():
		return true
	for kind: int in recipe.design.kinds():
		if colours.has(StarKind.colour(kind)) or colours.has(StarKind.second(kind)):
			return true
	return false


func _add(colour: int, colours: PackedInt32Array) -> void:
	var swatch: Swatch = Swatch.new(colour)
	swatch.pressed.connect(_choose.bind(swatch, colours))
	_swatches.append(swatch)
	add_child(swatch)


func _choose(swatch: Swatch, colours: PackedInt32Array) -> void:
	for other: Swatch in _swatches:
		other.button_pressed = other == swatch
	filtered.emit(colours)
