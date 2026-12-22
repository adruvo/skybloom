class_name BayLab
extends StageLab
## The open bay after a whole story, for looking at. Started by the look lab.
##   freebay    box, shows, bench, board, result and the menu       replay    replay and photographs

const LABS: PackedStringArray = ["freebay", "replay", "demo"]
const POSES: Array[Array] = [
	["shore", Vector3(3.0, 2.2, -21.0), 0.0, 18.0, 62.0],
	["water", Vector3(-70.0, 3.0, -150.0), -28.0, 27.0, 70.0],
	["above", Vector3(40.0, 150.0, -40.0), 8.0, -14.0, 60.0],
	["close", Vector3(12.0, 92.0, -205.0), 6.0, 12.0, 58.0],
]


func has(lab: String) -> bool:
	return LABS.has(lab)


func run(lab: String) -> void:
	Settings.set_language(language)
	Save.use_path("user://look_lab_save.json")
	Save.data["story"] = _whole_story()
	Save.data["bay"] = OpenBay.opened_by(Campaign.from_dict(Fields.table(Save.data, "story")), {})
	SceneRouter.to_bay = true
	PhotoAlbum.root = ProjectSettings.globalize_path(StageLab.OUT)
	match lab:
		"freebay":
			await _bay()
		"replay":
			await _replay()
		"demo":
			await _demo()
	SceneRouter.to_bay = false


## Every commission of the story met, as the known plans meet it.
func _whole_story() -> Dictionary:
	var story: Campaign = Campaign.new()
	for id: String in Wishes.ids():
		var wish: Wish = Wishes.find(id)
		var plan: ShellPlan = KnownPlans.of(id)
		story.recipes.append(Recipe.new(id, PlanPacker.pack(plan, wish).design, 1.0))
		story.verdicts[id] = Verdict.new()
	story.evening = Calendar.size() - 1
	story.phase = Campaign.Phase.CREDITS
	return story.to_dict()


func _bay() -> void:
	var room: Game = await _open()
	await _wait(2.2)
	await _screen("bay_box")
	var stage: BayStage = room.stage
	stage.box.cards.picked.emit(7)
	await _wait(4.2)
	await _screen("bay_picked")
	var bay: OpenBay = room.campaign
	bay.make_shell()
	await _wait(1.4)
	await _screen("bay_bench")
	bay.bench.load_design(PlanPacker.pack(KnownPlans.of(bay.wish().id)).design)
	await _wait(1.4)
	await _screen("bay_ready")
	bay.deliver()
	await _wait(4.4)
	await _screen("bay_made")
	_compose(bay)
	bay.keep_night()
	bay.change_night(Shows.Place.HILL, 3, 7, 1)
	bay.keep_night()
	(room.stage as BayStage)._open_page(true)
	(room.stage as BayStage).shelf.night_changed.emit()
	await _wait(1.6)
	await _screen("bay_nights")
	bay.plan_show()
	await _wait(1.6)
	await _screen("bay_board")
	room.free()
	var menu: Control = (load(SceneRouter.MAIN_MENU) as PackedScene).instantiate()
	add_child(menu)
	await _wait(3.0)
	await _screen("bay_menu")
	menu.free()


## The last page of the demo and its small bay.
func _demo() -> void:
	Platform.entitlements = Entitlements.new(Platform.backend, true, {})
	SceneRouter.to_bay = false
	var story: Campaign = Campaign.from_dict(Fields.table(Save.data, "story"))
	story.recipes.resize(6)
	story.evening = OpenBay.DEMO_EVENING + 1
	story.phase = Campaign.Phase.PAGE
	Save.data["story"] = story.to_dict()
	Save.data["bay"] = OpenBay.opened_by(story, {}, true)
	var room: Game = await _open()
	await _wait(3.0)
	await _screen("demo_end")
	room.free()
	SceneRouter.to_bay = true
	room = await _open()
	await _wait(1.6)
	await _screen("demo_bay")
	var bay: OpenBay = room.campaign
	bay.make_shell()
	bay.bench.choose_casing(Casings.Id.SIX)
	bay.bench.advance()
	await _wait(2.0)
	await _screen("demo_bench")
	room.free()


func _compose(bay: OpenBay) -> void:
	bay.change_night(Shows.Place.PIER, 1, 5, 3)
	ShowComposer.compose(bay.programme, bay.show_recipes())


func _replay() -> void:
	var room: Game = await _open()
	var bay: OpenBay = room.campaign
	_compose(bay)
	bay.keep_night()
	var replay: Replay = Replay.new(room.world, ShowTape.of_night(bay.book.nights[0]))
	room.open_overlay(replay)
	replay._set_running(false)
	await _wait(0.5)
	replay._go_to(12.0)
	await _screen("replay_bar")
	for moment: float in [27.0, 56.0]:
		for pose: Array in POSES:
			replay._go_to(moment)
			replay.camera.place = pose[1]
			replay.camera.turn = pose[2]
			replay.camera.tilt = pose[3]
			replay.camera.view = pose[4]
			await _wait(0.4)
			await _screen("replay_%s_%d" % [pose[0], int(moment)])
	for moment: float in [26.0, 54.0]:
		replay._go_to(moment)
		replay.camera.place = POSES[0][1]
		replay.camera.turn = POSES[0][2]
		replay.camera.tilt = POSES[0][3]
		await _wait(0.4)
		await replay.expose()
		await _screen("replay_long_%d" % int(moment))
	replay.close()
	await _wait(1.0)
	await _screen("replay_after")
	room.free()


func _open() -> Game:
	var room: Game = (load(SceneRouter.GAME) as PackedScene).instantiate()
	add_child(room)
	await _wait(1.0)
	return room


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout
