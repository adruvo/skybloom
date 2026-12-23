class_name ShellPortrait
extends PanelContainer
## One shell large enough to judge: its picture, its name and what it does, over the board.

const WIDE: float = 330.0
const PICTURE: float = 210.0
## With less room than this the words stand alone.
const LEAST_PICTURE: float = 80.0
const GAP: int = 6
## Letters of a long name when the board leaves little room.
const SMALL_NAME: int = 28

## Height there is for the whole card.
var _room: float = INF
var _picture: BloomPicture = BloomPicture.new(null, PICTURE)
var _name: Label = Ui.plain("", &"InkNameLabel", true)
var _words: Label = Ui.plain("", &"InkDimLabel", true)


func _init() -> void:
	theme_type_variation = &"SlipPanel"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var column: VBoxContainer = Ui.column(GAP)
	column.custom_minimum_size = Vector2(WIDE, 0.0)
	_picture.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	for label: Label in [_name, _words]:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	for part: Control in [_picture, _name, _words]:
		column.add_child(part)
	add_child(column)


func show_recipe(recipe: Recipe) -> void:
	_picture.show_bloom(recipe.bloom())
	_name.text = tr(recipe.name_key())
	_words.text = TraitWords.sentence(recipe.traits())
	_arrange()


## Keeps the whole card in a room so high: the picture gives way to a long name, not the words.
func fit(room: float) -> void:
	_room = room
	_arrange()


func _arrange() -> void:
	if not is_inside_tree():
		return
	_name.remove_theme_font_size_override(&"font_size")
	var words: float = _words_high()
	if words > _room:
		_name.add_theme_font_size_override(&"font_size", SMALL_NAME)
		words = _words_high()
	var side: float = minf(_room - words - float(GAP), PICTURE)
	visible = words <= _room
	_picture.visible = side >= LEAST_PICTURE
	_picture.custom_minimum_size = Vector2(side, side)
	_picture.queue_redraw()
	reset_size()


## Height of the card without its picture.
func _words_high() -> float:
	var edges: float = get_theme_stylebox(&"panel").get_minimum_size().y
	return _high(_name) + _high(_words) + float(GAP) + edges


static func _high(label: Label) -> float:
	var font: Font = label.get_theme_font(&"font")
	var letters: int = label.get_theme_font_size(&"font_size")
	return font.get_multiline_string_size(label.text, HORIZONTAL_ALIGNMENT_CENTER, WIDE, letters).y
