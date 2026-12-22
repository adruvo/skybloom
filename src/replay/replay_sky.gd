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
	var flight: Flight

	func _init(shell: Bloom, mortar: Vector3, time: float) -> void:
		bloom = shell
		from = mortar
		at = time


var _world: World
var _parts: Array[Part] = []
## Time of the world at which the tape begins.
var _zero: float


func _init(world: World, tape: ShowTape) -> void:
	_world = world
	for shot: ShowTape.Shot in tape.shots:
		for index: int in shot.volley:
			var from: Vector3 = Bay.volley_place(shot.mortar, tape.mortars, index, tape.place)
			_parts.append(Part.new(shot.bloom, from, shot.at + Bay.volley_delay(index)))
	_zero = world.now() - tape.starts_at()
	world.hold_sky(true)


## Everything of the tape that has to be in the picture.
func targets() -> Array[CameraRig.Target]:
	var result: Array[CameraRig.Target] = []
	for part: Part in _parts:
		result.append(CameraRig.Target.new(part.from, part.bloom))
	return result


func show_at(time: float) -> void:
	for part: Part in _parts:
		var ends: float = part.at + maxf(part.bloom.duration, part.bloom.burst_at) + BEHIND
		var is_near: bool = time >= part.at - AHEAD and time <= ends + Flight.SMOKE_SECONDS
		if is_near and part.flight == null:
			part.flight = _world.bay.sky.launch(part.bloom, part.from, _zero + part.at)
		elif not is_near and part.flight != null:
			_world.bay.sky.take_out(part.flight)
			part.flight = null
	_world.turn_time(_zero + time)


## Gives the sky back.
func close() -> void:
	_world.hold_sky(false)
