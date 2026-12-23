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
## NEARLY: outside an exact wish, but by so little that everybody can see what was meant.
enum Grade { HIT, TOO_LITTLE, TOO_MUCH, NEARLY }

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
const GRADE_KEYS: PackedStringArray = ["HIT", "LESS", "MORE", "NEARLY"]
## What a part of a wish that is not met is worth at the most. The edge is hard: what the card
## shows as the limit is the limit.
const MISSED: float = 0.79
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
## How far outside an exact wish people still say "nearly", in what the card shows.
const NEAR: Dictionary[int, float] = {
	Kind.COUNT: 2.0,
	Kind.SIZE: 8.0,
	Kind.HEIGHT: 6.0,
	Kind.LOUDNESS: 6.0,
	Kind.MOMENT: 0.3,
	Kind.LOWEST: 8.0,
	Kind.LATER: 0.3,
	Kind.DURATION: 0.4,
}
## One light more or less is nearly fifty, but it is not nearly nine.
const COUNTED_FROM: float = 20.0
## What a copy is made of, and how much each part counts.
const LIKE_PARTS: Dictionary[Kind, float] = {
	Kind.COLOURS: 0.36,
	Kind.SHAPE: 0.22,
	Kind.SIZE: 0.16,
	Kind.DURATION: 0.14,
	Kind.SURPRISE: 0.12,
}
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


## What the bloom shows of this trait, each value beside its limits.
func readings(traits: BloomTraits) -> Array[TraitReading]:
	return TraitReading.of(self, traits)


func is_met(traits: BloomTraits) -> bool:
	return readings(traits).all(func(line: TraitReading) -> bool: return line.is_met())


## Asked for as a number and not as a direction: there is too little and too much.
func is_exact() -> bool:
	return low > -INF and high < INF and not PLAIN_KINDS.has(kind)


## 1 for what is met. The rest is worth less the farther away it is.
func score(traits: BloomTraits) -> float:
	return 1.0 if is_met(traits) else clampf(_closeness(traits), 0.0, MISSED)


func grade(traits: BloomTraits) -> Grade:
	if is_met(traits):
		return Grade.HIT
	if PLAIN_KINDS.has(kind):
		return Grade.TOO_LITTLE
	var line: TraitReading = readings(traits)[0]
	if knows_nearly() and line.off() <= NEAR[kind] + 0.001:
		return Grade.NEARLY
	return Grade.TOO_LITTLE if line.value < line.low else Grade.TOO_MUCH


func knows_nearly() -> bool:
	return is_exact() and NEAR.has(kind) and (kind != Kind.COUNT or low >= COUNTED_FROM)


## Grades this wish can get; each needs its own line of text.
func possible_grades() -> Array[Grade]:
	var result: Array[Grade] = [Grade.HIT]
	if PLAIN_KINDS.has(kind) or low > -INF:
		result.append(Grade.TOO_LITTLE)
	if high < INF:
		result.append(Grade.TOO_MUCH)
	if knows_nearly():
		result.append(Grade.NEARLY)
	return result


func _closeness(traits: BloomTraits) -> float:
	match kind:
		Kind.COLOURS, Kind.TURNS, Kind.HALVES:
			var least: float = 1.0
			for line: TraitReading in readings(traits):
				least = minf(least, line.value / line.low)
			return least * MISSED
		Kind.SHAPE:
			return minf(traits.shape_fits[shape] / BloomShape.READ, 0.6)
		Kind.BEHIND:
			var clear_behind: float = traits.behind_fits.get(shape, 0.0)
			return minf(clear_behind / BloomShape.READ, 0.6)
		Kind.PETALS:
			var clear: float = traits.arms[int(low)] if traits.arms.size() > 0 else 0.0
			return clear / BloomTraits.CLEAR * MISSED
		Kind.LIKENESS:
			return likeness(traits)
		Kind.MEETING:
			var away: float = absf(traits.height - model.height) / FAR_APART
			return 1.15 - maxf(away, absf(traits.moment - model.moment) / FAR_IN_TIME)
	var value: float = measured(traits)
	return MISSED - maxf(maxf(low - value, value - high), 0.0) / margin()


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


## Colour counts most, then the figure, then how wide, how long and how it ends.
func likeness(traits: BloomTraits) -> float:
	var result: float = 0.0
	var parts: Dictionary[Kind, float] = _alike(traits)
	for part: Kind in LIKE_PARTS:
		result += LIKE_PARTS[part] * parts[part]
	return result


## What keeps a copy away from its model more than anything else.
func least_alike(traits: BloomTraits) -> Kind:
	var parts: Dictionary[Kind, float] = _alike(traits)
	var result: Kind = Kind.COLOURS
	for part: Kind in LIKE_PARTS:
		if LIKE_PARTS[part] * (1.0 - parts[part]) > LIKE_PARTS[result] * (1.0 - parts[result]):
			result = part
	return result


## How near each part of a copy comes, 0 to 1.
func _alike(traits: BloomTraits) -> Dictionary[Kind, float]:
	var colours: float = 0.0
	for colour: int in traits.palette.size():
		colours += minf(traits.palette[colour], model.palette[colour])
	return {
		Kind.COLOURS: colours,
		Kind.SHAPE: 1.0 if BloomShape.counts_as(traits.shape, model.shape) else 0.0,
		Kind.SIZE: _near(traits.size, model.size, 30.0),
		Kind.DURATION: _near(traits.duration, model.duration, 2.5),
		Kind.SURPRISE: _near(traits.surprise, model.surprise, 0.6),
	}


static func _near(value: float, goal: float, reach: float) -> float:
	return clampf(1.0 - absf(value - goal) / reach, 0.0, 1.0)
