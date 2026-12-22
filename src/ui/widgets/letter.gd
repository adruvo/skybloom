class_name Letter
extends PanelContainer
## A handwritten sheet of paper with buttons under the text. It grows with its text until the
## screen is full; what is longer scrolls, and the buttons always stay on the screen.

const WIDE: float = 900.0
const TEXT_SIZE: int = 34
const SEPARATION: int = 14
## Keeps a note from reading like the last line of the letter.
const NOTE_GAP: float = 12.0

var scroll: ReadingScroll

var _column: VBoxContainer = Ui.column(SEPARATION)
var _buttons: HBoxContainer = Ui.row(SEPARATION)


## margin is the room that stays free above and below the paper.
func _init(title: String, text: String, margin: int) -> void:
	theme_type_variation = &"PaperPanel"
	var words: Label = Ui.label(text, &"InkHandLabel", true)
	words.custom_minimum_size = Vector2(WIDE, 0.0)
	words.add_theme_font_size_override("font_size", TEXT_SIZE)
	scroll = ReadingScroll.new(words, self, float(margin))
	_buttons.alignment = BoxContainer.ALIGNMENT_END
	_column.add_child(Ui.label(title, &"InkHeaderLabel", true))
	_column.add_child(scroll)
	_column.add_child(_buttons)
	add_child(_column)


## A small line above the title.
func add_heading(line: Label) -> void:
	_column.add_child(line)
	_column.move_child(line, 0)


## A small line between the text and the buttons.
func add_note(line: Label) -> void:
	var gap: Control = Control.new()
	gap.custom_minimum_size = Vector2(0.0, NOTE_GAP)
	_column.add_child(gap)
	_column.move_child(gap, _buttons.get_index())
	_column.add_child(line)
	_column.move_child(line, _buttons.get_index())


func add_button(button: Button) -> void:
	_buttons.add_child(button)
