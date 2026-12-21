extends Node
## Renders fireworks at chosen moments for looking at: one sheet per star family, frame
## sequences, any colour. Run: godot --path . --resolution 1280x720 -- --lab=families
##   finale     sixty shells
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
	elif argument == "finale":
		await _finale()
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
		await _shot(3.0, "person_%s" % id)
		person.free()


## Sixty shells in the last twelve seconds.
func _finale() -> void:
	Finale.launch(_bay.sky, 60)
	for frame: int in 8:
		await _shot(4.0 + 1.7 * float(frame), "finale_%02d" % frame)


func _shot(time: float, label: String) -> void:
	_bay.set_time(time)
	for frame: int in 3:
		await RenderingServer.frame_post_draw
	var image: Image = get_viewport().get_texture().get_image()
	image.save_png(ProjectSettings.globalize_path("%s/%s.png" % [OUT, label]))
