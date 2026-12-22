class_name NightBook
extends RefCounted
## Shows that were kept. In the save file each of them is its own share code, so a damaged one is
## missing and the others are not.

const MOST: int = 40

var nights: Array[OpenNight] = []

## A kept show never changes, except for its name, so its code is worked out once.
var _codes: Dictionary[OpenNight, String] = {}


## False when there is no room for another one.
func add(night: OpenNight) -> bool:
	if nights.size() >= MOST:
		return false
	nights.append(night)
	return true


func rename(night: OpenNight) -> void:
	night.title = (night.title + 1) % Recipe.TITLES
	_codes.erase(night)


func forget(night: OpenNight) -> void:
	nights.erase(night)
	_codes.erase(night)


func to_codes() -> Array:
	var result: Array = []
	for night: OpenNight in nights:
		if not _codes.has(night):
			_codes[night] = ShareCode.of_show(night)
		result.append(_codes[night])
	return result


func read(codes: PackedStringArray) -> void:
	for code: String in codes:
		var night: OpenNight = ShareCode.read(code).show
		if night != null:
			add(night)
