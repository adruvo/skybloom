class_name WeekEndStage
extends Stage
## The morning after a show night: what lies on the step, and the way into the next week.

## The room is seen before the paper covers half of it.
const LOOK_ROUND: float = 1.1


func _begin() -> void:
	world.disperse_crowd()
	world.travel(Shows.Place.PIER)
	world.go("room")
	var show: String = campaign.show_id()
	var column: VBoxContainer = Ui.column(20)
	column.add_child(Ui.label(Shows.text_key(show, "AFTER_TITLE"), &"InkHeaderLabel", true))
	var part: String = "AFTER_TEXT" if campaign.shows.has(show) else "SKIPPED"
	var text: Label = Ui.label(Shows.text_key(show, part), &"InkHandLabel", true)
	text.custom_minimum_size = Vector2(800.0, 0.0)
	column.add_child(text)
	var is_last: bool = Calendar.is_last(campaign.evening)
	if is_last:
		column.add_child(Ui.label("STORY_SO_FAR", &"InkDimLabel", true))
	var row: HBoxContainer = Ui.row(14)
	row.alignment = BoxContainer.ALIGNMENT_END
	var leave: Button = Ui.button("PAUSE_TO_MENU", SceneRouter.go_to_menu, &"PaperButton")
	row.add_child(leave)
	column.add_child(row)
	var paper: PanelContainer = Ui.panel(&"PaperPanel", column)
	Ui.place(self, paper, Ui.END, Ui.MIDDLE, 110)
	Juice.fade_in(paper, 0.5, LOOK_ROUND)
	if is_last:
		UiOverlay.focus(leave)
		return
	var go_on: Button = Ui.button("WEEK_NEXT", campaign.go_on, &"PaperButton")
	row.add_child(go_on)
	UiOverlay.focus(go_on)


func music() -> StringName:
	return &"music_menu"


func allows_notebook() -> bool:
	return true
