class_name Catalogue
extends RefCounted
## What the workshop can use and from which evening on. Stars come in bags; amber and white
## are always there, so no evening can start with an empty bench.

enum Tool { HAND, RING, POUR, HEART, STAR, SPIRAL, LETTER_G, LETTER_R, SHELL, FISH, CROWN, PAIR }

const BAG: int = 120
## Stars of the basic kinds the harbour store tops up for free every evening.
const FREE_STARS: int = 240
const FREE_CASINGS: int = 3
## Small shells go into big ones by the handful, so there have to be more of them.
const MANY_CASINGS: int = 12

const TOOL_KEYS: PackedStringArray = [
	"TOOL_HAND",
	"TOOL_RING",
	"TOOL_POUR",
	"TOOL_HEART",
	"TOOL_STAR",
	"TOOL_SPIRAL",
	"TOOL_LETTER_G",
	"TOOL_LETTER_R",
	"TOOL_SHELL",
	"TOOL_FISH",
	"TOOL_CROWN",
	"TOOL_PAIR",
]
## The figure a mould makes. Other tools make none.
const MOULDS: Dictionary[int, int] = {
	Tool.HEART: BloomShape.Id.HEART,
	Tool.STAR: BloomShape.Id.STAR,
	Tool.SPIRAL: BloomShape.Id.SPIRAL,
	Tool.LETTER_G: BloomShape.Id.LETTER_G,
	Tool.LETTER_R: BloomShape.Id.LETTER_R,
	Tool.FISH: BloomShape.Id.FISH,
	Tool.CROWN: BloomShape.Id.CROWN,
}
## Evening of the story on which each tool turns up. Beyond the calendar: only bought.
const TOOL_EVENING: PackedInt32Array = [0, 0, 0, 1, 2, 12, 8, 17, 26, 30, 42, BOUGHT]
const BOUGHT: int = 1000
const CASING_EVENING: PackedInt32Array = [0, 1, 3, 18, 34]

const FREE_KINDS: Array[int] = [
	StarFamilies.Id.PEONY | (StarColours.Id.AMBER << 5) | (31 << 10) | (31 << 15),
	StarFamilies.Id.PEONY | (StarColours.Id.WHITE << 5) | (31 << 10) | (31 << 15),
]

