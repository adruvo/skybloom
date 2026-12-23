class_name Audience
extends Node3D
## The people on the pier during a show: who stands where, and what all of them feel. Only while a
## feeling changes is there anything to do for the processor.

## [x, z, person, turn in degrees, other clothes or 0]. They stand in small groups along the rail
## that the show camera looks past.
const PLACES: Array[Array] = [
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
const DECK: float = 1.55
## Children stand on a crate.
const CRATE: float = 0.35
## Joy and gesture of a mood.
const FEELINGS: Dictionary[Verdict.Mood, Vector2] = {
	Verdict.Mood.MOVED: Vector2(1.0, 1.0),
	Verdict.Mood.HAPPY: Vector2(0.9, 0.0),
	Verdict.Mood.KIND: Vector2(0.0, 0.0),
	Verdict.Mood.PUZZLED: Vector2(0.0, 0.0),
}
const PACE: float = 5.0
const CLOSE_ENOUGH: float = 0.002
## Seconds between the clocks of two neighbours.
const OUT_OF_STEP: float = 3.7

var _people: Array[Spectator] = []
var _wanted: Vector2 = Vector2.ZERO
var _felt: Vector2 = Vector2.ZERO


func _ready() -> void:
	Events.setting_changed.connect(_on_setting_changed)
	set_process(false)


func gather(count: int) -> void:
	disperse()
	for index: int in mini(count, PLACES.size()):
		var row: Array = PLACES[index]
		var who: String = row[2]
		var turn: float = row[3]
		var clothes: int = row[4]
		var x: float = row[0]
		var z: float = row[1]
		var person: Spectator = Spectator.new(who, clothes)
		person.position = Vector3(x, DECK + (CRATE if who == "twins" else 0.0), z)
		person.rotation.y = PI + deg_to_rad(turn)
		person.be_out_of_step(float(index) * OUT_OF_STEP)
		person.show_feeling(_felt.x, _felt.y)
		add_child(person)
		_people.append(person)


func disperse() -> void:
	for person: Spectator in _people:
		person.queue_free()
	_people.clear()


func size() -> int:
	return _people.size()


func feel(mood: Verdict.Mood) -> void:
	_wanted = FEELINGS[mood]
	set_process(true)


func _process(delta: float) -> void:
	_felt = _felt.lerp(_wanted, 1.0 - exp(-delta * PACE))
	if _felt.distance_to(_wanted) < CLOSE_ENOUGH:
		_felt = _wanted
		set_process(false)
	for person: Spectator in _people:
		person.show_feeling(_felt.x, _felt.y)


func _on_setting_changed(_key: StringName) -> void:
	for person: Spectator in _people:
		person.calm_down(Juice.reduced_motion)
