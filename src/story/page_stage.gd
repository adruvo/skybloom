class_name PageStage
extends Stage
## An evening begins with a page of Ilse's notebook.

## The room is seen before the paper covers half of it.
const LOOK_ROUND: float = 1.1
const MARGIN: int = 40


func _begin() -> void:
	world.send_home()
	world.disperse_crowd()
	world.travel(Shows.Place.PIER)
	world.go("room")
	Audio.play_sfx(&"page")
	var page: String = Calendar.page(campaign.evening)
	var paper: Letter = Letter.new(page + "_TITLE", page + "_TEXT", MARGIN)
	paper.add_heading(Ui.plain(Calendar.title("PAGE_EVENING", campaign.evening), &"InkDimLabel"))
	var go_on: Button = Ui.button("PAGE_CLOSE", campaign.go_on, &"PaperButton")
	paper.add_button(go_on)
	Ui.place(self, paper, Ui.END, Ui.MIDDLE, MARGIN)
	Juice.fade_in(paper, 0.5, LOOK_ROUND)
	UiOverlay.focus(go_on)
