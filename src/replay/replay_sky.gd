class_name ReplaySky
extends RefCounted
## Plays a tape in the sky over the bay at any moment, forwards, backwards or standing still.
## Only what is near the moment lies on the graphics card.

## Seconds before the start and after the end of a shell in which it is kept ready.
const AHEAD: float = 1.5
const BEHIND: float = 3.0


## One shell of a tape, its volley taken apart.
class Part:
	extends RefCounted
	var bloom: Bloom
	var from: Vector3
	var at: float
	## From when until when it is kept ready.
	var from_moment: float
	var until: float
	var flight: Flight

	func _init(shell: Bloom, mortar: Vector3, time: float) -> void:
		bloom = shell
		from = mortar
		at = time
		from_moment = at - AHEAD
		until = at + maxf(bloom.duration, bloom.burst_at) + BEHIND + Flight.SMOKE_SECONDS


var _world: World
var _beacon: Beacon
var _beacon_before: float
## By the order in which they are launched.
var _parts: Array[Part] = []
var _ready: Array[Part] = []
var _next: int = 0
var _shown_at: float = -INF
## Time of the world at which the tape begins.
var _zero: float


func _init(world: World, tape: ShowTape) -> void:
	_world = world
	_beacon = tape.beacon
	_beacon_before = world.bay.beacon
	for shot: ShowTape.Shot in tape.shots:
		for index: int in shot.volley:
			var from: Vector3 = Bay.volley_place(shot.mortar, tape.mortars, index, tape.place)
			_parts.append(Part.new(shot.bloom, from, shot.at + Bay.volley_delay(index)))
	_parts.sort_custom(_sooner)
	_zero = world.now() - tape.starts_at()
	world.hold_sky(true)


## Everything of the tape that has to be in the picture.
func targets() -> Array[CameraRig.Target]:
	var result: Array[CameraRig.Target] = []
	for part: Part in _parts:
		result.append(CameraRig.Target.new(part.from, part.bloom))
	return result


func show_at(time: float) -> void:
	for index: int in range(_ready.size() - 1, -1, -1):
		var part: Part = _ready[index]
		if time < part.from_moment or time > part.until:
			_world.bay.sky.take_out(part.flight)
			part.flight = null
			_ready.remove_at(index)
	if time < _shown_at:
		_next = 0
	_shown_at = time
	while _next < _parts.size() and _parts[_next].from_moment <= time:
		var part: Part = _parts[_next]
		if part.flight == null and time <= part.until:
			part.flight = _world.bay.sky.launch(part.bloom, part.from, _zero + part.at)
			_ready.append(part)
		_next += 1
	_world.bay.set_beacon(_beacon.light_at(time))
	_world.turn_time(_zero + time)


static func _sooner(a: Part, b: Part) -> bool:
	return a.at < b.at


## Gives the sky back.
func close() -> void:
	_world.hold_sky(false)
	_world.bay.set_beacon(_beacon_before)