## [family, colour, second colour, third colour, price of a bag, evening]
const STARS: Array[Array] = [
	[StarFamilies.Id.PEONY, StarColours.Id.AMBER, StarKind.SAME, StarKind.SAME, 16, 0],
	[StarFamilies.Id.PEONY, StarColours.Id.WHITE, StarKind.SAME, StarKind.SAME, 16, 0],
	[StarFamilies.Id.PEONY, StarColours.Id.RED, StarKind.SAME, StarKind.SAME, 20, 0],
	[StarFamilies.Id.PEONY, StarColours.Id.GREEN, StarKind.SAME, StarKind.SAME, 24, 0],
	[StarFamilies.Id.PEONY, StarColours.Id.TEAL, StarKind.SAME, StarKind.SAME, 26, 0],
	[StarFamilies.Id.CHRYSANTHEMUM, StarColours.Id.ORANGE, StarKind.SAME, StarKind.SAME, 28, 0],
	[StarFamilies.Id.CRACKLE, StarColours.Id.LEMON, StarKind.SAME, StarKind.SAME, 32, 0],
	[StarFamilies.Id.CHRYSANTHEMUM, StarColours.Id.VIOLET, StarKind.SAME, StarKind.SAME, 34, 1],
	[StarFamilies.Id.CHRYSANTHEMUM, StarColours.Id.WHITE, StarKind.SAME, StarKind.SAME, 28, 1],
	[StarFamilies.Id.RAIN, StarColours.Id.SILVER, StarKind.SAME, StarKind.SAME, 36, 1],
	[StarFamilies.Id.PEONY, StarColours.Id.PINK, StarKind.SAME, StarKind.SAME, 28, 1],
	[StarFamilies.Id.STROBE, StarColours.Id.WHITE, StarKind.SAME, StarKind.SAME, 40, 1],
	[StarFamilies.Id.WILLOW, StarColours.Id.GOLD, StarKind.SAME, StarKind.SAME, 44, 2],
	[StarFamilies.Id.GLITTER, StarColours.Id.GOLD, StarKind.SAME, StarKind.SAME, 40, 2],
	[StarFamilies.Id.CHANGING, StarColours.Id.VIOLET, StarColours.Id.LEMON, StarKind.SAME, 48, 2],
	[StarFamilies.Id.CHANGING, StarColours.Id.TEAL, StarColours.Id.RED, StarKind.SAME, 48, 2],
	[StarFamilies.Id.COMET, StarColours.Id.AMBER, StarKind.SAME, StarKind.SAME, 52, 3],
	[StarFamilies.Id.CROSSETTE, StarColours.Id.SILVER, StarKind.SAME, StarKind.SAME, 52, 3],
	[StarFamilies.Id.PEONY, StarColours.Id.BLUE, StarKind.SAME, StarKind.SAME, 60, 3],
	[StarFamilies.Id.EMBER, StarColours.Id.ORANGE, StarKind.SAME, StarKind.SAME, 30, 4],
	[StarFamilies.Id.EMBER, StarColours.Id.ROSE, StarKind.SAME, StarKind.SAME, 32, 4],
	[StarFamilies.Id.PEONY, StarColours.Id.SKY, StarKind.SAME, StarKind.SAME, 40, 4],
	[StarFamilies.Id.PEONY, StarColours.Id.ROSE, StarKind.SAME, StarKind.SAME, 28, 5],
	[StarFamilies.Id.CHRYSANTHEMUM, StarColours.Id.BLUE, StarKind.SAME, StarKind.SAME, 58, 5],
	[StarFamilies.Id.PEONY, StarColours.Id.INDIGO, StarKind.SAME, StarKind.SAME, 56, 6],
	[StarFamilies.Id.CHRYSANTHEMUM, StarColours.Id.GOLD, StarKind.SAME, StarKind.SAME, 36, 6],
	[StarFamilies.Id.CROSSETTE, StarColours.Id.RED, StarKind.SAME, StarKind.SAME, 50, 7],
	[StarFamilies.Id.LEAVES, StarColours.Id.ORANGE, StarKind.SAME, StarKind.SAME, 56, 8],
	[StarFamilies.Id.CHRYSANTHEMUM, StarColours.Id.MINT, StarKind.SAME, StarKind.SAME, 36, 8],
	[StarFamilies.Id.PEONY, StarColours.Id.CRIMSON, StarKind.SAME, StarKind.SAME, 34, 9],
	[StarFamilies.Id.LEAVES, StarColours.Id.LEMON, StarKind.SAME, StarKind.SAME, 56, 9],
	[StarFamilies.Id.EMBER, StarColours.Id.TEAL, StarKind.SAME, StarKind.SAME, 36, 10],
	[
		StarFamilies.Id.CHANGING,
		StarColours.Id.RED,
		StarColours.Id.WHITE,
		StarColours.Id.BLUE,
		70,
		10
	],
	[StarFamilies.Id.COMET, StarColours.Id.WHITE, StarKind.SAME, StarKind.SAME, 54, 11],
	[StarFamilies.Id.GHOST, StarColours.Id.SKY, StarKind.SAME, StarKind.SAME, 62, 12],
	[StarFamilies.Id.GHOST, StarColours.Id.WHITE, StarKind.SAME, StarKind.SAME, 58, 12],
	[StarFamilies.Id.CHRYSANTHEMUM, StarColours.Id.LILAC, StarKind.SAME, StarKind.SAME, 38, 12],
	[StarFamilies.Id.WHISTLE, StarColours.Id.SILVER, StarKind.SAME, StarKind.SAME, 58, 13],
	[StarFamilies.Id.COMET, StarColours.Id.GREEN, StarKind.SAME, StarKind.SAME, 56, 13],
	[StarFamilies.Id.GLITTER, StarColours.Id.SILVER, StarKind.SAME, StarKind.SAME, 44, 14],
	[StarFamilies.Id.GHOST, StarColours.Id.PINK, StarKind.SAME, StarKind.SAME, 60, 14],
	[StarFamilies.Id.STROBE, StarColours.Id.GREEN, StarKind.SAME, StarKind.SAME, 44, 15],
	[StarFamilies.Id.CRACKLE, StarColours.Id.TEAL, StarKind.SAME, StarKind.SAME, 42, 16],
	[StarFamilies.Id.CHANGING, StarColours.Id.SKY, StarColours.Id.ROSE, StarKind.SAME, 54, 16],
	[StarFamilies.Id.PEONY, StarColours.Id.PEACH, StarKind.SAME, StarKind.SAME, 30, 17],
	[StarFamilies.Id.RAIN, StarColours.Id.BLUE, StarKind.SAME, StarKind.SAME, 50, 17],
	[StarFamilies.Id.COMET, StarColours.Id.VIOLET, StarKind.SAME, StarKind.SAME, 58, 18],
	[StarFamilies.Id.GLITTER, StarColours.Id.ROSE, StarKind.SAME, StarKind.SAME, 46, 19],
	[StarFamilies.Id.LEAVES, StarColours.Id.SILVER, StarKind.SAME, StarKind.SAME, 60, 20],
	[StarFamilies.Id.CHANGING, StarColours.Id.INDIGO, StarColours.Id.GOLD, StarKind.SAME, 66, 20],
	[StarFamilies.Id.WHISTLE, StarColours.Id.LEMON, StarKind.SAME, StarKind.SAME, 58, 21],
	[StarFamilies.Id.WILLOW, StarColours.Id.SILVER, StarKind.SAME, StarKind.SAME, 56, 22],
	[
		StarFamilies.Id.CHANGING,
		StarColours.Id.GOLD,
		StarColours.Id.CRIMSON,
		StarColours.Id.INDIGO,
		80,
		22
	],
	[StarFamilies.Id.COMET, StarColours.Id.GOLD, StarKind.SAME, StarKind.SAME, 58, 23],
	[StarFamilies.Id.PEONY, StarColours.Id.LEMON, StarKind.SAME, StarKind.SAME, 32, 24],
	[StarFamilies.Id.COMET, StarColours.Id.RED, StarKind.SAME, StarKind.SAME, 58, 24],
	[StarFamilies.Id.EMBER, StarColours.Id.GREEN, StarKind.SAME, StarKind.SAME, 40, 25],
	[StarFamilies.Id.CHRYSANTHEMUM, StarColours.Id.RED, StarKind.SAME, StarKind.SAME, 40, 26],
	[StarFamilies.Id.WILLOW, StarColours.Id.AMBER, StarKind.SAME, StarKind.SAME, 56, 28],
	[StarFamilies.Id.CRACKLE, StarColours.Id.GOLD, StarKind.SAME, StarKind.SAME, 48, 28],
	[StarFamilies.Id.GHOST, StarColours.Id.GOLD, StarKind.SAME, StarKind.SAME, 64, 29],
	[StarFamilies.Id.GLITTER, StarColours.Id.GREEN, StarKind.SAME, StarKind.SAME, 50, 30],
	[StarFamilies.Id.COMET, StarColours.Id.BLUE, StarKind.SAME, StarKind.SAME, 66, 32],
	[StarFamilies.Id.STROBE, StarColours.Id.RED, StarKind.SAME, StarKind.SAME, 50, 32],
	[StarFamilies.Id.CHANGING, StarColours.Id.GREEN, StarColours.Id.PINK, StarKind.SAME, 64, 33],
	[StarFamilies.Id.WILLOW, StarColours.Id.VIOLET, StarKind.SAME, StarKind.SAME, 66, 34],
	[StarFamilies.Id.LEAVES, StarColours.Id.GOLD, StarKind.SAME, StarKind.SAME, 64, 36],
	[StarFamilies.Id.CHRYSANTHEMUM, StarColours.Id.PINK, StarKind.SAME, StarKind.SAME, 44, 37],
	[StarFamilies.Id.CROSSETTE, StarColours.Id.GOLD, StarKind.SAME, StarKind.SAME, 62, 38],
	[StarFamilies.Id.EMBER, StarColours.Id.INDIGO, StarKind.SAME, StarKind.SAME, 46, 40],
	[StarFamilies.Id.CHANGING, StarColours.Id.AMBER, StarColours.Id.INDIGO, StarKind.SAME, 72, 41],
	[StarFamilies.Id.GHOST, StarColours.Id.VIOLET, StarKind.SAME, StarKind.SAME, 68, 42],
	[StarFamilies.Id.WILLOW, StarColours.Id.ROSE, StarKind.SAME, StarKind.SAME, 66, 44],
	[StarFamilies.Id.WHISTLE, StarColours.Id.GOLD, StarKind.SAME, StarKind.SAME, 64, 45],
]


