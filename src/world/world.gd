class_name World
extends Node3D
## Lantern Bay as one place: the bay with its sky, the workshop behind the pier, whoever is
## visiting, the crowd, and the camera. Knows how things look, nothing about the rules.

## Places in the workshop from which the water can be seen through the hatch.
const SEES_WATER: PackedStringArray = [
	"hatch", "hatch_left", "hatch_right", "hatch_near", "room", "ball"
]
## Where a customer stands to watch their shell: at the rail, in front of the camera.
const AT_RAIL: Vector3 = Vector3(0.95, 1.55, -11.6)
const CRATE_AT_RAIL: float = 0.35
## The views of the counter that take turns from visit to visit.
const VISITS: PackedStringArray = ["hatch", "hatch_left", "hatch_right"]
## Where the light of the sky comes from on a face that looks up, and how fast it dies away.
const SKY_LIGHT: Vector3 = Vector3(-1.1, 3.4, -3.6)
const SKY_LIGHT_ENERGY: float = 5.0
const SKY_LIGHT_SECONDS: float = 2.6
## Where people stand when they turn round: the open bay, the town or the lighthouse behind
## them. [camera, turn in degrees]
const FACES: Array[Array] = [["face", 0.0], ["face_town", 55.0], ["face_light", -50.0]]
const FACE_LIGHT: Vector3 = Vector3(-0.75, 1.75, 1.35)
## Half the distance between two people who came together.
const PAIR_GAP: float = 0.24
## A partner's shell opens close enough to touch.
const BESIDE: Vector3 = Vector3(-24.0, 0.0, 0.0)
## Distance between a shell and the try before it, in halves of both.
const SIDE_BY_SIDE: float = 0.95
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
var store: Store
var rig: CameraRig
var customer: Person
## The second one when two people share a wish.
var guest: Person
var sound: FireworkSound

## How fast the world goes by. Below 1 through the slow glass.
var pace: float = 1.0

var _time: float = 0.0
var _crowd: Array[Person] = []
var _rail_light: OmniLight3D


func _init() -> void:
	bay = Bay.new()
	workshop = Workshop.new()
	store = Store.new(workshop)
	rig = CameraRig.new()
	sound = FireworkSound.new()


func _ready() -> void:
	add_child(bay)
	add_child(workshop)
	store.process_mode = Node.PROCESS_MODE_DISABLED
	store.visible = false
	add_child(store)
	add_child(rig)
	add_child(sound)
	bay.sky.heard.connect(_on_heard)
	rig.camera.make_current()
	_add_rail_light()
	set_quality(Settings.data.quality)
	bay.sky.calm = Settings.data.photosensitive
	Events.setting_changed.connect(_on_setting_changed)


func _process(delta: float) -> void:
	_time += delta * pace
	bay.set_time(_time)
	for person: Person in _visitors():
		person.notice(rig.camera.global_position)
	if store.visible:
		store.boy.notice(rig.camera.global_position)


## The hour before sunrise, or night again.
func set_morning(on: bool) -> void:
	bay.dawn = 1.0 if on else 0.0
	workshop.set_dawn(on)


## Somebody else turns the time now, also while the game stands still. Off: the sky is empty and
## time goes by itself again.
func hold_sky(on: bool) -> void:
	bay.sky.clear()
	sound.silence()
	bay.sky.keep_flights = on
	pace = 0.0 if on else 1.0
	process_mode = Node.PROCESS_MODE_ALWAYS if on else Node.PROCESS_MODE_INHERIT


func turn_time(to: float) -> void:
	_time = to
	bay.set_time(_time)


func now() -> float:
	return _time


func set_quality(level: int) -> void:
	bay.set_quality(level)
	workshop.set_shadows(level > 0)


## Moves the camera to a named place, see CameraRig.
func go(wanted: String, cut: bool = false) -> void:
	var shot: String = rig.at_site(wanted)
	bay.set_mirror(not CameraRig.is_inside(shot) or shot in SEES_WATER)
	if cut or CameraRig.is_inside(shot) != CameraRig.is_inside(rig.shot):
		rig.cut_to(shot)
	else:
		rig.glide_to(shot)


