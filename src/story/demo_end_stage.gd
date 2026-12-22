class_name DemoEndStage
extends Stage
## The end of the demo: everything that was made in the first week goes up once more over the
## pier, and a letter says how it goes on.

const FIRST_AT: float = 1.6
const GAP: float = 4.2
const MARGIN: int = 40
const LOOK: float = 1.4
## Share of the picture the letter covers from the right.
const COVERED: float = 0.52
const CROWD: int = 6

var _until: float = FIRST_AT
var _next: int = 0


func _begin() -> void:
	world.send_home()
	world.travel(Shows.Place.PIER)
	world.gather_crowd(CROWD)
	world.crowd_feels(Verdict.Mood.HAPPY)
	world.go("tip")
	var paper: Letter = Letter.new("DEMO_END_TITLE", "DEMO_END_TEXT", MARGIN)
	paper.add_button(Ui.button("PAUSE_TO_MENU", SceneRouter.go_to_menu, &"PaperButton"))
	if GameConfig.has_own_app():
		paper.add_button(Ui.button("DEMO_STORE", _to_store, &"PaperButton"))
	var bay: Button = Ui.button("DEMO_BAY", SceneRouter.go_to_bay, &"PaperButton")
	paper.add_button(bay)
	Ui.place(self, paper, Ui.END, Ui.MIDDLE, MARGIN)
	Juice.fade_in(paper, 0.6, LOOK)
	UiOverlay.focus(bay)


func music() -> StringName:
	return &"music_menu"


func _process(delta: float) -> void:
	_until -= delta
	if _until > 0.0 or campaign.recipes.is_empty():
		return
	_until = GAP
	world.launch_beside(campaign.recipes[_next].bloom(), -COVERED)
	_next = (_next + 1) % campaign.recipes.size()


func _to_store() -> void:
	Platform.backend.open_store_page(GameConfig.STEAM_APP_ID)