static func kind_of(row: Array) -> int:
	var family: int = row[0]
	var colour: int = row[1]
	var second: int = row[2]
	var third: int = row[3]
	return StarKind.pack(family, colour, second, third)


## Kinds that can be bought on an evening, in shop order. families: only these, if any are given.
static func kinds(evening: int, families: PackedInt32Array = []) -> Array[int]:
	var result: Array[int] = []
	for row: Array in STARS:
		var from: int = row[5]
		var kind: int = kind_of(row)
		if from <= evening and (families.is_empty() or families.has(StarKind.family(kind))):
			result.append(kind)
	return result


static func bag_price(kind: int) -> int:
	for row: Array in STARS:
		if kind_of(row) == kind:
			return row[4]
	return 0


static func casings(evening: int) -> Array[int]:
	return _open(CASING_EVENING, evening)


static func tools(evening: int) -> Array[int]:
	return _open(TOOL_EVENING, evening)


## Small casings that lie on the shelf every evening.
static func free_casings(evening: int) -> int:
	return MANY_CASINGS if evening >= TOOL_EVENING[Tool.SHELL] else FREE_CASINGS


static func _open(table: PackedInt32Array, evening: int) -> Array[int]:
	var result: Array[int] = []
	for id: int in table.size():
		if table[id] <= evening:
			result.append(id)
	return result
