class_name Keepsakes
extends RefCounted
## Things people leave in the workshop. Each has a place there and makes one thing easier.
## They are not stored: who has been answered has left theirs.

enum Effect {
	FREE_STARS,
	CHEAPER,
	FREE_CASING,
	FASTER_RELOAD,
	WIDER_BEAT,
	MORE_BONUS,
	DOUBLE_WRAP,
	SHOW_PAY,
	MORTAR,
	ALL_FOLDS,
	NUMBERS,
}

## [id, commission after which it arrives, effect, how much]
const TABLE: Array[Array] = [
	["PRICE_BOOK", "RASMUS_CRATE", Effect.CHEAPER, 0.1],
	["COOLING_RACK", "MARTA_SHOP", Effect.FREE_STARS, 120.0],
	["WALL_STONE", "HOLM_WALL", Effect.FASTER_RELOAD, 0.25],
	["LEAF_PRESS", "ADA_LEAVES", Effect.FREE_CASING, 1.0],
	["MANTEL_CLOCK", "ANSELM_PHOTO", Effect.WIDER_BEAT, 0.25],
	["SHIPS_BELL", "INES_WHISTLE", Effect.MORE_BONUS, 0.1],
	["TOWN_STAMP", "BIRGIT_BUDGET", Effect.SHOW_PAY, 0.15],
	["ILSES_BRUSH", "CASIMIR_HAND", Effect.DOUBLE_WRAP, 1.0],
	["FIFTH_MORTAR", "HOLM_MORTAR", Effect.MORTAR, 1.0],
	["DIVIDING_DISC", "LENE_SPEC", Effect.ALL_FOLDS, 1.0],
	["LAMP_HORN", "ODA_FEET", Effect.MORE_BONUS, 0.1],
	["TWO_BOWLS", "TORVALD_HOOK", Effect.FREE_STARS, 120.0],
	["GAUGE", "LENE_SEVEN", Effect.NUMBERS, 1.0],
]


## Ids of what stands in the workshop.
static func owned(verdicts: Dictionary[String, Verdict]) -> PackedStringArray:
	var result: PackedStringArray = PackedStringArray()
	for row: Array in TABLE:
		if verdicts.has(row[1]):
			var id: String = row[0]
			result.append(id)
	return result


## The keepsake a commission leaves behind, "" for most of them.
static func left_by(wish_id: String) -> String:
	for row: Array in TABLE:
		if row[1] == wish_id:
			return row[0]
	return ""


## Sum of an effect over everything owned.
static func total(verdicts: Dictionary[String, Verdict], effect: Effect) -> float:
	var result: float = 0.0
	for row: Array in TABLE:
		if row[2] == effect and verdicts.has(row[1]):
			var much: float = row[3]
			result += much
	return result
