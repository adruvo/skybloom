class_name TraitWords
extends RefCounted
## Says in plain words what a bloom was like, without judging it.

## Upper ends of the first two of three words per measure.
const STEPS: Dictionary[String, Vector2] = {
	"SIZE": Vector2(48.0, 75.0),
	"DURATION": Vector2(2.6, 4.6),
	"SOFTNESS": Vector2(0.4, 0.68),
	"LOUDNESS": Vector2(0.35, 0.62),
}

## Text of everything that can be said in a number, in the order in which it is said.
const NUMBERS: Dictionary[int, String] = {
	WishTrait.Kind.COUNT: "NUMBER_LIGHTS",
	WishTrait.Kind.PETALS: "NUMBER_ARMS",
	WishTrait.Kind.OPENINGS: "NUMBER_BREAKS",
	WishTrait.Kind.LATER: "NUMBER_LATER",
	WishTrait.Kind.MOMENT: "NUMBER_MOMENT",
	WishTrait.Kind.HEIGHT: "NUMBER_HEIGHT",
	WishTrait.Kind.SIZE: "NUMBER_WIDE",
	WishTrait.Kind.LOWEST: "NUMBER_LOWEST",
	WishTrait.Kind.DURATION: "NUMBER_LONG",
	WishTrait.Kind.LOUDNESS: "NUMBER_LOUD",
}
## Words say enough about these unless somebody drew a line on both sides.
const IN_WORDS: Array[int] = [WishTrait.Kind.SIZE, WishTrait.Kind.LOUDNESS]
## What the gauge shows without being asked.
const GAUGED: Array[int] = [
	WishTrait.Kind.HEIGHT,
	WishTrait.Kind.SIZE,
	WishTrait.Kind.DURATION,
	WishTrait.Kind.LOUDNESS,
]


static func sentence(traits: BloomTraits) -> String:
	return ", ".join(words(traits))


static func words(traits: BloomTraits) -> PackedStringArray:
	var result: PackedStringArray = PackedStringArray()
	var colour: int = traits.main_colour()
	if colour >= 0:
		result.append(_tr(StarColours.KEYS[colour]))
	result.append(_tr(BloomShape.KEYS[traits.shape]))
	result.append(_tr(_word("SIZE", traits.size)))
	result.append(_tr(_word("DURATION", traits.duration)))
	result.append(_tr(_word("SOFTNESS", traits.softness)))
	result.append(_tr(_word("LOUDNESS", traits.loudness)))
	return result


## What a customer could have measured, for those who asked in numbers. everything: somebody has
## left a gauge here that knows them all.
static func numbers(asked: Wish, traits: BloomTraits, everything: bool) -> PackedStringArray:
	var kinds: Dictionary[int, bool] = {}
	for wanted: WishTrait in asked.traits:
		var is_exact: bool = wanted.low > -INF and wanted.high < INF
		if is_exact or not wanted.kind in IN_WORDS:
			kinds[wanted.kind] = true
	if everything:
		for kind: int in GAUGED:
			kinds[kind] = true
	var result: PackedStringArray = PackedStringArray()
	for kind: int in NUMBERS:
		if kinds.has(kind):
			result.append(_number(kind, traits))
	return result


static func _number(kind: int, traits: BloomTraits) -> String:
	var key: String = NUMBERS[kind]
	match kind:
		WishTrait.Kind.COUNT:
			return _tr(key) % traits.lights
		WishTrait.Kind.OPENINGS:
			return _tr(key) % traits.openings
		WishTrait.Kind.HEIGHT:
			return _tr(key) % roundi(traits.height)
		WishTrait.Kind.SIZE:
			return _tr(key) % roundi(traits.size * 2.0)
		WishTrait.Kind.LOWEST:
			var away: int = roundi(absf(traits.lowest))
			return _tr(key if traits.lowest >= 0.0 else key + "_UNDER") % away
		WishTrait.Kind.MOMENT:
			return _tr(key) % traits.moment
		WishTrait.Kind.LATER:
			return _tr(key) % traits.later
		WishTrait.Kind.DURATION:
			return _tr(key) % traits.duration
		WishTrait.Kind.LOUDNESS:
			return _tr(key) % roundi(traits.loudness * 100.0)
	var arms: int = traits.clear_arms()
	return _tr(key) % arms if arms > 0 else _tr(key + "_NONE")


## Key such as WORD_SIZE_2.
static func _word(measure: String, value: float) -> String:
	return "WORD_%s_%d" % [measure, step_of(measure, value)]


## Which of the three words it is.
static func step_of(measure: String, value: float) -> int:
	var steps: Vector2 = STEPS[measure]
	return int(value > steps.x) + int(value > steps.y)


static func _tr(key: String) -> String:
	return TranslationServer.translate(key)
