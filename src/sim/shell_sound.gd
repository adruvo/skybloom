class_name ShellSound
extends RefCounted
## One sound a shell makes, at a moment after launch. gain is linear, count says how many
## small bangs it stands for.

enum Kind { LIFT, BREAK, CRACKLE, WHISTLE, SPLIT }

var kind: Kind
var at: float
var gain: float
var count: int


func _init(sound: Kind, time: float, loudness: float, amount: int = 1) -> void:
	kind = sound
	at = time
	gain = loudness
	count = amount
