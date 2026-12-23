class_name ShowLab
extends BayLab
## Everything around a show after a whole story, for looking at. Started by the look lab.
##   nights     the kept shows in the bay and in the notebook, also after an old save

const ROOMS: PackedStringArray = ["nights"]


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
