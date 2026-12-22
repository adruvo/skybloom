class_name ResultStage
extends Stage
## After the last smoke: what the town says, why, and what it paid.

const HAND_PARTS: int = 3


func _begin() -> void:
	world.travel(Shows.place(campaign.show_id()))
	world.gather_crowd(World.CROWD.size())
	world.crowd_feels(Verdict.Mood.HAPPY)
	world.go("crowd")
	Audio.play_sfx(&"coins")
	var excitement: Excitement = Excitement.of(campaign.programme, campaign.show_recipes())
	var stars: int = excitement.stars()
	var column: VBoxContainer = Ui.column(16)
	column.custom_minimum_size = Vector2(760.0, 0.0)
	column.add_child(Ui.label("RESULT_TITLE", &"InkHeaderLabel"))
	column.add_child(Ui.label("RESULT_TOWN_%d" % stars, &"InkHandLabel", true))
	column.add_child(Ui.plain(tr("RESULT_SCORE") % campaign.show_score, &"InkNameLabel"))
	for rule: int in Excitement.RULE_KEYS.size():
		var count: int = excitement.count(rule)
		if count > 0:
			column.add_child(_rule_row(rule, count))
	if campaign.show_hand.size() == HAND_PARTS:
		column.add_child(_hand_row())
	column.add_child(Ui.plain(tr("RESULT_PAY") % campaign.show_money, &"InkNameLabel"))
	var row: HBoxContainer = Ui.row(14)
	row.alignment = BoxContainer.ALIGNMENT_END
	row.add_child(Ui.button("RESULT_AGAIN", campaign.plan_again, &"PaperButton"))
	var go_on: Button = Ui.button("RESULT_NEXT", campaign.go_on, &"PaperButton")
	row.add_child(go_on)
	column.add_child(row)
	var paper: PanelContainer = Ui.panel(&"PaperPanel", column)
	Ui.place(self, paper, Ui.MIDDLE, Ui.MIDDLE, 0)
	Juice.fade_in(paper, 0.4)
	UiOverlay.focus(go_on)
	Platform.backend.unlock_achievement(GameConfig.ACHIEVEMENT_FIRST_SHOW)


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


func _rule_row(rule: int, count: int) -> Control:
	var row: HBoxContainer = Ui.row(14)
	var good: bool = not PlanBoard.is_bad(rule)
	row.add_child(GradeMark.new(WishTrait.Grade.HIT if good else WishTrait.Grade.TOO_MUCH, 30.0))
	var text: Label = Ui.label(Excitement.RULE_KEYS[rule] + "_TEXT", &"InkLabel", true)
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(text)
	row.add_child(Ui.plain("x%d" % count, &"InkDimLabel"))
	return row
