class_name PageStage
extends Stage
## An evening begins with a page of Ilse's notebook.

## The room is seen before the paper covers half of it.
const LOOK_ROUND: float = 1.1
const MARGIN: int = 40
const MOST_SLIPS: int = 4


func _begin() -> void:
	world.send_home()
	world.disperse_crowd()
	world.travel(Shows.Place.PIER)
	world.go("room")
	Audio.play_sfx(&"page")
	var page: String = Calendar.page(campaign.evening)
	var paper: Letter = Letter.new(page + "_TITLE", page + "_TEXT", MARGIN)
	paper.add_heading(Ui.plain(Calendar.title("PAGE_EVENING", campaign.evening), &"InkDimLabel"))
	PaperWear.mark(paper, campaign.evening + 1)
	if not campaign.nail().is_empty():
		paper.add_block(_nail())
	var go_on: Button = Ui.button("PAGE_CLOSE", campaign.go_on, &"PaperButton")
	paper.add_button(go_on)
	Ui.place(self, paper, Ui.END, Ui.MIDDLE, MARGIN)
	Juice.fade_in(paper, 0.5, LOOK_ROUND)
	UiOverlay.focus(go_on)


## The slips of those who would come back for a better one, the latest first.
func _nail() -> Control:
	var column: VBoxContainer = Ui.column(6)
	column.add_child(Ui.label("NAIL_TITLE", &"InkDimLabel", true))
	var row: HFlowContainer = HFlowContainer.new()
	row.add_theme_constant_override("h_separation", 10)
	row.add_theme_constant_override("v_separation", 8)
	var slips: PackedStringArray = campaign.nail()
	slips.reverse()
	for id: String in slips.slice(0, MOST_SLIPS):
		var key: String = Wishes.find(id).text_key("SHELL")
		row.add_child(Ui.button(key, campaign.try_again.bind(id), &"PaperSmallButton"))
	column.add_child(row)
	return column
