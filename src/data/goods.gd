class_name Goods
extends RefCounted
## Things that are bought once and stay. Comforts make the workshop a place to sit in and help
## with nothing, machines change how the hands work, gifts change what the town looks like.
## Some are only sold to somebody the town has heard good things about.

enum Id {
	GERANIUM,
	KETTLE,
	SHIP_LAMP,
	RUG,
	RADIO,
	MODEL_BOAT,
	SCALE,
	WINDER,
	TWIN_RACK,
	SLOW_GLASS,
	SIXTH_MORTAR,
	SEVENTH_MORTAR,
	WATER_LAMPS,
	FLEET,
	BANDSTAND,
	CAROUSEL,
	CASTLE_PATH,
	PRESS,
	TURNTABLE,
	BELT,
	PAIR_CUP,
	CLOCK_KNIFE,
}
enum Group { COMFORT, MACHINE, GIFT }

## [name, price, evening from which the store has it, good name it takes, group]
const TABLE: Array[Array] = [
	["GERANIUM", 45, 1, 0, Group.COMFORT],
	["KETTLE", 90, 4, 0, Group.COMFORT],
	["SHIP_LAMP", 160, 6, 0, Group.COMFORT],
	["RUG", 210, 9, 0, Group.COMFORT],
	["RADIO", 290, 13, 0, Group.COMFORT],
	["MODEL_BOAT", 440, 17, 0, Group.COMFORT],
	["SCALE", 130, 5, 20, Group.MACHINE],
	["WINDER", 240, 10, 45, Group.MACHINE],
	["TWIN_RACK", 340, 14, 60, Group.MACHINE],
	["SLOW_GLASS", 420, 18, 80, Group.MACHINE],
	["SIXTH_MORTAR", 520, 22, 95, Group.MACHINE],
	["SEVENTH_MORTAR", 680, 29, 130, Group.MACHINE],
	["WATER_LAMPS", 420, 12, 50, Group.GIFT],
	["FLEET", 720, 20, 90, Group.GIFT],
	["BANDSTAND", 980, 26, 120, Group.GIFT],
	["CAROUSEL", 1500, 32, 150, Group.GIFT],
	["CASTLE_PATH", 1600, 36, 155, Group.GIFT],
	["PRESS", 150, 7, 30, Group.MACHINE],
	["TURNTABLE", 480, 21, 85, Group.MACHINE],
	["BELT", 620, 25, 105, Group.MACHINE],
	["PAIR_CUP", 760, 33, 140, Group.MACHINE],
	["CLOCK_KNIFE", 940, 40, 150, Group.MACHINE],
]
## Places the store has for them.
const MOST_ON_SALE: int = 7


static func name_of(id: int) -> String:
	return TABLE[id][0]


static func price(id: int) -> int:
	return TABLE[id][1]


static func evening(id: int) -> int:
	return TABLE[id][2]


static func good_name(id: int) -> int:
	return TABLE[id][3]


static func group(id: int) -> Group:
	return TABLE[id][4]


static func text_key(id: int) -> String:
	return "GOOD_" + name_of(id)


## What the store has on an evening and nobody has bought, the oldest first.
static func on_sale(evening: int, owned: PackedStringArray) -> Array[int]:
	var result: Array[int] = []
	for id: int in TABLE.size():
		var from: int = TABLE[id][2]
		if from <= evening and not owned.has(name_of(id)):
			result.append(id)
	result.sort_custom(
		func(one: int, other: int) -> bool:
			return str(TABLE[one][2]).to_int() < str(TABLE[other][2]).to_int()
	)
	return result.slice(0, MOST_ON_SALE)
