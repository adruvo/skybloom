extends Node
## Renders fireworks at chosen moments for looking at: one sheet per star family, frame
## sequences, any colour. Run: godot --path . --resolution 1280x720 -- --lab=families
##   finale     sixty shells                          show    the first show, most of all its end
##   calm       the finale in photosensitivity mode
##   single     small shells as the game frames them
##   bay        the bay from every place outside     rooms    workshop and store, first and last
##   seasons    the bay in autumn, snow and ice, and the three views of a reaction
##   scales     the screens with the most text, interface at 100 and 150 percent
##   boards     the programme board and the launch place of the three story shows
##   families   every star family at its best moment      sequence:FAMILY  12 frames of one

## Behind the name of a room: the same pictures with Slovak words.
const SLOVAK: String = ":sk"
## Share of the burn at which each family looks most like itself.
const BEST_MOMENT: PackedFloat32Array = [
	0.42, 0.5, 0.6, 0.6, 1.12, 0.4, 0.5, 0.6, 0.55, 0.5, 1.6, 0.5, 0.6, 0.4
]
## The commission with the longest slip: a photo lies next to the words.
const PHOTO_EVENING: int = 12
const OUT: String = "res://out/lab"

var argument: String = "families"

var _language: String = "en"
var _bay: Bay
var _rig: CameraRig = CameraRig.new()


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	get_tree().current_scene.queue_free()
	Engine.max_fps = 0
	_bay = Bay.new()
	add_child(_bay)
	add_child(_rig)
	_rig.cut_to("pier")
	_rig.camera.make_current()
	for frame: int in 30:
		await get_tree().process_frame
	if argument.ends_with(SLOVAK):
		_language = "sk"
		argument = argument.trim_suffix(SLOVAK)
	if argument.begins_with("sequence:"):
		await _sequence(argument.get_slice(":", 1))
	elif argument == "bay":
		await _outside()
	elif argument == "workshop":
		await _workshop()
	elif argument == "people":
		await _people()
	elif argument == "show":
		await _show()
	elif argument == "single":
		await _single()
	elif argument == "bench":
		await _bench()
	elif argument == "rooms":
		await _rooms()
	elif argument == "seasons":
		await _seasons()
	elif argument == "scales":
		await _scales()
	elif argument == "boards":
		await _boards()
	elif argument == "finale":
		await _finale("finale")
	elif argument == "calm":
		Settings.use_path("user://look_lab.cfg")
		Settings.set_photosensitive(true)
		_bay.sky.calm = true
		await _finale("calm")
	else:
		await _families()
	get_tree().quit()


func _families() -> void:
	for family: int in StarFamilies.PLAYABLE:
		var key: String = StarFamilies.TABLE[family]["key"]
		var bloom: Bloom = BloomBuilder.build(Finale.sample(family))
		_bay.sky.clear()
		_bay.sky.launch(bloom, Bay.mortar(0, 1), 0.0)
		var share: float = BEST_MOMENT[family]
		await _shot(bloom.burst_at + StarFamilies.number(family, "burn") * share, key.to_lower())


func _sequence(key: String) -> void:
	for family: int in StarFamilies.PLAYABLE:
		if StarFamilies.TABLE[family]["key"] != key:
			continue
		var bloom: Bloom = BloomBuilder.build(Finale.sample(family))
		_bay.sky.launch(bloom, Bay.mortar(0, 1), 0.0)
		var span: float = StarFamilies.number(family, "burn") * 1.35
		for frame: int in 12:
			var at: float = bloom.burst_at - 0.3 + (span + 0.3) * float(frame) / 11.0
			await _shot(at, "seq_%s_%02d" % [key.to_lower(), frame])


## The bay without a shell, from every place outside the workshop.
func _outside() -> void:
	for shot: String in CameraRig.OUTSIDE:
		for place: int in range(1, CameraRig.SITES.size()):
			if shot.ends_with(CameraRig.SITES[place]):
				_bay.set_place(place as Shows.Place)
		_rig.cut_to(shot)
		await _shot(3.0, "bay_%s" % shot)


