class_name Week
extends RefCounted
## The first week of the story, evening by evening.

const EVENINGS: Array[Dictionary] = [
	{"page": "PAGE_1", "visits": ["MARTA_OVEN", "TWINS_RACE"]},
	{"page": "PAGE_2", "visits": ["EDVIN_HARBOUR", "ADA_SCHOOL"]},
	{"page": "PAGE_3", "visits": ["ANSELM_WILLOW", "INES_FERRY"]},
	{"page": "PAGE_4", "visits": []},
]
const SHOW_EVENING: int = 3
const START_MONEY: int = 60
const SHOW_SECONDS: float = 60.0
const SHOW_MORTARS: int = 3
## Entries on the line of time, and shells in all of them together.
const SHOW_CUES: int = 44
const SHOW_SHELLS: int = 120
const SHOW_PAY: int = 220


static func page(evening: int) -> String:
	return EVENINGS[evening]["page"]


static func visits(evening: int) -> PackedStringArray:
	var ids: Array = EVENINGS[evening]["visits"]
	return PackedStringArray(ids)
