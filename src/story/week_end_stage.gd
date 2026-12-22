class_name WeekEndStage
extends Stage
## The morning after a show night: what lies on the step, and the way into the next week.

## The room is seen before the paper covers half of it.
const LOOK_ROUND: float = 1.1
const MARGIN: int = 40


func _begin() -> void:
	world.disperse_crowd()
	world.travel(Shows.Place.PIER)
	world.go("room")
	var show: String = campaign.show_id()
	var part: String = "AFTER_TEXT" if campaign.shows.has(show) else "SKIPPED"
	var paper: Letter = Letter.new(
		Shows.text_key(show, "AFTER_TITLE"), Shows.text_key(show, part), MARGIN
	)
	var is_last: bool = Calendar.is_last(campaign.evening)
	if is_last:
		paper.add_note(Ui.label("STORY_SO_FAR", &"InkDimLabel", true))
	var leave: Button = Ui.button("PAUSE_TO_MENU", SceneRouter.go_to_menu, &"PaperButton")
	paper.add_button(leave)
	Ui.place(self, paper, Ui.END, Ui.MIDDLE, MARGIN)
	Juice.fade_in(paper, 0.5, LOOK_ROUND)
	if is_last:
		UiOverlay.focus(leave)
		return
	var go_on: Button = Ui.button("WEEK_NEXT", campaign.go_on, &"PaperButton")
	paper.add_button(go_on)
	UiOverlay.focus(go_on)


func music() -> StringName:
	return &"music_menu"


func allows_notebook() -> bool:
	return true
