class_name Letter
extends PanelContainer
## A handwritten sheet of paper with buttons under the text. It grows with its text until the
## screen is full; what is longer scrolls, and the buttons always stay on the screen.

const WIDE: float = 900.0
const TEXT_SIZE: int = 34
## Who has more to say writes smaller and to the edge of the paper.
const MUCH: int = 500
const WIDER: float = 1000.0
const SMALLER: int = 31
## And still smaller, when another language needs more lines.
const SMALLEST: int = 28
const SEPARATION: int = 14

var scroll: ReadingScroll

var _words: Label
var _margin: float
var _column: VBoxContainer = Ui.column(SEPARATION)
var _buttons: HBoxContainer = Ui.row(SEPARATION)


## margin is the room that stays free above and below the paper.
func _init(title: String, text: String, margin: int) -> void:
	theme_type_variation = &"PaperPanel"
	_margin = margin
	_words = Ui.label(text, &"InkHandLabel", true)
	var is_long: bool = String(TranslationServer.translate(text)).length() > MUCH
	_words.custom_minimum_size = Vector2(WIDER if is_long else WIDE, 0.0)
	_words.add_theme_font_size_override("font_size", SMALLER if is_long else TEXT_SIZE)
	scroll = ReadingScroll.new(_words, self, float(margin))
	_buttons.alignment = BoxContainer.ALIGNMENT_END
	_column.add_child(Ui.label(title, &"InkHeaderLabel", true))
	_column.add_child(scroll)
	_column.add_child(_buttons)
	add_child(_column)


## Writes smaller until everything is on the sheet at once. What is too long even then scrolls.
func _ready() -> void:
	var others: float = get_combined_minimum_size().y - scroll.custom_minimum_size.y
	var room: float = get_viewport_rect().size.y - _margin * 2.0 - others
	var size_now: int = _words.get_theme_font_size("font_size")
	while size_now > SMALLEST and _height_at(size_now) > room:
		size_now -= 1
		_words.add_theme_font_size_override("font_size", size_now)


func _height_at(letters: int) -> float:
	var font: Font = _words.get_theme_font("font")
	var wide: float = _words.custom_minimum_size.x
	var says: String = tr(_words.text)
	var high: float = (
		font.get_multiline_string_size(says, HORIZONTAL_ALIGNMENT_LEFT, wide, letters).y
	)
	var lines: float = high / font.get_height(letters)
	return high + lines * _words.get_theme_constant("line_spacing")


## A small line above the title.
func add_heading(line: Label) -> void:
	_column.add_child(line)
	_column.move_child(line, 0)


## Something of its own between the text and the buttons.
func add_block(block: Control) -> void:
	_column.add_child(block)
	_column.move_child(block, _buttons.get_index())


func add_button(button: Button) -> void:
	_buttons.add_child(button)