## Which place the show is fired from tonight.
func travel(place: Shows.Place) -> void:
	bay.set_place(place)
	rig.site = place


## The store is open while somebody looks around in it, also while the bench waits.
func enter_store() -> void:
	store.visible = true
	store.process_mode = Node.PROCESS_MODE_ALWAYS
	rig.process_mode = Node.PROCESS_MODE_ALWAYS
	bay.set_mirror(false)


func look_along_shelf(along: float, cut: bool) -> void:
	store.follow(along)
	rig.go_along("store", along, cut)


func leave_store() -> void:
	store.visible = false
	store.process_mode = Node.PROCESS_MODE_DISABLED
	rig.process_mode = Node.PROCESS_MODE_INHERIT


## Sends a shell up from a mortar, now or a little later. Returns when it bursts.
func launch(bloom: Bloom, mortar: Vector3, later: float = 0.0) -> float:
	bay.sky.launch(bloom, mortar, _time + later)
	return later + bloom.burst_at


## The same shell several times, side by side.
func launch_volley(bloom: Bloom, mortar: int, mortars: int, count: int) -> void:
	for index: int in count:
		var from: Vector3 = Bay.volley_place(mortar, mortars, index, bay.place)
		launch(bloom, from, Bay.volley_delay(index))


## One shell over tonight's launch place, in the part of the picture that is free.
## covered: as in CameraRig.frame().
func launch_beside(bloom: Bloom, covered: float) -> void:
	var from: Vector3 = Bay.mortar(0, 1, bay.place)
	rig.frame([CameraRig.Target.new(from, bloom)], false, covered)
	launch(bloom, from)


func welcome(id: String, other: String = "") -> void:
	var is_here: bool = customer != null and customer.id == id
	if not is_here:
		send_home()
		customer = Person.new(id)
		add_child(customer)
		if not other.is_empty():
			guest = Person.new(other)
			add_child(guest)
	customer.stand_at_hatch()
	customer.relax()
	if guest != null:
		guest.stand_at_hatch()
		guest.relax()
		customer.position.x -= PAIR_GAP
		guest.position.x += PAIR_GAP


## The customers walk out to the rail and look at the sky.
func take_to_rail() -> void:
	for person: Person in _visitors():
		var side: float = 0.0
		if guest != null:
			side = PAIR_GAP * (1.4 if person == guest else -1.0)
		person.position = AT_RAIL + Vector3(side, 0.0, 0.0)
		if person.id == "twins":
			person.position.y += CRATE_AT_RAIL
		person.rotation.y = PI
		person.look_up(true)


func customers_feel(mood: Verdict.Mood) -> void:
	for person: Person in _visitors():
		person.feel(mood)


## Whose name a line begins with is the one who says it; without a name it is the first.
func let_talk(line: String) -> void:
	var by_guest: bool = guest != null and guest.says(line)
	for person: Person in _visitors():
		person.talk((person == guest) == by_guest)


func hush() -> void:
	for person: Person in _visitors():
		person.talk(false)


func _visitors() -> Array[Person]:
	var result: Array[Person] = []
	if customer != null:
		result.append(customer)
	if guest != null:
		result.append(guest)
	return result


## Flies a commission the way the customer sees it, with the other shell when there is one.
## before: the last try, for those who can load two. Returns when it bursts.
func launch_wish(wish: Wish, bloom: Bloom, later: float, before: Bloom = null) -> float:
	var middle: Vector3 = Bay.mortar(1, 3)
	var seen: Array[CameraRig.Target] = [CameraRig.Target.new(middle, bloom)]
	if wish.partner != null:
		var other: Bloom = BloomBuilder.build(wish.partner)
		var from: Vector3 = Bay.mortar(0, 3) + BESIDE
		seen.append(CameraRig.Target.new(from, other))
		launch(other, from, later)
	if before != null:
		# Far enough to the side that the two never touch.
		var gap: float = (before.radius + bloom.radius) * SIDE_BY_SIDE
		var place: Vector3 = middle + Vector3(gap, 0.0, 0.0)
		seen.append(CameraRig.Target.new(place, before))
		launch(before, place, later)
	rig.frame(seen)
	return launch(bloom, middle, later)


