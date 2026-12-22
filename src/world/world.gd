class_name World
extends Node3D
## Lantern Bay as one place: the bay with its sky, the workshop behind the pier, whoever is
## visiting, the crowd, and the camera. Knows how things look, nothing about the rules.

## Where a customer stands to watch their shell: at the rail, in front of the camera.
const AT_RAIL: Vector3 = Vector3(0.95, 1.55, -11.6)
const CRATE_AT_RAIL: float = 0.35
## Crowd places on the pier: [x, z, person, turn in degrees, other clothes or 0]. They stand
## in small groups along the rail that the show camera looks past.
const CROWD: Array[Array] = [
	[4.55, -5.4, "edvin", 10.0, 0],
	[3.75, -6.1, "marta", -14.0, 0],
	[4.6, -8.7, "twins", 4.0, 0],
	[3.6, -9.3, "ada", -6.0, 0],
	[4.55, -11.6, "anselm", 12.0, 0],
	[3.8, -12.2, "ines", -10.0, 0],
	[4.6, -14.4, "marta", 6.0, 3],
	[3.7, -15.0, "edvin", -8.0, 2],
	[2.3, -7.5, "ines", 8.0, 4],
	[1.9, -11.0, "anselm", -4.0, 5],
	[4.5, -17.2, "ada", 9.0, 1],
	[3.2, -18.0, "twins", 0.0, 2],
]

var bay: Bay
var workshop: Workshop
var rig: CameraRig
var customer: Person
var sound: FireworkSound

var _time: float = 0.0
var _crowd: Array[Person] = []
var _rail_light: OmniLight3D


func _init() -> void:
	bay = Bay.new()
	workshop = Workshop.new()
	rig = CameraRig.new()
	sound = FireworkSound.new()


func _ready() -> void:
	add_child(bay)
	add_child(workshop)
	add_child(rig)
	add_child(sound)
	bay.sky.heard.connect(_on_heard)
	rig.camera.make_current()
	_add_rail_light()
	set_quality(Settings.data.quality)
	bay.sky.calm = Settings.data.photosensitive
	Events.setting_changed.connect(_on_setting_changed)


func _process(delta: float) -> void:
	_time += delta
	bay.set_time(_time)


func now() -> float:
	return _time


func set_quality(level: int) -> void:
	bay.set_quality(level)
	workshop.set_shadows(level > 0)


## Moves the camera to a named place, see CameraRig.
func go(shot: String, cut: bool = false) -> void:
	bay.set_mirror(not CameraRig.is_inside(shot) or shot == "hatch")
	if cut or CameraRig.is_inside(shot) != CameraRig.is_inside(rig.shot):
		rig.cut_to(shot)
	else:
		rig.glide_to(shot)


## Sends a shell up from a mortar, now or a little later. Returns when it bursts.
func launch(bloom: Bloom, mortar: Vector3, later: float = 0.0) -> float:
	bay.sky.launch(bloom, mortar, _time + later)
	return later + bloom.burst_at


## The same shell several times, side by side.
func launch_volley(bloom: Bloom, mortar: int, mortars: int, count: int) -> void:
	for index: int in count:
		launch(bloom, Bay.volley_place(mortar, mortars, index), Bay.volley_delay(index))


func welcome(id: String) -> void:
	if customer != null and customer.id == id:
		customer.stand_at_hatch()
		return
	send_home()
	customer = Person.new(id)
	add_child(customer)
	customer.stand_at_hatch()


## The customer walks out to the rail and looks at the sky.
func take_to_rail() -> void:
	if customer == null:
		return
	customer.position = AT_RAIL
	if customer.id == "twins":
		customer.position.y += CRATE_AT_RAIL
	customer.rotation.y = PI
	customer.look_up(true)


## The lantern the customer holds up so you can see each other.
func _add_rail_light() -> void:
	_rail_light = OmniLight3D.new()
	_rail_light.position = AT_RAIL + Vector3(-0.75, 1.75, 1.35)
	_rail_light.omni_range = 4.0
	_rail_light.light_energy = 1.7
	_rail_light.light_color = Bay.LAMP_COLOUR.lightened(0.35)
	_rail_light.visible = false
	add_child(_rail_light)


## Turns round to the one who made it.
func turn_customer() -> void:
	if customer == null:
		return
	customer.look_up(false)
	_rail_light.visible = true
	var seconds: float = 0.01 if Juice.reduced_motion else 0.9
	var tween: Tween = create_tween().set_trans(Tween.TRANS_SINE)
	tween.tween_property(customer, "rotation:y", -0.12, seconds)


func send_home() -> void:
	_rail_light.visible = false
	if customer != null:
		customer.queue_free()
		customer = null


func gather_crowd(count: int) -> void:
	disperse_crowd()
	for index: int in mini(count, CROWD.size()):
		var row: Array = CROWD[index]
		var who: String = row[2]
		var turn: float = row[3]
		var x: float = row[0]
		var z: float = row[1]
		var person: Person = Person.new(who)
		var clothes: int = row[4]
		if clothes > 0:
			person.disguise(clothes)
		add_child(person)
		person.position = Vector3(x, 1.55 + (CRATE_AT_RAIL if who == "twins" else 0.0), z)
		person.rotation.y = PI + deg_to_rad(turn)
		person.look_up(true)
		_crowd.append(person)


func disperse_crowd() -> void:
	for person: Person in _crowd:
		person.queue_free()
	_crowd.clear()


## The whole crowd shows what it feels.
func crowd_feels(mood: Verdict.Mood) -> void:
	for person: Person in _crowd:
		person.feel(mood)


func _on_heard(noise: ShellSound, place: Vector3) -> void:
	sound.hear(noise, place.distance_to(rig.camera.global_position))


func _on_setting_changed(key: StringName) -> void:
	if key == &"quality" or key == &"":
		set_quality(Settings.data.quality)
	bay.sky.calm = Settings.data.photosensitive
