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
}
## Kinds that are met or not, without a direction to miss in.
const PLAIN_KINDS: Array[int] = [Kind.COLOURS, Kind.SHAPE, Kind.BEHIND, Kind.LIKENESS, Kind.MEETING]
## Metres and seconds between two bursts at which nobody would call it a meeting.
const FAR_APART: float = 40.0
const FAR_IN_TIME: float = 1.2
const MARGIN: float = 0.4

var kind: Kind
var low: float = -INF
var high: float = INF
## COLOURS: each of them needs at least `low` of the light. More than one: all of them.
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
	match kind:
		Kind.COLOURS:
			var worst: float = 1.0
			for colour: int in colours:
				worst = minf(worst, StarColours.share(traits.palette, colour) / low)
			return worst
		Kind.SHAPE:
			var fit: float = traits.shape_fits[shape]
			var reads: float = fit / 0.62
			var is_named: bool = BloomShape.counts_as(traits.shape, shape)
			return clampf(reads, 0.0, 1.0) if is_named else minf(reads, 0.6)
		Kind.BEHIND:
			var behind: float = traits.behind_fits.get(shape, 0.0)
			return clampf(behind / 0.62, 0.0, 1.0)
		Kind.LIKENESS:
			return _likeness(traits)
		Kind.MEETING:
			var away: float = absf(traits.height - model.height) / FAR_APART
			var later: float = absf(traits.moment - model.moment) / FAR_IN_TIME
			return clampf(1.15 - maxf(away, later), 0.0, 1.0)
	var value: float = measured(traits)
	var off: float = maxf(low - value, value - high)
	return clampf(1.0 - maxf(off, 0.0) / margin(), 0.0, 1.0)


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
	return result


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
