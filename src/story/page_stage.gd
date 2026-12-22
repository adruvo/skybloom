class_name PageStage
extends Stage
## An evening begins with a page of Ilse's notebook.

## The room is seen before the paper covers half of it.
const LOOK_ROUND: float = 1.1


func _begin() -> void:
	world.send_home()
	world.disperse_crowd()
	world.travel(Shows.Place.PIER)
	world.go("room")
	Audio.play_sfx(&"page")
	var page: String = Calendar.page(campaign.evening)
	var column: VBoxContainer = Ui.column(12)
	column.add_child(Ui.plain(Calendar.title("PAGE_EVENING", campaign.evening), &"InkDimLabel"))
	column.add_child(Ui.label(page + "_TITLE", &"InkHeaderLabel", true))
	var text: Label = Ui.label(page + "_TEXT", &"InkHandLabel", true)
	text.custom_minimum_size = Vector2(860.0, 0.0)
	text.add_theme_font_size_override("font_size", 36)
	column.add_child(text)
	var go_on: Button = Ui.button("PAGE_CLOSE", campaign.go_on, &"PaperButton")
	go_on.size_flags_horizontal = Control.SIZE_SHRINK_END
	column.add_child(go_on)
	var paper: PanelContainer = Ui.panel(&"PaperPanel", column)
	Ui.place(self, paper, Ui.END, Ui.MIDDLE, 60)
	Juice.fade_in(paper, 0.5, LOOK_ROUND)
	UiOverlay.focus(go_on)