## Autumn, the first snow and the ice, from the places the player sees most, and people in front
## of all three views of the bay.
func _seasons() -> void:
	var world: World = World.new()
	add_child(world)
	var weather: Dictionary[String, Vector2] = {
		"autumn": Vector2(0.0, 0.0), "snow": Vector2(0.7, 0.0), "ice": Vector2(1.0, 1.0)
	}
	for label: String in weather:
		world.bay.set_season(weather[label].x, weather[label].y)
		for shot: String in ["pier", "crowd", "menu", "room", "hatch"]:
			world.go(shot, true)
			await _screen("season_%s_%s" % [label, shot])
		for number: int in World.FACES.size():
			world.welcome("edvin" if number == 1 else "marta", "ines" if number == 1 else "")
			world.take_to_rail()
			world.turn_customer(number)
			await get_tree().create_timer(1.2).timeout
			await _screen("season_%s_face_%d" % [label, number])
			world.send_home()
	world.free()


## The room from the places the camera stands in the game.
func _workshop() -> void:
	var workshop: Workshop = Workshop.new()
	add_child(workshop)
	for shot: String in CameraRig.SHOTS:
		_rig.cut_to(shot)
		await _shot(3.0, "workshop_%s" % shot)


## Everybody at the hatch.
func _people() -> void:
	add_child(Workshop.new())
	_rig.cut_to("hatch")
	for id: String in Person.IDS:
		var person: Person = Person.new(id)
		add_child(person)
		person.stand_at_hatch()
		person.feel(Verdict.Mood.MOVED)
		await get_tree().create_timer(1.6).timeout
		await _shot(3.0, "person_%s" % id)
		person.feel(Verdict.Mood.PUZZLED)
		person.talk(true)
		await get_tree().create_timer(1.4).timeout
		await _shot(3.0, "person_%s_talks" % id)
		person.free()


## Shells as small as the first evening makes them, framed as in the game.
func _single() -> void:
	_rig.cut_to("crowd")
	var rows: Array[Array] = [
		[Catalogue.Tool.POUR, StarFamilies.Id.PEONY, StarColours.Id.WHITE, 1],
		[Catalogue.Tool.RING, StarFamilies.Id.PEONY, StarColours.Id.GREEN, 0],
		[Catalogue.Tool.HEART, StarFamilies.Id.PEONY, StarColours.Id.PINK, 0],
		[Catalogue.Tool.STAR, StarFamilies.Id.CHRYSANTHEMUM, StarColours.Id.ORANGE, 1],
	]
	for index: int in rows.size():
		var plan: SolverBot.Plan = SolverBot.Plan.new()
		var family: int = rows[index][1]
		var colour: int = rows[index][2]
		plan.tool = rows[index][0]
		plan.kind = StarKind.pack(family, colour)
		plan.casing = rows[index][3]
		plan.layer = BenchGeometry.layer_for(plan.tool, BenchGeometry.Layer.OUTER)
		if plan.tool == Catalogue.Tool.RING:
			plan.layer = BenchGeometry.Layer.PLATE
		plan.inner = -1
		plan.charge = 0.5
		var bloom: Bloom = BloomBuilder.build(SolverBot.pack(plan).design)
		_bay.sky.clear()
		_bay.sky.launch(bloom, Bay.mortar(1, 3), 0.0)
		_rig.frame(Bay.mortar(1, 3), bloom)
		await get_tree().create_timer(CameraRig.SECONDS + 0.1).timeout
		for later: float in [0.15, 0.7, 1.5]:
			await _shot(bloom.burst_at + later, "single_%d_%d" % [index, roundi(later * 10.0)])


