extends Node
## Renders fireworks at chosen moments for looking at: one sheet per star family, frame
## sequences, any colour. Run: godot --path . --resolution 1280x720 -- --lab=families
##   finale     sixty shells                          show    the first show, most of all its end
##   calm       the finale in photosensitivity mode
##   midsummer  the end of the last show, then the same in photosensitivity mode
##   single     small shells as the game frames them
##   bay        the bay from every place outside     and those of the stage lab
##   seasons    the bay in autumn, snow and ice, and the three views of a reaction
##   nights     the kept shows in the bay and in the notebook (tools/show_lab.gd)
##   gifts      the bay with every gift of the workshop, and with all of them
##   families   every star family at its best moment      sequence:FAMILY  12 frames of one

## Behind the name of a room: the same pictures with Slovak words.
const SLOVAK: String = ":sk"
## Share of the burn at which each family looks most like itself.
const BEST_MOMENT: PackedFloat32Array = [
	0.42, 0.5, 0.6, 0.6, 1.12, 0.4, 0.5, 0.6, 0.55, 0.5, 1.6, 0.5, 0.6, 0.4
]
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
	var stages: StageLab = StageLab.new()
	if BayLab.LABS.has(argument):
		stages.free()
		stages = BayLab.new()
	elif ShowLab.ROOMS.has(argument):
		stages.free()
		stages = ShowLab.new()
	add_child(stages)
	stages.language = _language
	if stages.has(argument):
		_bay.free()
		_rig.free()
		await stages.run(argument)
	elif argument.begins_with("sequence:"):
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
	elif argument == "seasons":
		await _seasons()
	elif argument == "gifts":
		await _gifts()
	elif argument == "finale":
		await _finale("finale")
	elif argument == "midsummer":
		await _midsummer()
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


## What the workshop gives the town, one after the other, and all of it.
func _gifts() -> void:
	var all: PackedStringArray = PackedStringArray()
	for id: int in Goods.TABLE.size():
		if Goods.group(id) == Goods.Group.GIFT:
			all.append(Goods.name_of(id))
			await _gift([Goods.name_of(id)], Goods.name_of(id).to_lower())
	await _gift(all, "all")


func _gift(owned: PackedStringArray, label: String) -> void:
	_bay.set_gifts(owned)
	for shot: String in ["pier", "crowd", "menu", "hatch"]:
		_rig.cut_to(shot)
		await _shot(3.0, "gift_%s_%s" % [label, shot])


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
			await _keep("season_%s_%s" % [label, shot])
		for number: int in World.FACES.size():
			world.welcome("edvin" if number == 1 else "marta", "ines" if number == 1 else "")
			world.take_to_rail()
			world.turn_customer(number)
			await get_tree().create_timer(1.2).timeout
			await _keep("season_%s_face_%d" % [label, number])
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
		var plan: ShellPlan = ShellPlan.new()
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
		var bloom: Bloom = BloomBuilder.build(PlanPacker.pack(plan).design)
		_bay.sky.clear()
		_bay.sky.launch(bloom, Bay.mortar(1, 3), 0.0)
		_rig.frame([CameraRig.Target.new(Bay.mortar(1, 3), bloom)])
		await get_tree().create_timer(CameraRig.SECONDS + 0.1).timeout
		for later: float in [0.15, 0.7, 1.5]:
			await _shot(bloom.burst_at + later, "single_%d_%d" % [index, roundi(later * 10.0)])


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


## Two hundred shells in ten seconds: what the player is saving for.
func _midsummer() -> void:
	Settings.use_path("user://look_lab.cfg")
	_rig.cut_to("crowd")
	LastShow.launch(_bay.sky)
	for calm: bool in [false, true]:
		Settings.set_photosensitive(calm)
		_bay.sky.calm = calm
		for frame: int in 6:
			var label: String = "midsummer_calm" if calm else "midsummer"
			await _shot(LastShow.FINALE.x + 2.2 * float(frame + 1), "%s_%d" % [label, frame])


func _shot(time: float, label: String) -> void:
	_bay.set_time(time)
	for frame: int in 3:
		await RenderingServer.frame_post_draw
	StageLab.keep(get_viewport(), label)


## The screen as it is, without turning the clock of the sky.
func _keep(label: String) -> void:
	await get_tree().create_timer(0.7).timeout
	await RenderingServer.frame_post_draw
	StageLab.keep(get_viewport(), label)
