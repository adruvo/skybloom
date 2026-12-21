class_name FireworkSound
extends Node
## Lets the bangs arrive when they really would: sound needs a second for 343 metres, and
## far bangs are duller and softer than near ones.

const SPEED: float = 343.0
const VOICES: int = 20
## Distance at which a sound has its own loudness.
const NEAR: float = 200.0
const VARIATIONS: int = 3
const NAMES: Dictionary[int, String] = {
	ShellSound.Kind.LIFT: "lift",
	ShellSound.Kind.BREAK: "break",
	ShellSound.Kind.CRACKLE: "crackle",
	ShellSound.Kind.WHISTLE: "whistle",
	ShellSound.Kind.SPLIT: "split",
}


## A sound on its way to the listener.
class Waiting:
	extends RefCounted
	var name: String
	var in_seconds: float
	var gain: float
	var pitch: float


var _waiting: Array[Waiting] = []
var _voices: Array[AudioStreamPlayer] = []
var _next: int = 0
var _heard: int = 0


func _ready() -> void:
	for index: int in VOICES:
		var voice: AudioStreamPlayer = AudioStreamPlayer.new()
		voice.bus = &"SFX"
		add_child(voice)
		_voices.append(voice)


static func delay(distance: float) -> float:
	return distance / SPEED


## Linear gain after the way through the air.
static func gain_at(distance: float, gain: float) -> float:
	return clampf(gain * NEAR / maxf(distance, 40.0), 0.0, 1.0)


func hear(noise: ShellSound, distance: float) -> void:
	_heard += 1
	var coming: Waiting = Waiting.new()
	coming.name = "%s_%d" % [NAMES[noise.kind], _heard % VARIATIONS]
	coming.in_seconds = delay(distance)
	coming.gain = gain_at(distance, noise.gain)
	# Big slow bangs are deep, small ones crack.
	coming.pitch = lerpf(1.22, 0.82, noise.gain)
	_waiting.append(coming)


func waiting_count() -> int:
	return _waiting.size()


func silence() -> void:
	_waiting.clear()
	for voice: AudioStreamPlayer in _voices:
		voice.stop()


func _process(delta: float) -> void:
	for index: int in range(_waiting.size() - 1, -1, -1):
		var coming: Waiting = _waiting[index]
		coming.in_seconds -= delta
		if coming.in_seconds <= 0.0:
			_play(coming)
			_waiting.remove_at(index)


func _play(coming: Waiting) -> void:
	var voice: AudioStreamPlayer = _voices[_next]
	_next = (_next + 1) % VOICES
	voice.stream = Audio.stream(StringName(coming.name))
	voice.volume_db = linear_to_db(maxf(coming.gain, 0.001))
	voice.pitch_scale = coming.pitch
	voice.play()
