class_name ReadyCard
extends PanelContainer
## The finished shell: send a test over the bay or hand it over.

signal test_requested
signal deliver_requested

## Kinds a gauge reads although nobody asked.
const GAUGED: Array[WishTrait.Kind] = [
	WishTrait.Kind.HEIGHT,
	WishTrait.Kind.SIZE,
	WishTrait.Kind.DURATION,
	WishTrait.Kind.LOUDNESS,
]
const WIDE: float = 470.0
const MARGIN: float = 26.0
## What is worth another try after a test. The trail below opens the other steps.
const CHANGES: Array[int] = [BenchState.Step.STARS, BenchState.Step.CHARGE, BenchState.Step.FUSE]

var _campaign: Campaign
var _test: Button
var _seen: VBoxContainer = Ui.column(10)
## What the sky showed last, or what the gauge says before it does.
var _shown: BloomTraits
var _has_flown: bool = false
var _change: HBoxContainer = Ui.row(8)
var _trail: Control


## trail is the way of the shell at the bottom of the screen, which stays free.
func _init(campaign: Campaign, trail: Control) -> void:
	_campaign = campaign
	_trail = trail
	theme_type_variation = &"PaperPanel"


func _ready() -> void:
	var column: VBoxContainer = Ui.column(12)
	column.custom_minimum_size = Vector2(WIDE, 0.0)
	add_child(column)
	column.add_child(Ui.label("READY_TITLE", &"InkHeaderLabel", true))
	# However much there is to read, the buttons below stay on the screen.
	var scroll: ReadingScroll = ReadingScroll.new(_seen, self, MARGIN)
	scroll.stays_above = _trail
	column.add_child(scroll)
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
	if not open:
		return
	_shown = null
	_has_flown = false
	Ui.clear(_seen)
	if _has_gauge():
		_shown = BloomAnalyser.measure(BloomBuilder.build(_campaign.bench.design))
		_write()
	else:
		_seen.add_child(Ui.label("READY_TEXT", &"InkDimLabel", true))
	UiOverlay.focus(_test)


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and _shown != null:
		_write()


func show_flight(traits: BloomTraits) -> void:
	_shown = traits
	_has_flown = true
	_write()
	UiOverlay.focus(_test)


func _write() -> void:
	Ui.clear(_seen)
	_seen.add_child(Ui.label("READY_SEEN" if _has_flown else "READY_GAUGE", &"InkDimLabel", true))
	var words: String = TraitWords.sentence(_shown)
	_seen.add_child(Ui.plain(words, &"InkHandLabel", true))
	var wish: Wish = _campaign.wish()
	if not wish.traits.is_empty():
		_seen.add_child(Ui.label("READY_ASKED", &"InkDimLabel"))
	var table: ReadingTable = ReadingTable.new()
	table.show_wish(wish, _shown, _unasked(wish))
	_seen.add_child(table)


func _has_gauge() -> bool:
	return _campaign.helped_by(Keepsakes.Effect.NUMBERS) > 0.0


func _unasked(wish: Wish) -> Array[WishTrait.Kind]:
	var result: Array[WishTrait.Kind] = []
	if _has_gauge():
		result.assign(GAUGED)
		for asked: WishTrait in wish.traits:
			result.erase(asked.kind)
	return result
