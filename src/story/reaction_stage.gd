class_name ReactionStage
extends Stage
## The shell flies for the one who asked. Then they turn round and say, part by part, what
## it was to them.

enum Beat { FLIGHT, AWE, WORDS, LEAVING }

const LOOK_SECONDS: float = 1.0
const LONGEST_LOOK: float = 5.5
## How long we look at the face before it turns round to us.
const AWE_SECONDS: float = 2.8
const WIDE: float = 520.0
const MARGIN: int = 44

var _beat: Beat = Beat.FLIGHT
var _wait: float = 0.0
var _wish: Wish
var _verdict: Verdict
var _speech: SpeechBox
var _card: VBoxContainer
var _scroll: ReadingScroll
var _said: int = -1
var _skip: HintBar


func _begin() -> void:
	_wish = campaign.wish()
	_verdict = campaign.answer()
	world.welcome(_wish.person, _wish.guest)
	world.customer.relax()
	world.take_to_rail()
	world.go("crowd")
	var recipe: Recipe = campaign.recipes[-1]
	Audio.play_sfx(&"match")
	var burst: float = world.launch_wish(_wish, recipe.bloom(), LOOK_SECONDS)
	_wait = burst + clampf(recipe.bloom().duration * 0.62, 2.2, LONGEST_LOOK)
	_skip = HintBar.new()
	_skip.set_hints([&"advance"], ["HINT_SKIP"])
	Ui.place(self, _skip, Ui.END, Ui.END)


func music() -> StringName:
	return &"music_menu"


func _process(delta: float) -> void:
	if _beat > Beat.AWE:
		return
	_wait -= delta
	if _wait > 0.0:
		return
	if _beat == Beat.FLIGHT:
		_beat = Beat.AWE
		_wait = AWE_SECONDS
		world.show_awe(campaign.recipes[-1].bloom())
		world.customers_feel(_verdict.mood())
	else:
		_speak()


func _unhandled_input(event: InputEvent) -> void:
	if _beat <= Beat.AWE and event.is_action_pressed(&"advance"):
		get_viewport().set_input_as_handled()
		_speak()


func _speak() -> void:
	_beat = Beat.WORDS
	_skip.queue_free()
	world.turn_customer(campaign.recipes.size())
	world.customers_feel(_verdict.mood())
	_card = Ui.column(16)
	_card.add_child(Ui.label(_wish.text_key("SHELL"), &"InkHeaderLabel", true))
	var paper: PanelContainer = PanelContainer.new()
	paper.theme_type_variation = &"SlipPanel"
	paper.custom_minimum_size = Vector2(WIDE, 0.0)
	_scroll = ReadingScroll.new(_card, paper, float(MARGIN))
	paper.add_child(_scroll)
	Ui.place(self, paper, Ui.END, Ui.START, MARGIN)
	_speech = SpeechBox.new()
	_speech.line_started.connect(_on_line_started)
	_speech.line_ended.connect(world.hush)
	_speech.finished.connect(_on_words_over)
	Ui.place(self, _speech, Ui.MIDDLE, Ui.END, MARGIN)
	_scroll.stays_above = _speech
	var mood: String = Verdict.Mood.keys()[_verdict.mood()]
	var lines: PackedStringArray = [_wish.text_key(mood)]
	for index: int in _wish.traits.size():
		lines.append(_wish.reaction_key(index, _verdict.grades[index]))
	lines.append(_wish.text_key("LEAVE"))
	_speech.values = {"lights": campaign.recipes[-1].traits().lights}
	_speech.say(VisitStage.person_key(_wish.person), lines)


func _on_line_started() -> void:
	world.let_talk(tr(_speech.current_line()))
	_said += 1
	var index: int = _said - 1
	if index >= 0 and index < _wish.traits.size():
		_add_mark(index)
	elif index == _wish.traits.size():
		_add_pay()


func _add_mark(index: int) -> void:
	var grade: WishTrait.Grade = _verdict.grades[index]
	var row: HBoxContainer = Ui.row(14)
	var lines: Array[TraitReading] = _wish.traits[index].readings(campaign.recipes[-1].traits())
	row.add_child(GradeMark.new(grade, 38.0, lines[0].has_direction()))
	var words: VBoxContainer = Ui.column(0)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.add_child(Ui.label(_wish.note_key(index), &"InkDimLabel", true))
	# The same words and numbers as on the card after a test.
	for line: TraitReading in lines:
		words.add_child(Ui.plain(ReadingWords.sentence(line), &"InkLabel", true))
	row.add_child(words)
	_card.add_child(row)
	Juice.fade_in(row, 0.3)
	Audio.play_ui(&"ui_confirm" if grade == WishTrait.Grade.HIT else &"ui_back")
	_show_last.call_deferred()


## What was written last is what the voice speaks of.
func _show_last() -> void:
	await get_tree().process_frame
	_scroll.scroll_vertical = int(_card.size.y)


func _add_pay() -> void:
	var text: String = tr("REACTION_PAY") % [campaign.gained_money, campaign.gained_name]
	_card.add_child(Ui.plain(text, &"InkNameLabel"))
	var before: int = campaign.reputation - campaign.gained_name
	if GoodName.step_of(campaign.reputation) > GoodName.step_of(before):
		_card.add_child(Ui.label(GoodName.title_key(campaign.reputation), &"InkHandLabel", true))
	if campaign.nail().has(_wish.id):
		_card.add_child(Ui.label("NAIL_HANGS", &"InkDimLabel", true))
	elif not campaign.again.is_empty():
		_card.add_child(Ui.label("NAIL_DOWN", &"InkDimLabel", true))
	var left: String = Keepsakes.left_by(_wish.id)
	if not left.is_empty() and campaign.again.is_empty():
		_card.add_child(Ui.label("KEEPSAKE_LEFT", &"InkDimLabel"))
		_card.add_child(Ui.label("KEEPSAKE_" + left, &"InkNameLabel", true))
		_card.add_child(Ui.label("KEEPSAKE_%s_TEXT" % left, &"InkDimLabel", true))
	Audio.play_sfx(&"coins")
	_show_last.call_deferred()


func _on_words_over() -> void:
	if _beat == Beat.LEAVING:
		return
	_beat = Beat.LEAVING
	world.send_home()
	world.bay.sky.clear()
	campaign.go_on()
