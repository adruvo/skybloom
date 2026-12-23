class_name ResultStage
extends Stage
## After the last smoke: what the town says, why, and what it paid.

const HAND_PARTS: int = 3
const WIDE: float = 900.0
const MARGIN: int = 24
## Stars from which a show has gone well.
const WELL: int = 2
const ANSWER_KEYS: PackedStringArray = ["", "RESULT_ANSWER_ONE", "RESULT_ANSWER_THREE"]
const ANSWER_PICTURE: float = 84.0


func _begin() -> void:
	world.travel(campaign.show_place())
	world.gather_crowd(World.CROWD.size())
	world.crowd_feels(Verdict.Mood.HAPPY)
	world.go("crowd")
	Audio.play_sfx(&"coins")
	var excitement: Excitement = Excitement.of(campaign.programme, campaign.show_recipes())
	var stars: int = excitement.stars()
	var column: VBoxContainer = Ui.column(16)
	column.custom_minimum_size = Vector2(WIDE, 0.0)
	var title: String = "RESULT_TITLE"
	var says: String = "RESULT_TOWN_%d" % stars
	if not campaign.is_open_bay():
		var show: String = Calendar.show_of(campaign.evening)
		title = Shows.text_key(show, "TITLE")
		says = Shows.text_key(show, "WELL" if stars >= WELL else "FAIR")
	column.add_child(Ui.label(title, &"InkHeaderLabel"))
	column.add_child(Ui.label(says, &"InkHandLabel", true))
	column.add_child(Ui.plain(tr("RESULT_SCORE") % campaign.show_score, &"InkNameLabel"))
	# What there is to say about a big night is longer than a small screen: only that part scrolls.
	var paper: PanelContainer = Ui.panel(&"PaperPanel", column)
	column.add_child(ReadingScroll.new(_make_reasons(excitement), paper, float(MARGIN)))
	var go_on: Button = Ui.button("RESULT_NEXT", campaign.go_on, &"PaperButton")
	var row: HFlowContainer = HFlowContainer.new()
	row.alignment = FlowContainer.ALIGNMENT_END
	row.add_theme_constant_override("h_separation", 14)
	row.add_theme_constant_override("v_separation", 10)
	row.add_child(Ui.button("RESULT_AGAIN", campaign.plan_again, &"PaperButton"))
	row.add_child(Ui.button("RESULT_REPLAY", _replay, &"PaperButton"))
	if campaign.is_open_bay():
		go_on.text = "BAY_BACK"
		var keep: Button = Button.new()
		keep.text = "BAY_KEEP"
		keep.theme_type_variation = &"PaperButton"
		keep.pressed.connect(_keep.bind(keep))
		row.add_child(keep)
	else:
		column.add_child(Ui.plain(tr("RESULT_PAY") % campaign.show_money, &"InkNameLabel"))
	row.add_child(go_on)
	column.add_child(row)
	Ui.place(self, paper, Ui.MIDDLE, Ui.MIDDLE, 0)
	Juice.fade_in(paper, 0.4)
	UiOverlay.focus(go_on)
	Platform.backend.unlock_achievement(GameConfig.ACHIEVEMENT_FIRST_SHOW)


## First what the hand did and what it got for it, then what the town felt and why.
func _make_reasons(excitement: Excitement) -> Control:
	var result: VBoxContainer = Ui.column(12)
	var answer: FinaleAnswer.Kind = ShowTape.of_tonight(campaign).answer
	if answer != FinaleAnswer.Kind.NONE:
		result.add_child(_answer_row(answer))
	if campaign.show_hand.size() == HAND_PARTS:
		result.add_child(_hand_row())
	for rule: int in Excitement.RULE_KEYS.size():
		var count: int = excitement.count(rule)
		if count > 0:
			result.add_child(_rule_row(rule, count))
	return result


func _replay() -> void:
	overlay_wanted.emit(Replay.new(world, ShowTape.of_tonight(campaign)))


func _keep(button: Button) -> void:
	var bay: OpenBay = campaign
	button.disabled = bay.keep_night()
	Events.toast_requested.emit("BAY_KEPT" if button.disabled else "BAY_FULL")
	bay.touched.emit()


func music() -> StringName:
	return &"music_menu"


func _hand_row() -> Control:
	var row: HBoxContainer = Ui.row(14)
	var on_time: int = campaign.show_hand[0]
	var good: bool = on_time * 2 >= campaign.show_hand[1]
	row.add_child(GradeMark.new(WishTrait.Grade.HIT if good else WishTrait.Grade.TOO_LITTLE, 30.0))
	var says: String = tr("RESULT_HAND") % [on_time, campaign.show_hand[1], campaign.show_hand[2]]
	var text: Label = Ui.plain(says, &"InkLabel", true)
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(text)
	return row


## What the harbour sent up for this hand. A finale without an answer is not talked about.
func _answer_row(kind: FinaleAnswer.Kind) -> Control:
	var row: HBoxContainer = Ui.row(14)
	row.add_child(BloomPicture.new(FinaleAnswer.bloom(), ANSWER_PICTURE))
	var text: Label = Ui.label(ANSWER_KEYS[kind], &"InkLabel", true)
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(text)
	return row


func _rule_row(rule: int, count: int) -> Control:
	var row: HBoxContainer = Ui.row(14)
	var good: bool = not PlanBoard.is_bad(rule)
	row.add_child(GradeMark.new(WishTrait.Grade.HIT if good else WishTrait.Grade.TOO_MUCH, 30.0))
	var text: Label = Ui.label(Excitement.RULE_KEYS[rule] + "_TEXT", &"InkLabel", true)
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(text)
	row.add_child(Ui.plain("x%d" % count, &"InkDimLabel"))
	return row
