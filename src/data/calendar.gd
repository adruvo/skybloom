class_name Calendar
extends RefCounted
## The story evening by evening. Four evenings are a week, the last one of a week is a show.
## See docs/story.md for what happens and why.

const WEEK: int = 4
const EVENINGS: Array[Dictionary] = [
	{"visits": ["MARTA_OVEN", "TWINS_RACE"]},
	{"visits": ["EDVIN_HARBOUR", "ADA_SCHOOL"]},
	{"visits": ["ANSELM_WILLOW", "INES_FERRY"]},
	{"show": "FIRST_LIGHT"},
	{"visits": ["SIGNE_SHELTER", "HOLM_NINE", "RASMUS_CRATE"]},
	{"visits": ["TWINS_QUARREL", "BIRGIT_AGENDA"]},
	{"visits": ["MARTA_SHOP", "HOLM_WALL"]},
	{"show": "THE_WALL"},
	{"visits": ["EDVIN_FLARE", "INES_BEHIND"]},
	{"visits": ["TWINS_TWO", "ADA_LEAVES", "ANSELM_PHOTO"]},
	{"visits": ["MARTA_SOUP", "SIGNE_GEESE"]},
	{"show": "BOATS_COME_IN"},
	{"visits": ["CASIMIR_COPY", "ADA_JONAS", "RASMUS_DRAWING"]},
	{"visits": ["INES_WHISTLE", "BIRGIT_BUDGET"]},
	{"visits": ["MARTA_STAR", "TWINS_SNOW"]},
	{"show": "WINTER_FAIR"},
	{"visits": ["INES_ICE", "ANSELM_LISTS"]},
	{"visits": ["CASIMIR_HAND", "RASMUS_NAME", "EDVIN_SALT"]},
	{"visits": ["SIGNE_LITTER", "HOLM_MORTAR"]},
	{"show": "QUIETER"},
	{"visits": ["BIRGIT_MINUTES", "MARTA_AGAIN"]},
	{"visits": ["CASIMIR_LAST", "EDVIN_SNOW"]},
	{"visits": ["SIGNE_LEAD", "ANSELM_BENCH"]},
	{"show": "LONGEST_NIGHT"},
]


static func size() -> int:
	return EVENINGS.size()


## Key of the page that opens an evening.
static func page(evening: int) -> String:
	return "PAGE_%d" % (evening + 1)


static func visits(evening: int) -> PackedStringArray:
	var ids: Array = EVENINGS[evening].get("visits", [])
	return PackedStringArray(ids)


## Id of the show of an evening, "" when there is none.
static func show_of(evening: int) -> String:
	return EVENINGS[evening].get("show", "")


## Weeks count from 0.
static func week_of(evening: int) -> int:
	@warning_ignore("integer_division")
	return evening / WEEK


## "Week 2, evening 3", with a key that has room for both numbers.
static func title(key: String, evening: int) -> String:
	var words: String = TranslationServer.translate(key)
	return words % [week_of(evening) + 1, evening % WEEK + 1]


static func is_last(evening: int) -> bool:
	return evening == EVENINGS.size() - 1
