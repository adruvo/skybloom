class_name WishSlip
extends PanelContainer
## What the customer said, on a slip at the edge of the bench. It never lies on the stars: the
## writing gets smaller, and when that is not enough the slip folds and opens under the hand.

const WIDE: float = 390.0
## Share of the screen that the slip may take from left to right, and the least that a line of
## writing needs.
const SHARE: float = 0.36
const NARROW: float = 230.0
const EDGES: float = 44.0
const SIZES: PackedInt32Array = [32, 29, 26, 23]
const PHOTO: float = 168.0
const MARGIN: float = 26.0
## Height of the name and the edges of the paper around the writing.
const AROUND: float = 84.0
## A photo makes the slip wider, so the writing next to it may be a little wider as well.
const PHOTO_GAP: int = 16

var _view: BenchView
var _wish: Wish
var _ask: Label
var _inside: HBoxContainer = Ui.row(PHOTO_GAP)
var _room: float = -1.0
var _folds: bool = false
## A photograph or a drawing lies next to the writing.
var _has_card: bool = false


func _init(wish: Wish, view: BenchView) -> void:
	_wish = wish
	_view = view
	theme_type_variation = &"SlipPanel"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var column: VBoxContainer = Ui.column(2)
	column.add_child(Ui.label(VisitStage.person_key(wish.person), &"InkDimLabel"))
	_ask = Ui.label(wish.text_key("ASK"), &"InkHandLabel", true)
	_ask.custom_minimum_size = Vector2(WIDE, 0.0)
	_inside.add_child(_ask)
	var card: Control = SketchCard.of_wish(wish, PHOTO)
	_has_card = card != null
	if _has_card:
		_inside.add_child(card)
	column.add_child(_inside)
	add_child(column)


func _process(_delta: float) -> void:
	var room: float = _view.shelf.free_above_case() - MARGIN
	if absf(room - _room) > 2.0:
		_room = room
		_fit()
	if _folds:
		var is_read: bool = get_global_rect().grow(8.0).has_point(_view.pointer.position)
		if is_read != _inside.visible:
			_inside.visible = is_read
			reset_size()


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED or what == NOTIFICATION_THEME_CHANGED:
		_room = -1.0


## True while only the name of the customer is shown until the hand comes near.
func is_folded() -> bool:
	return _folds and not _inside.visible


func _fit() -> void:
	var beside: float = PHOTO + float(PHOTO_GAP) if _has_card else 0.0
	var free: float = get_viewport_rect().size.x * SHARE - EDGES - beside
	var wide: float = clampf(free, NARROW, WIDE)
	_ask.custom_minimum_size.x = wide
	var text: String = tr(_wish.text_key("ASK"))
	var font: Font = _ask.get_theme_font("font")
	_folds = true
	for size_of: int in SIZES:
		var tall: float = (
			font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, wide, size_of).y
		)
		_ask.add_theme_font_size_override("font_size", size_of)
		if maxf(tall, PHOTO if _has_card else 0.0) + AROUND <= _room:
			_folds = false
			break
	_inside.visible = not _folds
	reset_size()
