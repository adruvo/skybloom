class_name Fields
extends RefCounted
## Reads typed values out of saved dictionaries. JSON turns every number into a float and a
## damaged file can hold anything, so every read has a fallback.


static func to_int(value: Variant, fallback: int = 0) -> int:
	if value is int or value is float:
		var number: float = value
		return int(number)
	return fallback


static func to_float(value: Variant, fallback: float = 0.0) -> float:
	if value is int or value is float:
		var number: float = value
		return number if is_finite(number) else fallback
	return fallback


static func whole(data: Dictionary, key: String, fallback: int = 0) -> int:
	return to_int(data.get(key), fallback)


static func number(data: Dictionary, key: String, fallback: float = 0.0) -> float:
	return to_float(data.get(key), fallback)


static func flag(data: Dictionary, key: String, fallback: bool = false) -> bool:
	var value: Variant = data.get(key)
	if value is bool:
		var result: bool = value
		return result
	return fallback


static func text(data: Dictionary, key: String, fallback: String = "") -> String:
	var value: Variant = data.get(key)
	if value is String or value is StringName:
		return str(value)
	return fallback


static func list(data: Dictionary, key: String) -> Array:
	var value: Variant = data.get(key)
	if value is Array:
		var result: Array = value
		return result
	return []


static func table(data: Dictionary, key: String) -> Dictionary:
	var value: Variant = data.get(key)
	if value is Dictionary:
		var result: Dictionary = value
		return result
	return {}


static func words(data: Dictionary, key: String) -> PackedStringArray:
	var result: PackedStringArray = PackedStringArray()
	for item: Variant in list(data, key):
		if item is String:
			result.append(str(item))
	return result
