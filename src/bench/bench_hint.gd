class_name BenchHint
extends PanelContainer
## The one hint at the bottom of the bench: a key and a sentence. It goes away once the player
## has done the thing, and comes back when the hand has rested for a while.

const REST: float = 9.0
const WIDE: float = 900.0
const NARROW: float = 60.0
## Ending of the texts for those who press once instead of holding.
const ONCE: String = "_ONCE"
## Lessons whose thing the mouse simply clicks on.
const TAKEN: Array[int] = [
	BenchCoach.Lesson.STAR,
	BenchCoach.Lesson.TOOL,
	BenchCoach.Lesson.WHEEL,
	BenchCoach.Lesson.LAYER,
]
## Input and text of every lesson. The text of LAY depends on the tool.
const LESSONS: Dictionary[int, Array] = {
	BenchCoach.Lesson.CASING: [&"use", "HELP_CASING"],
	BenchCoach.Lesson.LAY: [&"use", ""],
	BenchCoach.Lesson.STAR: [&"star_next", "HELP_TAKE_STAR"],
	BenchCoach.Lesson.TOOL: [&"tool_next", "HELP_TAKE_TOOL"],
	BenchCoach.Lesson.WHEEL: [&"symmetry_next", "HELP_WHEEL"],
	BenchCoach.Lesson.ERASE: [&"erase", "HELP_ERASE"],
	BenchCoach.Lesson.LAYER: [&"layer_next", "HELP_LAYER"],
	BenchCoach.Lesson.CHARGE: [&"use", "HELP_CHARGE"],
	BenchCoach.Lesson.CLOSE: [&"use", "HELP_CLOSE"],
	BenchCoach.Lesson.WRAP: [&"use", "HELP_WRAP"],
	BenchCoach.Lesson.FUSE: [&"use", "HELP_FUSE"],
	BenchCoach.Lesson.TWICE: [&"use", "HELP_TWICE"],
	BenchCoach.Lesson.HANDFUL: [&"erase", "HELP_HANDFUL"],
}

var _campaign: Campaign
var _view: BenchView
var _key: HintBar = HintBar.new()
var _text: Label = Ui.label("", &"", true)
var _said: String = "-"
var _shown: String = "-"


func _init(campaign: Campaign, view: BenchView) -> void:
	_campaign = campaign
	_view = view
	theme_type_variation = &"HudPanel"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var row: HBoxContainer = Ui.row(14)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_key.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(_key)
	row.add_child(_text)
	add_child(row)


func _process(_delta: float) -> void:
	refresh()


## Text key of the hint that is shown now, "" when there is none.
func said() -> String:
	return _said


func refresh() -> void:
	var pair: Array = _now()
	var action: StringName = pair[0]
	var help: String = pair[1]
	var text: String = _held_or_once(help)
	var shown: String = "%s %s" % [action, text]
	if shown == _shown:
		return
	_shown = shown
	_said = text
	visible = not text.is_empty()
	# The rule for the fuse lies on the right half of the bench.
	var is_at_rule: bool = _campaign.bench.step == BenchState.Step.FUSE
	size_flags_horizontal = Control.SIZE_SHRINK_BEGIN if is_at_rule else Control.SIZE_SHRINK_CENTER
	if not visible:
		return
	_key.set_hints([action], [""])
	_text.text = text
	var font: Font = _text.get_theme_font("font")
	var wide: float = (
		font
		. get_string_size(
			tr(text), HORIZONTAL_ALIGNMENT_LEFT, -1, _text.get_theme_font_size("font_size")
		)
		. x
	)
	_text.custom_minimum_size.x = clampf(wide + 4.0, NARROW, WIDE)
	reset_size()


func _now() -> Array:
	var bench: BenchState = _campaign.bench
	if bench.step == BenchState.Step.READY:
		return [&"use", ""]
	var note: String = TwistNote.now(bench, _view.tool)
	if not note.is_empty():
		return [&"erase" if note == "TWIST_INES" else &"use", note]
	var is_before_work: bool = bench.step <= BenchState.Step.STARS and bench.points().is_empty()
	if not _view.errand.is_empty() and is_before_work:
		return [&"store", "HELP_STORE"]
	if bench.step == BenchState.Step.STARS and bench.room_left() < 1:
		return [&"advance", "HELP_FULL"]
	var lesson: int = _view.coach.lesson(
		bench, _view.tool, _view.kinds.size(), _view.tools.size(), _campaign.recipes.size()
	)
	if lesson == BenchCoach.NONE:
		return [&"use", _view.current().help_key() if _view.idle > REST else ""]
	var row: Array = LESSONS[lesson]
	var text: String = row[1]
	var is_taken: bool = InputHints.device == InputGlyphs.Device.MOUSE and TAKEN.has(lesson)
	var action: StringName = &"use" if is_taken else row[0]
	return [action, _view.current().help_key() if text.is_empty() else text]


## Holding and pressing once are told apart where it matters.
func _held_or_once(text: String) -> String:
	var other: String = text + ONCE
	var is_known: bool = Settings.data.toggle_holds and not text.is_empty()
	return other if is_known and tr(other) != other else text


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED:
		_shown = "-"
