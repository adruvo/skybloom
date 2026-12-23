class_name TraitReading
extends RefCounted
## One thing a wish asks for, measured: the value, the limits and whether it is met. The customer
## and the card after a test flight both read it from here, so they can never disagree. Numbers are
## rounded as people see them before anything is compared.

enum Unit { NUMBER, METRES, SECONDS, SHARE, FIGURE }
## Which part of the bloom is meant, when it is not all of it.
enum Part { ALL, BEGINNING, ENDING, LEFT, RIGHT }

const NOTHING: int = -1
const UNITS: Dictionary[int, Unit] = {
	WishTrait.Kind.SIZE: Unit.METRES,
	WishTrait.Kind.HEIGHT: Unit.METRES,
	WishTrait.Kind.LOWEST: Unit.METRES,
	WishTrait.Kind.DURATION: Unit.SECONDS,
	WishTrait.Kind.LATER: Unit.SECONDS,
	WishTrait.Kind.MOMENT: Unit.SECONDS,
	WishTrait.Kind.COUNT: Unit.NUMBER,
	WishTrait.Kind.OPENINGS: Unit.NUMBER,
	WishTrait.Kind.PETALS: Unit.NUMBER,
	WishTrait.Kind.SHAPE: Unit.FIGURE,
	WishTrait.Kind.BEHIND: Unit.FIGURE,
}
## Of each colour so much has to be on its own side of the sky.
const OWN_SIDE: float = 80.0
## A likeness from here on is one.
const ALIKE: float = 80.0
## Metres and seconds between two bursts that still meet.
const TOGETHER: float = 14.0
const AT_ONCE: float = 0.4

var kind: WishTrait.Kind
var unit: Unit
var part: Part = Part.ALL
var value: float = 0.0
var low: float = -INF
var high: float = INF
## Colour or shape that is asked for, and the shape that was seen.
var wanted: int = NOTHING
var seen: int = NOTHING


func is_met() -> bool:
	if unit == Unit.FIGURE:
		return BloomShape.counts_as(seen as BloomShape.Id, wanted as BloomShape.Id)
	return value >= low and value <= high


## Which way it missed.
func way() -> WishTrait.Grade:
	if is_met():
		return WishTrait.Grade.HIT
	return WishTrait.Grade.TOO_MUCH if value > high else WishTrait.Grade.TOO_LITTLE


## A figure is right or wrong. A number is too small or too large.
func has_direction() -> bool:
	return unit != Unit.FIGURE


## How far outside of the limits, 0 within them.
func off() -> float:
	return maxf(maxf(low - value, value - high), 0.0)


## Everything that one trait looks at. All of it has to be met.
static func of(asked: WishTrait, traits: BloomTraits) -> Array[TraitReading]:
	match asked.kind:
		WishTrait.Kind.COLOURS:
			return _colours(asked, traits)
		WishTrait.Kind.TURNS:
			return _turns(asked, traits)
		WishTrait.Kind.HALVES:
			return _halves(asked, traits)
		WishTrait.Kind.MEETING:
			return _meeting(asked, traits)
		WishTrait.Kind.SHAPE:
			return [_figure(asked, traits.shape)]
		WishTrait.Kind.BEHIND:
			return [_figure(asked, traits.shape_from_behind())]
		WishTrait.Kind.LIKENESS:
			return [_line(asked.kind, asked.likeness(traits) * 100.0, ALIKE, INF)]
		WishTrait.Kind.PETALS:
			return [_line(asked.kind, float(traits.clear_arms()), asked.low, asked.low)]
	return [_line(asked.kind, asked.measured(traits), asked.low, asked.high)]


## A measure nobody asked for, for those who can read them all.
static func plain(of_kind: WishTrait.Kind, traits: BloomTraits) -> TraitReading:
	var asked: WishTrait = WishTrait.ranged(of_kind, -INF)
	return _line(of_kind, asked.measured(traits), -INF, INF)


func has_limits() -> bool:
	return unit == Unit.FIGURE or low > -INF or high < INF


## A raw measure as it is written on the card. People measure a bloom from edge to edge.
static func shown(of_kind: WishTrait.Kind, raw: float) -> float:
	if is_inf(raw):
		return raw
	match unit_of(of_kind):
		Unit.SECONDS:
			return snappedf(raw, 0.1)
		Unit.SHARE:
			return roundf(raw * 100.0)
	return roundf(raw * 2.0) if of_kind == WishTrait.Kind.SIZE else roundf(raw)


static func unit_of(of_kind: WishTrait.Kind) -> Unit:
	return UNITS.get(of_kind, Unit.SHARE)


static func _line(of_kind: WishTrait.Kind, raw: float, from: float, to: float) -> TraitReading:
	var result: TraitReading = TraitReading.new()
	result.kind = of_kind
	result.unit = unit_of(of_kind)
	if of_kind == WishTrait.Kind.LIKENESS:
		result.value = roundf(raw)
		result.low = from
		return result
	result.value = shown(of_kind, raw)
	result.low = shown(of_kind, from)
	result.high = shown(of_kind, to)
	return result


static func _figure(asked: WishTrait, seen_as: BloomShape.Id) -> TraitReading:
	var result: TraitReading = TraitReading.new()
	result.kind = asked.kind
	result.unit = Unit.FIGURE
	result.wanted = asked.shape
	result.seen = seen_as
	return result


static func _colours(asked: WishTrait, traits: BloomTraits) -> Array[TraitReading]:
	var result: Array[TraitReading] = []
	for colour: int in asked.colours:
		var share: float = StarColours.share(traits.palette, colour)
		result.append(_line(asked.kind, share, asked.low, INF))
		result[-1].wanted = colour
	return result


static func _turns(asked: WishTrait, traits: BloomTraits) -> Array[TraitReading]:
	var first: TraitReading = _line(
		asked.kind, StarColours.share(traits.early, asked.colours[0]), asked.low, INF
	)
	first.wanted = asked.colours[0]
	first.part = Part.BEGINNING
	var last: TraitReading = _line(
		asked.kind, StarColours.share(traits.late, asked.colours[1]), asked.low, INF
	)
	last.wanted = asked.colours[1]
	last.part = Part.ENDING
	return [first, last]


## A colour that is hardly there is on no side.
static func _halves(asked: WishTrait, traits: BloomTraits) -> Array[TraitReading]:
	var result: Array[TraitReading] = []
	for side: int in 2:
		var colour: int = asked.colours[side]
		var line: TraitReading = _line(asked.kind, 0.0, OWN_SIDE * 0.01, INF)
		if not traits.left.is_empty() and traits.palette[colour] >= asked.low:
			var on_left: float = traits.left[colour]
			line.value = roundf((on_left if side == 0 else 1.0 - on_left) * 100.0)
		line.wanted = colour
		line.part = Part.LEFT if side == 0 else Part.RIGHT
		result.append(line)
	return result


static func _meeting(asked: WishTrait, traits: BloomTraits) -> Array[TraitReading]:
	var apart: TraitReading = TraitReading.new()
	apart.kind = asked.kind
	apart.unit = Unit.METRES
	apart.value = roundf(absf(traits.height - asked.model.height))
	apart.high = TOGETHER
	var later: TraitReading = TraitReading.new()
	later.kind = asked.kind
	later.unit = Unit.SECONDS
	later.value = snappedf(absf(traits.moment - asked.model.moment), 0.1)
	later.high = AT_ONCE
	return [apart, later]
