class_name ReadyCard
extends PanelContainer
## The finished shell: send a test over the bay or hand it over.

signal test_requested
signal deliver_requested

var _campaign: Campaign
var _test: Button
var _seen: VBoxContainer = Ui.column(4)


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
	column.add_child(Ui.button("READY_DELIVER", deliver_requested.emit, &"PaperButton"))
	column.add_child(Ui.button("READY_CHANGE", _campaign.bench.back, &"PaperButton"))


func set_open(open: bool) -> void:
	if open == visible and _seen.get_child_count() > 0:
		return
	visible = open
	if open:
		Ui.clear(_seen)
		_seen.add_child(Ui.label("READY_TEXT", &"InkDimLabel", true))
		UiOverlay.focus(_test)


func show_flight(traits: BloomTraits) -> void:
	Ui.clear(_seen)
	_seen.add_child(Ui.label("READY_SEEN", &"InkDimLabel"))
	for word: String in TraitWords.words(traits):
		_seen.add_child(Ui.plain(word, &"InkHandLabel"))
	UiOverlay.focus(_test)
