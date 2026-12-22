class_name ShellPortrait
extends PanelContainer
## One shell large enough to judge: its picture, its name and what it does, over the board.

const WIDE: float = 330.0
const PICTURE: float = 210.0

var _picture: BloomPicture = BloomPicture.new(null, PICTURE)
var _name: Label = Ui.plain("", &"InkNameLabel", true)
var _words: Label = Ui.plain("", &"InkDimLabel", true)


func _init() -> void:
	theme_type_variation = &"SlipPanel"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var column: VBoxContainer = Ui.column(6)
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
