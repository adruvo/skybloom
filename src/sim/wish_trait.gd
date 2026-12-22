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
	COUNT,
	HEIGHT,
	BEHIND,
	LIKENESS,
	MEETING,
	OPENINGS,
	LATER,
	MOMENT,
	LOWEST,
	TURNS,
	HALVES,
	PETALS,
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
	"COUNT",
	"HEIGHT",
	"BEHIND",
	"LIKENESS",
	"MEETING",
	"OPENINGS",
	"LATER",
	"MOMENT",
	"LOWEST",
	"TURNS",
	"HALVES",
	"PETALS",
]
const GRADE_KEYS: PackedStringArray = ["HIT", "LESS", "MORE"]
const HIT_FROM: float = 0.8
## Distance outside the wanted range at which nothing is left of the score.
const MARGINS: Dictionary[int, float] = {
	Kind.WARMTH: 0.8,
	Kind.SIZE: 35.0,
	Kind.DURATION: 2.5,
	Kind.COUNT: 4.0,
	Kind.HEIGHT: 35.0,
	Kind.OPENINGS: 1.5,
	Kind.LATER: 1.0,
	Kind.MOMENT: 0.8,
	Kind.LOWEST: 45.0,
}
## Kinds that are met or not, without a direction to miss in.
const PLAIN_KINDS: Array[int] = [
	Kind.COLOURS,
	Kind.SHAPE,
	Kind.BEHIND,
	Kind.LIKENESS,
	Kind.MEETING,
	Kind.TURNS,
	Kind.HALVES,
	Kind.PETALS,
]
## Metres and seconds between two bursts at which nobody would call it a meeting.
const FAR_APART: float = 40.0
const FAR_IN_TIME: float = 1.2
const MARGIN: float = 0.4

var kind: Kind
var low: float = -INF
var high: float = INF
## COLOURS: each of them needs at least `low` of the light. More than one: all of them.
## TURNS: the first at the beginning, the second at the end. HALVES: left and right.
var colours: PackedInt32Array = PackedInt32Array()
var shape: BloomShape.Id = BloomShape.Id.FREE
## LIKENESS: the bloom on the photograph. MEETING: only its height and moment count.
var model: BloomTraits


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


## The number of lights somebody will count.
static func exactly(lights: int) -> WishTrait:
	return ranged(Kind.COUNT, float(lights), float(lights))


## A figure that reads right for those behind it.
static func from_behind(wanted: BloomShape.Id) -> WishTrait:
	var result: WishTrait = in_shape(wanted)
	result.kind = Kind.BEHIND
	return result


## Begins in one colour and ends in another.
static func turning(from: int, into: int, share: float) -> WishTrait:
	var result: WishTrait = in_colours([from, into], share)
	result.kind = Kind.TURNS
	return result


## One colour on the left and one on the right, seen from the shore.
static func halved(left: int, right: int) -> WishTrait:
	var result: WishTrait = in_colours([left, right], 0.25)
	result.kind = Kind.HALVES
	return result


## So many arms round the middle, as of a flower.
static func with_petals(number: int) -> WishTrait:
	return ranged(Kind.PETALS, float(number))


static func like(other: BloomTraits) -> WishTrait:
	var result: WishTrait = WishTrait.new()
	result.kind = Kind.LIKENESS
	result.model = other
	return result


static func beside(other: Bloom) -> WishTrait:
	var result: WishTrait = like(BloomAnalyser.measure(other))
	result.kind = Kind.MEETING
	return result


## 0 to 1.
func score(traits: BloomTraits) -> float:
	var result: float = 1.0
	match kind:
		Kind.COLOURS:
			for colour: int in colours:
				result = minf(result, StarColours.share(traits.palette, colour) / low)
		Kind.SHAPE:
			var is_named: bool = BloomShape.counts_as(traits.shape, shape)
			result = minf(traits.shape_fits[shape] / BloomShape.READ, 1.0 if is_named else 0.6)
		Kind.BEHIND:
			var behind: float = traits.behind_fits.get(shape, 0.0)
			result = behind / BloomShape.READ
		Kind.TURNS:
			var begins: float = StarColours.share(traits.early, colours[0]) / low
			result = minf(begins, StarColours.share(traits.late, colours[1]) / low)
		Kind.HALVES:
			result = _halves(traits)
		Kind.PETALS:
			result = traits.arms[int(low)] / BloomShape.READ if traits.arms.size() > 0 else 0.0
		Kind.LIKENESS:
			result = _likeness(traits)
		Kind.MEETING:
			var away: float = absf(traits.height - model.height) / FAR_APART
			var later: float = absf(traits.moment - model.moment) / FAR_IN_TIME
			result = 1.15 - maxf(away, later)
		_:
			var value: float = measured(traits)
			result = 1.0 - maxf(maxf(low - value, value - high), 0.0) / margin()
	return clampf(result, 0.0, 1.0)


func grade(traits: BloomTraits) -> Grade:
	if score(traits) >= HIT_FROM:
		return Grade.HIT
	if PLAIN_KINDS.has(kind):
		return Grade.TOO_LITTLE
	return Grade.TOO_LITTLE if measured(traits) < low else Grade.TOO_MUCH


## Grades this wish can get; each needs its own line of text.
func possible_grades() -> Array[Grade]:
	var result: Array[Grade] = [Grade.HIT]
	if PLAIN_KINDS.has(kind) or low > -INF:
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
		Kind.COUNT:
			result = float(traits.lights)
		Kind.HEIGHT:
			result = traits.height
		Kind.OPENINGS:
			result = float(traits.openings)
		Kind.LATER:
			result = traits.later
		Kind.MOMENT:
			result = traits.moment
		Kind.LOWEST:
			result = traits.lowest
	return result


## Both colours are there, each on its own side.
func _halves(traits: BloomTraits) -> float:
	if traits.left.is_empty():
		return 0.0
	var there: float = 1.0
	for colour: int in colours:
		there = minf(there, StarColours.share(traits.palette, colour) / low)
	var apart: float = minf(traits.left[colours[0]], 1.0 - traits.left[colours[1]])
	return there * clampf((apart - 0.5) / 0.38, 0.0, 1.0)


## Colour counts most, then the figure, then how wide, how long and how it ends.
func _likeness(traits: BloomTraits) -> float:
	var colours: float = 0.0
	for colour: int in traits.palette.size():
		colours += minf(traits.palette[colour], model.palette[colour])
	var figure: float = 1.0 if traits.shape == model.shape else 0.0
	var width: float = _near(traits.size, model.size, 30.0)
	var time: float = _near(traits.duration, model.duration, 2.5)
	var turn: float = _near(traits.surprise, model.surprise, 0.6)
	return 0.36 * colours + 0.22 * figure + 0.16 * width + 0.14 * time + 0.12 * turn


static func _near(value: float, goal: float, reach: float) -> float:
	return clampf(1.0 - absf(value - goal) / reach, 0.0, 1.0)
