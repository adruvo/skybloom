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


## Key such as WORD_SIZE_2.
static func _word(measure: String, value: float) -> String:
	var steps: Vector2 = STEPS[measure]
	var step: int = 0
	if value > steps.x:
		step = 1
	if value > steps.y:
		step = 2
	return "WORD_%s_%d" % [measure, step]


static func _tr(key: String) -> String:
	return TranslationServer.translate(key)
