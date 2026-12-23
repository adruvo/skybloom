class_name ShellFilter
extends VBoxContainer
## Over the photographs: a row of swatches, and slips that ask for a loudness, a length, a size or a
## figure. A press on a slip goes on to its next word. Only shells that answer to all of it stay.

signal filtered(sieve: ShellSieve)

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


## A slip that says what it lets through. To begin with only what it could ask for.
class Slip:
	extends Button
	signal turned

	## Values it goes through, and the key of the word for each. The first lets everything pass.
	var values: PackedInt32Array = PackedInt32Array()
	var words: PackedStringArray = PackedStringArray()
	## Finds out what there is to ask for, just before somebody does.
	var prepare: Callable
	var _at: int = 0

	func _init(any: String) -> void:
		theme_type_variation = &"PaperSmallButton"
		toggle_mode = true
		add(ShellSieve.ANY, any)
		text = any
		pressed.connect(_turn)

	func add(value: int, word: String) -> void:
		values.append(value)
		words.append(word)

	func value() -> int:
		return values[_at]

	func _turn() -> void:
		if prepare.is_valid():
			prepare.call()
		_at = (_at + 1) % values.size()
		text = words[_at]
		set_pressed_no_signal(_at > 0)
		turned.emit()


var _recipes: Array[Recipe] = []
var _swatches: Array[Swatch] = []
var _sieve: ShellSieve = ShellSieve.new()
var _loudness: Slip = Slip.new("SIEVE_LOUDNESS")
var _duration: Slip = Slip.new("SIEVE_DURATION")
var _casing: Slip = Slip.new("SIEVE_SIZE")
var _shape: Slip = Slip.new("SIEVE_SHAPE")
## Works while the player looks at the photographs, so that the first question is answered at once.
var _measure: ShellMeasure = ShellMeasure.new()


func _init(recipes: Array[Recipe]) -> void:
	_recipes = recipes
	add_theme_constant_override("separation", 6)
	var row: HFlowContainer = _add_row()
	_add_swatch(row, -1, PackedInt32Array())
	for group: Array in GROUPS:
		var colours: PackedInt32Array = PackedInt32Array(group)
		for recipe: Recipe in recipes:
			if ShellSieve.has_colour(recipe, colours):
				_add_swatch(row, colours[0], colours)
				break
	_swatches[0].button_pressed = true
	for step: int in 3:
		_loudness.add(step, "WORD_LOUDNESS_%d" % step)
		_duration.add(step, "WORD_DURATION_%d" % step)
	for casing: int in Casings.COUNT:
		if recipes.any(_is_in.bind(casing)):
			_casing.add(casing, Casings.name_key(casing))
	row = _add_row()
	for slip: Slip in [_loudness, _duration, _casing, _shape]:
		slip.turned.connect(_sift)
		row.add_child(slip)
	_shape.prepare = _know_the_shapes


func _ready() -> void:
	_measure.start(_recipes)


func _exit_tree() -> void:
	_measure.finish()


func swatches() -> int:
	return _swatches.size()


func _add_row() -> HFlowContainer:
	var row: HFlowContainer = HFlowContainer.new()
	row.add_theme_constant_override("h_separation", 6)
	row.add_theme_constant_override("v_separation", 6)
	add_child(row)
	return row


func _is_in(recipe: Recipe, casing: int) -> bool:
	return recipe.design.casing == casing


func _add_swatch(row: Control, colour: int, colours: PackedInt32Array) -> void:
	var swatch: Swatch = Swatch.new(colour)
	swatch.pressed.connect(_choose.bind(swatch, colours))
	_swatches.append(swatch)
	row.add_child(swatch)


func _choose(swatch: Swatch, colours: PackedInt32Array) -> void:
	for other: Swatch in _swatches:
		other.button_pressed = other == swatch
	_sieve.colours = colours
	_sift()


## Which figures are in the box is only known once every shell has been measured.
func _know_the_shapes() -> void:
	if _shape.values.size() > 1:
		return
	_measure.finish()
	for shape: int in BloomShape.KEYS.size():
		if _recipes.any(_is_shaped.bind(shape)):
			_shape.add(shape, BloomShape.KEYS[shape])


func _is_shaped(recipe: Recipe, shape: int) -> bool:
	return recipe.traits().shape == shape


func _sift() -> void:
	_sieve.loudness = _loudness.value()
	_sieve.duration = _duration.value()
	_sieve.casing = _casing.value()
	_sieve.shape = _shape.value()
	if _sieve.is_measuring():
		_measure.finish()
	filtered.emit(_sieve)
