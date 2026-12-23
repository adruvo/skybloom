class_name DogEars
extends RefCounted
## Six dogs under the bench. They hear a shell before it flies, and they are never wrong.

## Loudness from which they do the next thing. The third is where Signe's quiet ends.
const FROM: PackedFloat32Array = [0.36, 0.42, 0.46]
const KEYS: PackedStringArray = ["DOGS_SLEEP", "DOGS_LOOK", "DOGS_STAND", "DOGS_HIDE"]

var _heard: int = 0
var _says: String = KEYS[0]


## Text key for what they do about this shell.
func says(design: ShellDesign) -> String:
	var print_of: int = design.fingerprint()
	if print_of != _heard:
		_heard = print_of
		_says = KEYS[_level(BloomAnalyser.loudness(BloomBuilder.build(design)))]
	return _says


static func _level(loudness: float) -> int:
	var result: int = 0
	for from: float in FROM:
		result += int(loudness > from)
	return result
