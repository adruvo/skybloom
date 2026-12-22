class_name Comforts
extends RefCounted
## Things that make the workshop a place to sit in. They are bought once, stand there from
## then on and help with nothing.

enum Id { GERANIUM, KETTLE, SHIP_LAMP, RUG, RADIO, MODEL_BOAT }

## [name, price, evening from which the store has it]
const TABLE: Array[Array] = [
	["GERANIUM", 45, 1],
	["KETTLE", 90, 4],
	["SHIP_LAMP", 160, 6],
	["RUG", 210, 9],
	["RADIO", 290, 13],
	["MODEL_BOAT", 440, 17],
]


static func name_of(id: int) -> String:
	return TABLE[id][0]


static func price(id: int) -> int:
	return TABLE[id][1]


static func text_key(id: int) -> String:
	return "COMFORT_" + name_of(id)


## What the store has on an evening and the workshop has not.
static func on_sale(evening: int, owned: PackedStringArray) -> Array[int]:
	var result: Array[int] = []
	for id: int in TABLE.size():
		var from: int = TABLE[id][2]
		if from <= evening and not owned.has(name_of(id)):
			result.append(id)
	return result