## Holds the picture of a whole show: high enough for its largest shell, and it stays there.
func frame_show(programme: ShowProgramme, recipes: Array[Recipe]) -> void:
	var seen: Array[CameraRig.Target] = []
	for cue: ShowProgramme.Cue in programme.cues:
		var place: Vector3 = Bay.mortar(cue.mortar, programme.mortars, bay.place)
		seen.append(CameraRig.Target.new(place, recipes[cue.recipe].bloom()))
	if not seen.is_empty():
		rig.frame(seen)


## The counter for the nth visit of the story.
func receive(number: int) -> void:
	go(VISITS[posmod(number, VISITS.size())])


## Turns from the sky to the face that looks at it. The last of the bloom shines on it.
func show_awe(bloom: Bloom) -> void:
	go("awe", true)
	_rail_light.position = AT_RAIL + SKY_LIGHT
	_rail_light.light_color = _colour_of(bloom).lerp(Color.WHITE, 0.25)
	_rail_light.omni_range = 7.0
	_rail_light.light_energy = SKY_LIGHT_ENERGY
	_rail_light.visible = true
	var fade: Tween = create_tween().set_trans(Tween.TRANS_SINE)
	fade.tween_property(_rail_light, "light_energy", 0.35, SKY_LIGHT_SECONDS)


## The colour most of the stars burn in.
static func _colour_of(bloom: Bloom) -> Color:
	var counts: Dictionary[int, int] = {}
	for kind: int in bloom.kinds:
		var colour: int = StarKind.colour(kind)
		counts[colour] = counts.get(colour, 0) + 1
	var most: int = 0
	for colour: int in counts:
		if counts[colour] > counts.get(most, 0):
			most = colour
	return StarColours.LIGHT[most]


## The lantern the customer holds up so you can see each other.
func _add_rail_light() -> void:
	_rail_light = OmniLight3D.new()
	_rail_light.visible = false
	add_child(_rail_light)


## The customer turns round to the one who made it. number counts the shells of the story, so
## two people after each other do not stand before the same view.
func turn_customer(number: int) -> void:
	if customer == null:
		return
	var face: Array = FACES[posmod(number, FACES.size())]
	var is_alone: bool = guest == null and customer.id != "twins"
	var shot: String = str(face[0]) + ("_near" if is_alone else "")
	var degrees: float = face[1]
	var turn: float = deg_to_rad(degrees)
	rig.raised = 0.0
	for person: Person in _visitors():
		var top: Vector3 = Vector3(AT_RAIL.x, person.crown(), AT_RAIL.z)
		rig.raised = maxf(rig.raised, CameraRig.lift_for(shot, top))
	go(shot, rig.shot == "awe")
	_rail_light.omni_range = 4.0
	_rail_light.light_energy = 1.7
	_rail_light.light_color = Bay.LAMP_COLOUR.lightened(0.62)
	_rail_light.position = AT_RAIL + FACE_LIGHT.rotated(Vector3.UP, turn)
	_rail_light.visible = true
	var seconds: float = 0.01 if Juice.reduced_motion else 0.9
	var tween: Tween = create_tween().set_trans(Tween.TRANS_SINE)
	tween.set_parallel(true)
	for person: Person in _visitors():
		person.look_up(false)
		tween.tween_property(person, "rotation:y", turn - 0.12, seconds)
		# Two who came together stay side by side for whoever looks at them.
		var beside: Vector3 = (person.position - AT_RAIL).rotated(Vector3.UP, turn)
		tween.tween_property(person, "position", AT_RAIL + beside, seconds)


func send_home() -> void:
	_rail_light.visible = false
	if customer != null:
		customer.queue_free()
		customer = null
	if guest != null:
		guest.queue_free()
		guest = null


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
