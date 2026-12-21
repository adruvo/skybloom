class_name WishTrait
extends RefCounted
## One thing a customer wants to see, in terms the analyser can measure.

enum Kind {
	COLOURS,
	WARMTH,
	SHAPE,
	SIZE,
	DURATION,
	SOFTNESS,
	LOUDNESS,
	DENSITY,
	SYMMETRY,
	SURPRISE,
	CONTRAST,
}
enum Grade { HIT, TOO_LITTLE, TOO_MUCH }

const KEYS: PackedStringArray = [
	"COLOURS",
	"WARMTH",
	"SHAPE",
	"SIZE",
	"DURATION",
	"SOFTNESS",
	"LOUDNESS",
	"DENSITY",
	"SYMMETRY",
	"SURPRISE",
	"CONTRAST",
]
const GRADE_KEYS: PackedStringArray = ["HIT", "LESS", "MORE"]
const HIT_FROM: float = 0.8
## Distance outside the wanted range at which nothing is left of the score.
const MARGINS: Dictionary[int, float] = {
	Kind.WARMTH: 0.8,
	Kind.SIZE: 35.0,
	Kind.DURATION: 2.5,
}
const MARGIN: float = 0.4

var kind: Kind
var low: float = -INF
var high: float = INF
## COLOURS: each of them needs at least `low` of the light. More than one: all of them.
var colours: PackedInt32Array = PackedInt32Array()
var shape: BloomShape.Id = BloomShape.Id.FREE


## At least low and at most high of a measured value.
static func ranged(of: Kind, from: float, to: float = INF) -> WishTrait:
	var result: WishTrait = WishTrait.new()
	result.kind = of
	result.low = from
	result.high = to
	return result


static func in_colours(wanted: Array[int], share: float) -> WishTrait:
	var result: WishTrait = WishTrait.new()
	result.kind = Kind.COLOURS
	result.colours = PackedInt32Array(wanted)
	result.low = share
	return result


static func in_shape(wanted: BloomShape.Id) -> WishTrait:
	var result: WishTrait = WishTrait.new()
	result.kind = Kind.SHAPE
	result.shape = wanted
	return result


## 0 to 1.
func score(traits: BloomTraits) -> float:
	match kind:
		Kind.COLOURS:
			var worst: float = 1.0
			for colour: int in colours:
				worst = minf(worst, traits.palette[colour] / low)
			return worst
		Kind.SHAPE:
			var fit: float = traits.shape_fits[shape]
			var reads: float = fit / 0.62
			return clampf(reads, 0.0, 1.0) if traits.shape == shape else minf(reads, 0.6)
	var value: float = measured(traits)
	var off: float = maxf(low - value, value - high)
	return clampf(1.0 - maxf(off, 0.0) / margin(), 0.0, 1.0)


func grade(traits: BloomTraits) -> Grade:
	if score(traits) >= HIT_FROM:
		return Grade.HIT
	if kind == Kind.COLOURS or kind == Kind.SHAPE:
		return Grade.TOO_LITTLE
	return Grade.TOO_LITTLE if measured(traits) < low else Grade.TOO_MUCH


## Grades this wish can get; each needs its own line of text.
func possible_grades() -> Array[Grade]:
	var result: Array[Grade] = [Grade.HIT]
	if kind == Kind.COLOURS or kind == Kind.SHAPE or low > -INF:
		result.append(Grade.TOO_LITTLE)
	if high < INF:
		result.append(Grade.TOO_MUCH)
	return result


func margin() -> float:
	return MARGINS.get(kind, MARGIN)


func measured(traits: BloomTraits) -> float:
	var result: float = 0.0
	match kind:
		Kind.WARMTH:
			result = traits.warmth
		Kind.SIZE:
			result = traits.size
		Kind.DURATION:
			result = traits.duration
		Kind.SOFTNESS:
			result = traits.softness
		Kind.LOUDNESS:
			result = traits.loudness
		Kind.DENSITY:
			result = traits.density
		Kind.SYMMETRY:
			result = traits.symmetry
		Kind.SURPRISE:
			result = traits.surprise
		Kind.CONTRAST:
			result = traits.contrast
	return result
