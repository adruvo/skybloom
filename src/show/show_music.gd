class_name ShowMusic
extends RefCounted
## The music of a show. Four layers of one piece run side by side, and the sky opens and closes
## them: strings alone in a pause, everything in the finale. The close is a piece of its own,
## timed so that its great chord falls on the last break.

const LAYERS: Array[StringName] = [&"show_air", &"show_steps", &"show_drums", &"show_full"]
const CLOSE: StringName = &"show_end"
## For each layer: how much the crowd has to feel before it begins, and when it is all there.
const OPENS: Array[Vector2] = [
	Vector2(-1.0, 0.0), Vector2(0.12, 0.34), Vector2(0.4, 0.62), Vector2(0.66, 0.86)
]
const BAR_SECONDS: float = 4.0 * 60.0 / 72.0
## The great chord of the close comes after two bars.
const CHORD_AT: float = BAR_SECONDS * 2.0
## A layer comes in with the burst that asks for it and leaves slowly.
const RISE: float = 3.4
const FALL: float = 0.75

var _levels: PackedFloat32Array = PackedFloat32Array([1.0, 0.0, 0.0, 0.0])
var _closes_at: float = INF
var _is_closing: bool = false


## last_burst: show time of the last break. now: show time at which the music starts.
func _init(last_burst: float, now: float) -> void:
	_closes_at = last_burst - CHORD_AT
	Audio.play_layers(LAYERS, start_in_piece(_closes_at, now))
	_apply()


## Where in the piece to begin, so that a bar is over when the close comes.
static func start_in_piece(closes_at: float, now: float) -> float:
	return fposmod(now - closes_at, BAR_SECONDS)


## 0 to 1 for a layer when the crowd feels so much.
static func openness(layer: int, feeling: float) -> float:
	return smoothstep(OPENS[layer].x, OPENS[layer].y, feeling)


func follow(feeling: float, now: float, delta: float) -> void:
	if _is_closing:
		return
	if now >= _closes_at:
		_is_closing = true
		Audio.close_layers(CLOSE)
		return
	for layer: int in LAYERS.size():
		var wanted: float = openness(layer, feeling)
		var pace: float = RISE if wanted > _levels[layer] else FALL
		_levels[layer] = lerpf(_levels[layer], wanted, 1.0 - exp(-delta * pace))
	_apply()


func levels() -> PackedFloat32Array:
	return _levels


func is_closing() -> bool:
	return _is_closing


func _apply() -> void:
	for layer: int in LAYERS.size():
		Audio.set_layer(layer, _levels[layer])
