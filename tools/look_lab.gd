extends Node
## Renders fireworks at chosen moments for looking at: one sheet per star family, frame
## sequences, any colour. Run: godot --path . --resolution 1280x720 -- --lab=families
##   finale     sixty shells                          show    the end of a small show
##   calm       the finale in photosensitivity mode
##   single     small shells as the game frames them
##   families   every star family at its best moment      sequence:FAMILY  12 frames of one

## Share of the burn at which each family looks most like itself.
const BEST_MOMENT: PackedFloat32Array = [
	0.42, 0.5, 0.6, 0.6, 1.12, 0.4, 0.5, 0.6, 0.55, 0.5, 1.6, 0.5, 0.6, 0.4
]
const OUT: String = "res://out/lab"

var argument: String = "families"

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
	if argument.begins_with("sequence:"):
		await _sequence(argument.get_slice(":", 1))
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
		person.feel(Verdict.Mood.HAPPY)
		await get_tree().create_timer(0.9).timeout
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
		plan.layer = BenchState.tool_layer(plan.tool, BenchGeometry.Layer.OUTER)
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


## The bench with everything the last evening before the show brings.
func _bench() -> void:
	var story: Campaign = Campaign.new()
	story.evening = 2
	story.phase = Campaign.Phase.BENCH
	Save.use_path("user://look_lab_save.json")
	Settings.set_language("en")
	Save.data["story"] = story.to_dict()
	var game: PackedScene = load("res://src/game/game.tscn")
	var room: Game = game.instantiate()
	add_child(room)
	await get_tree().create_timer(1.0).timeout
	room.campaign.bench.advance()
	await get_tree().create_timer(1.6).timeout
	await _shot(1.0, "bench_stars")


## The end of a first week show as the crowd sees it: small casings, as many stars as fit.
func _show() -> void:
	_bay.queue_free()
	var world: World = World.new()
	add_child(world)
	world.set_process(false)
	world.gather_crowd(12)
	world.go("crowd", true)
	_bay = world.bay
	var cues: Array[Array] = [
		[4.0, StarFamilies.Id.WILLOW, 3, 1, 1],
		[6.4, StarFamilies.Id.PEONY, 0, 0, 1],
		[7.0, StarFamilies.Id.CHRYSANTHEMUM, 6, 2, 1],
		[7.6, StarFamilies.Id.CRACKLE, 4, 1, 1],
		[8.2, StarFamilies.Id.PEONY, 9, 0, 0],
		[8.6, StarFamilies.Id.GLITTER, 3, 2, 1],
		[9.0, StarFamilies.Id.PEONY, 7, 1, 2]
	]
	for cue: Array in cues:
		var burst: float = cue[0]
		var family: int = cue[1]
		var colour: int = cue[2]
		var mortar: int = cue[3]
		var casing: int = cue[4]
		var bloom: Bloom = BloomBuilder.build(Finale.sample(family, casing, colour))
		_bay.sky.launch(bloom, Bay.mortar(mortar, 3), burst - bloom.burst_at)
	for frame: int in 8:
		await _shot(4.8 + 0.8 * float(frame), "show_%02d" % frame)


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
