class_name Themes
extends RefCounted
## What the bay would like to see this week, in the open bay. The calendar of the real world
## picks one, so everybody has the same in the same week. Nobody has to follow it.
##
## Texts: WISH_<ID>_SHELL, _ASK and _HINT in locale/story.csv.

const WEEK_SECONDS: int = 7 * 24 * 3600
## The first of January 1970 was a Thursday; weeks begin on Monday.
const MONDAY: int = 3 * 24 * 3600
const PAY: int = 0
## Themes of the people the demo knows, with parts the demo has.
const DEMO: PackedStringArray = [
	"BAY_LANTERNS", "BAY_ONE_COLOUR", "BAY_GOLD", "BAY_FEW", "BAY_BRIEF"
]

## id: [who asks, traits]
static var _table: Dictionary[String, Array] = {
	"BAY_LANTERNS": ["marta", [_at_least(WishTrait.Kind.WARMTH, 0.55), _count(13.0, 40.0)]],
	"BAY_RAIN": ["signe", [_at_most(WishTrait.Kind.LOUDNESS, 0.28), _longer(4.5)]],
	"BAY_CAT": ["twins", [_figure(BloomShape.Id.FISH)]],
	"BAY_ONE_COLOUR": ["ada", [_at_most(WishTrait.Kind.CONTRAST, 0.18), _wide(74.0)]],
	"BAY_LOW": ["torvald", [_at_most(WishTrait.Kind.HEIGHT, 68.0), _wide(45.0)]],
	"BAY_LOUD": ["oda", [_at_least(WishTrait.Kind.LOUDNESS, 0.78), _wide(84.0)]],
	"BAY_SEVEN": ["lene", [_count(7.0, 7.0), _at_least(WishTrait.Kind.SYMMETRY, 0.72)]],
	"BAY_GOLD": ["anselm", [_in([StarColours.Id.GOLD], 0.5), _longer(4.0)]],
	"BAY_COLD": ["ines", [_at_most(WishTrait.Kind.WARMTH, -0.3), _wide(64.0)]],
	"BAY_BALL": ["holm", [_figure(BloomShape.Id.BALL), _at_least(WishTrait.Kind.SYMMETRY, 0.77)]],
	"BAY_QUARREL": ["casimir", [_at_least(WishTrait.Kind.CONTRAST, 0.52)]],
	"BAY_HEART": ["rasmus", [_figure(BloomShape.Id.HEART), _wide(64.0)]],
	"BAY_CROWN": ["birgit", [_figure(BloomShape.Id.CROWN)]],
	"BAY_BRIEF": ["edvin", [_at_most(WishTrait.Kind.DURATION, 2.7), _wide(74.0)]],
	"BAY_TWICE": ["marta", [_openings(2.0)]],
	"BAY_FIVE_TIMES": ["lene", [_openings(5.0), _wide(94.0)]],
	"BAY_MANY": ["casimir", [_count(700.0, INF)]],
	"BAY_FEW": ["anselm", [_count(1.0, 3.0), _longer(2.5)]],
	"BAY_PETALS": ["ada", [_petals(8.0)]],
	"BAY_CHANGE": ["ines", [_at_least(WishTrait.Kind.SURPRISE, 0.52)]],
	"BAY_SOFT": ["signe", [_at_least(WishTrait.Kind.SOFTNESS, 0.77), _wide(74.0)]],
	"BAY_RING": ["holm", [_figure(BloomShape.Id.RING), _wide(74.0)]],
	"BAY_BIG": ["twins", [_wide(134.0)]],
	"BAY_LATE": ["rasmus", [_at_least(WishTrait.Kind.MOMENT, 5.8)]],
	"BAY_ROSE": ["edvin", [_in([StarColours.Id.ROSE, StarColours.Id.WHITE], 0.25)]],
	"BAY_SPIRAL": ["torvald", [_figure(BloomShape.Id.SPIRAL)]],
}


static func ids() -> PackedStringArray:
	return PackedStringArray(_table.keys())


static func find(id: String) -> Wish:
	var wanted: Array[WishTrait] = []
	var row: Array = _table[id][1]
	wanted.assign(row)
	return Wish.new(id, str(_table[id][0]), wanted, PAY)


## Number of the week of a moment, in seconds since 1970.
static func week_of(seconds: int) -> int:
	return floori(float(seconds + MONDAY) / float(WEEK_SECONDS))


static func of_week(week: int, in_demo: bool = false) -> String:
	var all: PackedStringArray = DEMO if in_demo else ids()
	return all[posmod(week, all.size())]


static func _at_least(kind: WishTrait.Kind, low: float) -> WishTrait:
	return WishTrait.ranged(kind, low)


static func _at_most(kind: WishTrait.Kind, high: float) -> WishTrait:
	return WishTrait.ranged(kind, -INF, high)


static func _wide(metres: float) -> WishTrait:
	return WishTrait.ranged(WishTrait.Kind.SIZE, metres)


static func _longer(seconds: float) -> WishTrait:
	return WishTrait.ranged(WishTrait.Kind.DURATION, seconds)


static func _count(low: float, high: float) -> WishTrait:
	return WishTrait.ranged(WishTrait.Kind.COUNT, low, high)


static func _openings(times: float) -> WishTrait:
	return WishTrait.ranged(WishTrait.Kind.OPENINGS, times, times)


static func _petals(rays: float) -> WishTrait:
	return WishTrait.with_petals(int(rays))


static func _figure(shape: BloomShape.Id) -> WishTrait:
	return WishTrait.in_shape(shape)


static func _in(colours: Array[int], share: float) -> WishTrait:
	return WishTrait.in_colours(colours, share)
