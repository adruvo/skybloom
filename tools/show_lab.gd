class_name ShowLab
extends BayLab
## Everything around a show after a whole story, for looking at. Started by the look lab.
##   nights     the kept shows in the bay and in the notebook, also after an old save
##   programme  the board while it refuses, while a passage is marked and laid, and sifted, at the
##              normal and at the biggest size of the interface
##   answer     the end of a night fired without a miss, what the harbour sends up, and the result
##   credits    the last shells of the credits and the end

const ROOMS: PackedStringArray = ["nights", "programme", "answer", "credits"]


func has(lab: String) -> bool:
	return ROOMS.has(lab)


func run(lab: String) -> void:
	Settings.use_path("user://look_lab.cfg")
	Settings.set_language(language)
	Save.use_path("user://look_lab_save.json")
	Settings.data.light_notice_seen = true
	match lab:
		"nights":
			await _nights()
		"programme":
			for scale: float in [1.0, SettingsData.UI_SCALE_MAX]:
				get_tree().root.content_scale_factor = scale
				await _programme("programme_%d_" % roundi(scale * 100.0))
			get_tree().root.content_scale_factor = 1.0
		"answer":
			for show: String in ["FIRST_LIGHT", "MIDSUMMER"]:
				await _answer(show)
		"credits":
			await _credits()
	SceneRouter.to_bay = false


func _nights() -> void:
	var story: Campaign = PlayedShows.story()
	Save.data["story"] = story.to_dict()
	Save.data["bay"] = OpenBay.opened_by(story, {})
	SceneRouter.to_bay = true
	var room: Game = await _open()
	(room.stage as BayStage)._open_page(true)
	await _screen("nights_story")
	var bay: OpenBay = room.campaign
	_compose(bay)
	bay.keep_night()
	bay.keep_night()
	(room.stage as BayStage)._open_page(true)
	await _screen("nights_own")
	room.free()
	Fields.table(Fields.table(Save.data, "bay"), "story").erase("kept_shows")
	room = await _open()
	(room.stage as BayStage)._open_page(true)
	await _screen("nights_old_save")
	room.free()
	SceneRouter.to_bay = false
	story.phase = Campaign.Phase.WEEK_END
	Save.data["story"] = story.to_dict()
	room = await _open()
	room.open_notebook()
	var book: Notebook = get_tree().root.find_child("NotebookOverlay", true, false)
	book._show_tab(Notebook.Tab.SHOWS)
	await _screen("nights_notebook")
	room.free()
	get_tree().paused = false


func _programme(label: String) -> void:
	SceneRouter.to_bay = false
	var story: Campaign = LastShow.story()
	story.phase = Campaign.Phase.SHOW_PLAN
	story.programme = story.new_programme()
	ShowComposer.compose(story.programme, story.show_recipes())
	Save.data["story"] = story.to_dict()
	var room: Game = await _open()
	var stage: PlanStage = room.stage
	var board: PlanBoard = stage.board
	var recipes: Array[Recipe] = room.campaign.show_recipes()
	var loud: int = 0
	while room.campaign.programme.may_open(loud, 10.0):
		loud += 1
	board.choose(loud)
	board.time = 28.0
	board.mortar = 1
	board.pointed.emit()
	board.use_cursor()
	await _screen(label + "refused")
	board.choose(_longest_name(recipes))
	board.begin_passage(64.0)
	board.time = 78.0
	await _screen(label + "marked")
	board.end_passage()
	board.time = 86.0
	await _screen(label + "in_hand")
	board.put_passage_away()
	board.time = 100.0
	board.pointed.emit()
	var filters: Array[Node] = stage.find_children("*", "ShellFilter", true, false)
	var filter: ShellFilter = filters[0]
	filter._loudness.pressed.emit()
	filter._shape.pressed.emit()
	filter._shape.pressed.emit()
	await _screen(label + "sifted")
	room.free()


## Not one shell late, and from the last spark on in real time.
func _answer(show: String) -> void:
	SceneRouter.to_bay = false
	var story: Campaign = LastShow.story()
	story.evening = Calendar.evening_of(show)
	story.phase = Campaign.Phase.SHOW_PLAN
	story.programme = story.new_programme()
	ShowComposer.compose(story.programme, story.show_recipes())
	Save.data["story"] = story.to_dict()
	var room: Game = await _open()
	room.campaign.by_hand = true
	room.campaign.go_on()
	await _wait(1.0)
	var stage: ShowStage = room.stage
	var late: PackedFloat32Array = PackedFloat32Array()
	late.resize(room.campaign.programme.cues.size())
	stage.run.recall(room.campaign.programme, late)
	stage.run.time = stage.run.dark_at() - FinaleAnswer.bloom().burst_at
	await _wait(FinaleAnswer.bloom().burst_at)
	await _screen("answer_%s_words" % show)
	await _wait(FinaleAnswer.PAUSE + FinaleAnswer.APART * 2.0 + 0.7)
	await _screen("answer_%s_sky" % show)
	while room.stage is ShowStage:
		await _wait(0.2)
	await _wait(1.0)
	await _screen("answer_%s_result" % show)
	room.free()


func _credits() -> void:
	SceneRouter.to_bay = false
	Save.data["story"] = LastShow.story().to_dict()
	var room: Game = await _open()
	await _wait(CreditsStage.FIRST_AT + CreditsStage.GAP + 2.4)
	await _screen("credits_first")
	var stage: CreditsStage = room.stage
	stage._next = room.campaign.recipes.size() - 6
	await _wait(5.0)
	await _screen("credits_last")
	await _press(&"advance")
	await _wait(1.6)
	await _screen("credits_skipped")
	room.free()


## The shell that needs the most room for its name.
func _longest_name(recipes: Array[Recipe]) -> int:
	var result: int = 0
	for index: int in recipes.size():
		if tr(recipes[index].name_key()).length() > tr(recipes[result].name_key()).length():
			result = index
	return result
