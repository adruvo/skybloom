class_name WeekEndStage
extends Stage
## The end of the first week, and of what this version of the game holds.


func _begin() -> void:
	world.disperse_crowd()
	world.go("book")
	var column: VBoxContainer = Ui.column(20)
	column.add_child(Ui.label("WEEK_END_TITLE", &"InkHeaderLabel"))
	var text: Label = Ui.label("WEEK_END_TEXT", &"InkHandLabel", true)
	text.custom_minimum_size = Vector2(800.0, 0.0)
	column.add_child(text)
	column.add_child(Ui.label("WEEK_END_MORE", &"InkDimLabel", true))
	var leave: Button = Ui.button("PAUSE_TO_MENU", SceneRouter.go_to_menu, &"PaperButton")
	leave.size_flags_horizontal = Control.SIZE_SHRINK_END
	column.add_child(leave)
	var paper: PanelContainer = Ui.panel(&"PaperPanel", column)
	Ui.place(self, paper, Ui.END, Ui.MIDDLE, 110)
	Juice.fade_in(paper, 0.4)
	UiOverlay.focus(leave)


func music() -> StringName:
	return &"music_menu"


func allows_notebook() -> bool:
	return true
