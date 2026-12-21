class_name Casings
extends RefCounted
## Shell sizes. Order is part of the save format: append only.
##
## capacity: stars in the whole shell. radius: metres the bloom reaches at medium charge.
## height: top of the climb in metres.

enum Id { THREE, FOUR, SIX, EIGHT, TWELVE }

const COUNT: int = 5
const TABLE: Array[Dictionary] = [
	{"key": "CASING_3", "inch": 3, "capacity": 120, "radius": 50.0, "height": 72.0, "price": 6},
	{"key": "CASING_4", "inch": 4, "capacity": 200, "radius": 64.0, "height": 90.0, "price": 22},
	{"key": "CASING_6", "inch": 6, "capacity": 360, "radius": 88.0, "height": 120.0, "price": 48},
	{"key": "CASING_8", "inch": 8, "capacity": 600, "radius": 112.0, "height": 152.0, "price": 96},
	{
		"key": "CASING_12",
		"inch": 12,
		"capacity": 1000,
		"radius": 150.0,
		"height": 200.0,
		"price": 190
	},
]


static func capacity(id: int) -> int:
	return TABLE[id]["capacity"]


static func radius(id: int) -> float:
	return TABLE[id]["radius"]


static func height(id: int) -> float:
	return TABLE[id]["height"]


static func price(id: int) -> int:
	return TABLE[id]["price"]


static func inch(id: int) -> int:
	return TABLE[id]["inch"]


static func name_key(id: int) -> String:
	return TABLE[id]["key"]
