class_name ReadyCard
extends PanelContainer
## The finished shell: send a test over the bay or hand it over.

signal test_requested
signal deliver_requested

## What is worth another try after a test. The trail below opens the other steps.
const CHANGES: Array[int] = [BenchState.Step.STARS, BenchState.Step.CHARGE, BenchState.Step.FUSE]

var _campaign: Campaign
var _test: Button
var _seen: VBoxContainer = Ui.column(4)
## What the sky showed last, kept for a change of language.
var _shown: BloomTraits
var _change: HBoxContainer = Ui.row(8)


func _init(campaign: Campaign) -> void:
	_campaign = campaign
	theme_type_variation = &"PaperPanel"


func _ready() -> void:
	var column: VBoxContainer = Ui.column(16)
	column.custom_minimum_size = Vector2(440.0, 0.0)
	add_child(column)
	column.add_child(Ui.label("READY_TITLE", &"InkHeaderLabel", true))
	column.add_child(_seen)
	_test = Ui.button("READY_TEST", test_requested.emit, &"PaperButton")
	column.add_child(_test)
	var ready: String = "BAY_READY" if _campaign.is_open_bay() else "READY_DELIVER"
	column.add_child(Ui.button(ready, deliver_requested.emit, &"PaperButton"))
	column.add_child(Ui.label("READY_CHANGE", &"InkDimLabel"))
	for step: int in CHANGES:
		var key: String = BenchState.STEP_KEYS[step]
		var open: Callable = _campaign.bench.go_to.bind(step as BenchState.Step)
		var button: Button = Ui.button(key, open, &"PaperSmallButton")
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_change.add_child(button)
	column.add_child(_change)


func set_open(open: bool) -> void:
	if open == visible and _seen.get_child_count() > 0:
		return
	visible = open
	if open:
		_shown = null
		Ui.clear(_seen)
		_seen.add_child(Ui.label("READY_TEXT", &"InkDimLabel", true))
		UiOverlay.focus(_test)


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and _shown != null:
		show_flight(_shown)


func show_flight(traits: BloomTraits) -> void:
	_shown = traits
	Ui.clear(_seen)
	_seen.add_child(Ui.label("READY_SEEN", &"InkDimLabel"))
	for word: String in TraitWords.words(traits):
		_seen.add_child(Ui.plain(word, &"InkHandLabel"))
	var knows_all: bool = _campaign.helped_by(Keepsakes.Effect.NUMBERS) > 0.0
	for number: String in TraitWords.numbers(_campaign.wish(), traits, knows_all):
		_seen.add_child(Ui.plain(number, &"InkNameLabel", true))
	UiOverlay.focus(_test)