## The bench on the first evening while the bowl fills, and on the last ones with full shelves.
func _bench() -> void:
	for evening: int in [0, Calendar.size() - 2]:
		var room: Game = await _game_at(evening, Campaign.Phase.BENCH)
		var stage: BenchStage = room.stage
		var state: BenchState = room.campaign.bench
		if evening > 0:
			for kind: int in Catalogue.kinds(evening):
				room.campaign.stock.add_stars(kind, 60 + kind % 90)
			for casing: int in Catalogue.casings(evening):
				room.campaign.stock.add_casings(casing, 1)
			stage.view.restock()
			await _screen("bench_%d_casings" % evening)
			state.choose_casing(Casings.Id.SIX)
		state.advance()
		await get_tree().create_timer(1.0).timeout
		await _screen("bench_%d_empty" % evening)
		var kinds: Array[int] = stage.view.kinds
		for slot: Vector3 in BenchGeometry.slots(
			Catalogue.Tool.POUR, state.design.casing, BenchGeometry.Layer.OUTER, 0.0
		):
			var kind: int = kinds[0]
			if evening > 0:
				kind = kinds[floori(absf(slot.y) * 6.0) * 3 % kinds.size()]
			state.lay(Catalogue.Tool.HAND, BenchGeometry.Layer.OUTER, Vector2(slot.x, slot.z), kind)
		stage.view.choose_kind(kinds[kinds.size() - 1])
		if evening > 0:
			stage.view.choose_tool(Catalogue.Tool.RING)
			stage.view.step_folds(4)
		await get_tree().create_timer(2.0).timeout
		await _screen("bench_%d_stars" % evening)
		for step: String in ["charge", "close", "wrap", "fuse"]:
			if state.step == BenchState.Step.CLOSE:
				state.close()
			else:
				state.advance()
			if state.step == BenchState.Step.CHARGE:
				state.pour_charge(0.5)
			await get_tree().create_timer(1.4).timeout
			await _screen("bench_%d_%s" % [evening, step])
		room.free()


## The rooms that grow: first and last evening of the workshop, the store, the programme.
func _rooms() -> void:
	for evening: int in [0, Calendar.size() - 2]:
		var hatch: Game = await _game_at(evening, Campaign.Phase.VISIT)
		if evening > 0:
			_make_comfortable(hatch)
		await _screen("rooms_hatch_%d" % evening)
		hatch.world.go("room", true)
		hatch.stage.visible = false
		await _screen("rooms_bare_%d" % evening)
		hatch.free()
	for evening: int in [0, Calendar.size() - 2]:
		for phase: Campaign.Phase in [Campaign.Phase.PAGE, Campaign.Phase.SHOP]:
			var room: Game = await _game_at(evening, phase)
			var label: String = "store" if phase == Campaign.Phase.SHOP else "workshop"
			await _screen("rooms_%s_%d" % [label, evening])
			room.free()


## Everything the store sells for the room.
func _make_comfortable(room: Game) -> void:
	for comfort: int in Comforts.TABLE.size():
		room.campaign.comforts.append(Comforts.name_of(comfort))
	room.world.workshop.furnishing.show_story(room.campaign)


## The programme board and the bay of every launch place, with a composed show.
func _boards() -> void:
	for evening: int in Calendar.size():
		if Calendar.show_of(evening) not in ["FIRST_LIGHT", "BOATS_COME_IN", "LONGEST_NIGHT"]:
			continue
		var room: Game = await _game_at(evening, Campaign.Phase.SHOW_PLAN)
		var label: String = Calendar.show_of(evening).to_lower()
		await _screen("board_%s_empty" % label)
		ShowComposer.compose(room.campaign.programme, room.campaign.show_recipes())
		var stage: PlanStage = room.stage
		stage.board.changed.emit()
		await _screen("board_%s" % label)
		stage.visible = false
		for shot: String in ["pier", "crowd"]:
			room.world.go(shot, true)
			await _screen("place_%s_%s" % [label, shot])
		room.free()


## The screens with the most text, at the normal and at the biggest size of the interface.
func _scales() -> void:
	var last: int = Calendar.size() - 1
	var others: Dictionary[String, Campaign.Phase] = {
		"page": Campaign.Phase.PAGE,
		"show_plan": Campaign.Phase.SHOW_PLAN,
		"shop": Campaign.Phase.SHOP,
	}
	for scale: float in [1.0, SettingsData.UI_SCALE_MAX]:
		get_tree().root.content_scale_factor = scale
		var label: String = "scale_%d_" % roundi(scale * 100.0)
		var room: Game = await _game_at(last, Campaign.Phase.WEEK_END)
		await _screen(label + "last_morning")
		room.open_notebook()
		await _screen(label + "notebook")
		room.free()
		get_tree().paused = false
		await _scaled_bench(label)
		for screen: String in others:
			room = await _game_at(last, others[screen])
			await _screen(label + screen)
			room.free()
	get_tree().root.content_scale_factor = 1.0


