class_name Catalogue
extends RefCounted
## What the workshop can use and from which evening on. Stars come in bags; amber and white
## are always there, so no evening can start with an empty bench.

enum Tool { HAND, RING, POUR, HEART, STAR }

const BAG: int = 120
## Stars of the basic kinds the harbour store tops up for free every evening.
const FREE_STARS: int = 240
const FREE_CASINGS: int = 2

const TOOL_KEYS: PackedStringArray = [
	"TOOL_HAND", "TOOL_RING", "TOOL_POUR", "TOOL_HEART", "TOOL_STAR"
]
## Evening of the first week each tool turns up. A tool beyond the week is not in the build.
const TOOL_EVENING: PackedInt32Array = [0, 0, 0, 1, 2]
const CASING_EVENING: PackedInt32Array = [0, 1, 3, 99, 99]

const FREE_KINDS: Array[int] = [
	StarFamilies.Id.PEONY | (StarColours.Id.AMBER << 5) | (15 << 9) | (15 << 13),
	StarFamilies.Id.PEONY | (StarColours.Id.WHITE << 5) | (15 << 9) | (15 << 13),
]

## [family, colour, second colour, price of a bag, evening]
const STARS: Array[Array] = [
	[StarFamilies.Id.PEONY, StarColours.Id.AMBER, StarKind.SAME, 16, 0],
	[StarFamilies.Id.PEONY, StarColours.Id.WHITE, StarKind.SAME, 16, 0],
	[StarFamilies.Id.PEONY, StarColours.Id.RED, StarKind.SAME, 20, 0],
	[StarFamilies.Id.PEONY, StarColours.Id.GREEN, StarKind.SAME, 24, 0],
	[StarFamilies.Id.CHRYSANTHEMUM, StarColours.Id.ORANGE, StarKind.SAME, 28, 0],
	[StarFamilies.Id.CRACKLE, StarColours.Id.LEMON, StarKind.SAME, 32, 0],
	[StarFamilies.Id.CHRYSANTHEMUM, StarColours.Id.WHITE, StarKind.SAME, 28, 1],
	[StarFamilies.Id.RAIN, StarColours.Id.SILVER, StarKind.SAME, 36, 1],
	[StarFamilies.Id.PEONY, StarColours.Id.PINK, StarKind.SAME, 28, 1],
	[StarFamilies.Id.STROBE, StarColours.Id.WHITE, StarKind.SAME, 40, 1],
	[StarFamilies.Id.WILLOW, StarColours.Id.GOLD, StarKind.SAME, 44, 2],
	[StarFamilies.Id.GLITTER, StarColours.Id.GOLD, StarKind.SAME, 40, 2],
	[StarFamilies.Id.CHANGING, StarColours.Id.VIOLET, StarColours.Id.LEMON, 48, 2],
	[StarFamilies.Id.COMET, StarColours.Id.AMBER, StarKind.SAME, 52, 3],
	[StarFamilies.Id.CROSSETTE, StarColours.Id.SILVER, StarKind.SAME, 52, 3],
	[StarFamilies.Id.PEONY, StarColours.Id.BLUE, StarKind.SAME, 88, 3],
]


static func kind_of(row: Array) -> int:
	var family: int = row[0]
	var colour: int = row[1]
	var second: int = row[2]
	return StarKind.pack(family, colour, second)


## Kinds that can be bought on an evening, in shop order.
static func kinds(evening: int) -> Array[int]:
	var result: Array[int] = []
	for row: Array in STARS:
		var from: int = row[4]
		if from <= evening:
			result.append(kind_of(row))
	return result


static func bag_price(kind: int) -> int:
	for row: Array in STARS:
		if kind_of(row) == kind:
			return row[3]
	return 0


static func casings(evening: int) -> Array[int]:
	return _open(CASING_EVENING, evening)


static func tools(evening: int) -> Array[int]:
	return _open(TOOL_EVENING, evening)


static func _open(table: PackedInt32Array, evening: int) -> Array[int]:
	var result: Array[int] = []
	for id: int in table.size():
		if table[id] <= evening:
			result.append(id)
	return result
