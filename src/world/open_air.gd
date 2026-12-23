class_name OpenAir
extends Node3D
## The bay with its sky, what is heard of it, and the camera. All the menu needs; World adds the
## rooms and the people.

var bay: Bay
var rig: CameraRig
var sound: FireworkSound
## How fast the world goes by. Below 1 through the slow glass.
var pace: float = 1.0

var _time: float = 0.0


func _init() -> void:
	bay = Bay.new()
	rig = CameraRig.new()
	sound = FireworkSound.new()


func _ready() -> void:
	add_child(bay)
	add_child(rig)
	add_child(sound)
	bay.sky.heard.connect(_on_heard)
	rig.camera.make_current()
	bay.sky.calm = Settings.data.photosensitive
	Events.setting_changed.connect(_on_setting_changed)


func _process(delta: float) -> void:
	_time += delta * pace
	bay.set_time(_time)


func now() -> float:
	return _time


func set_quality(level: int) -> void:
	bay.set_quality(level)


## Sends a shell up from a mortar, now or a little later. Returns when it bursts.
func launch(bloom: Bloom, mortar: Vector3, later: float = 0.0) -> float:
	bay.sky.launch(bloom, mortar, _time + later)
	return later + bloom.burst_at


func _on_heard(noise: ShellSound, place: Vector3) -> void:
	sound.hear(noise, place.distance_to(rig.camera.global_position))


func _on_setting_changed(key: StringName) -> void:
	if key == &"quality" or key == &"":
		set_quality(Settings.data.quality)
	bay.sky.calm = Settings.data.photosensitive