## The bench with the longest slip, one with a photo, while stars are laid and at the end.
func _scaled_bench(label: String) -> void:
	for easy: bool in [false, true]:
		Settings.set_easy_font(easy)
		var letters: String = "easy_" if easy else ""
		var room: Game = await _game_at(PHOTO_EVENING, Campaign.Phase.BENCH)
		var state: BenchState = room.campaign.bench
		for kind: int in Catalogue.kinds(PHOTO_EVENING):
			room.campaign.stock.add_stars(kind, 60)
		(room.stage as BenchStage).view.restock()
		while state.step < BenchState.Step.STARS:
			state.advance()
		for index: int in 24:
			var place: Vector2 = Vector2.from_angle(float(index) * 2.4) * 0.85
			state.lay(
				Catalogue.Tool.HAND,
				BenchGeometry.Layer.OUTER,
				place,
				StarKind.pack(StarFamilies.Id.PEONY, StarColours.Id.WHITE)
			)
		await get_tree().create_timer(1.2).timeout
		await _screen(label + letters + "bench")
		state.advance()
		state.advance()
		await get_tree().create_timer(1.2).timeout
		await _screen(label + letters + "close")
		state.close()
		state.advance()
		state.advance()
		await get_tree().create_timer(1.2).timeout
		await _screen(label + letters + "ready")
		room.free()
	Settings.set_easy_font(false)


## The running game on an evening, with everything bought and everybody answered until then.
func _game_at(evening: int, phase: Campaign.Phase) -> Game:
	if is_instance_valid(_bay):
		_bay.queue_free()
	var story: Campaign = Campaign.new()
	story.money = 240
	for before: int in evening:
		for id: String in Calendar.visits(before):
			var number: int = story.recipes.size()
			story.verdicts[id] = Verdict.new()
			story.recipes.append(Recipe.new(id, _any_shell(number, before), 1.0))
	for kind: int in Catalogue.kinds(evening - 1):
		story.stock.add_stars(kind, Catalogue.BAG * (1 + kind % 3))
	for casing: int in Catalogue.casings(evening - 1):
		story.stock.add_casings(casing, 1)
	story.evening = evening
	story.phase = phase
	if phase == Campaign.Phase.WEEK_END:
		story.shows[story.show_id()] = 87
	Save.use_path("user://look_lab_save.json")
	Settings.set_language(_language)
	Save.data["story"] = story.to_dict()
	var game: PackedScene = load("res://src/game/game.tscn")
	var room: Game = game.instantiate()
	add_child(room)
	await get_tree().create_timer(2.6).timeout
	return room


## Not what the commission asked for: one of every kind that is sold, for looking at.
func _any_shell(number: int, evening: int) -> ShellDesign:
	var kinds: Array[int] = Catalogue.kinds(evening)
	var tools: Array[int] = Catalogue.tools(evening)
	tools.erase(Catalogue.Tool.HAND)
	var plan: SolverBot.Plan = SolverBot.Plan.new()
	plan.kind = kinds[(number * 7) % kinds.size()]
	plan.tool = tools[number % tools.size()] as Catalogue.Tool
	return SolverBot.pack(plan).design


## The screen as it is, without turning the clock of the sky.
func _screen(label: String) -> void:
	await get_tree().create_timer(0.7).timeout
	await RenderingServer.frame_post_draw
	var image: Image = get_viewport().get_texture().get_image()
	image.save_png(ProjectSettings.globalize_path("%s/%s.png" % [OUT, label]))


## The end of a first week show as the crowd sees it: small casings, as many stars as fit.
func _show() -> void:
	_bay.queue_free()
	var world: World = World.new()
	add_child(world)
	world.set_process(false)
	world.gather_crowd(12)
	world.go("crowd", true)
	_bay = world.bay
	FirstShow.launch(_bay.sky)
	for frame: int in 12:
		await _shot(
			29.0 + 8.4 * float(frame) if frame < 2 else 49.0 + 1.1 * float(frame),
			"show_%02d" % frame
		)


## Sixty shells in the last twelve seconds.
func _finale(label: String) -> void:
	Finale.launch(_bay.sky, 60)
	for frame: int in 8:
		await _shot(4.0 + 1.7 * float(frame), "%s_%02d" % [label, frame])


func _shot(time: float, label: String) -> void:
	_bay.set_time(time)
	for frame: int in 3:
		await RenderingServer.frame_post_draw
	var image: Image = get_viewport().get_texture().get_image()
	image.save_png(ProjectSettings.globalize_path("%s/%s.png" % [OUT, label]))
