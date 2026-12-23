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


## The same of a shell that is still open: only what is sure already. How large, long and loud it
## gets is not decided before the charge is in.
static func forecast(coming: BloomForecast, is_charged: bool) -> PackedStringArray:
	var result: PackedStringArray = PackedStringArray()
	var colour: int = coming.traits.main_colour()
	if colour >= 0:
		result.append(_tr(StarColours.KEYS[colour]))
	if coming.names_shape():
		result.append(_tr(BloomShape.KEYS[coming.shape]))
	if is_charged:
		result.append_array(_measures(coming.traits))
	return result


static func words(traits: BloomTraits) -> PackedStringArray:
	var result: PackedStringArray = PackedStringArray()
	var colour: int = traits.main_colour()
	if colour >= 0:
		result.append(_tr(StarColours.KEYS[colour]))
	result.append(_tr(BloomShape.KEYS[traits.shape]))
	result.append_array(_measures(traits))
	return result


static func _measures(traits: BloomTraits) -> PackedStringArray:
	return PackedStringArray(
		[
			_tr(_word("SIZE", traits.size)),
			_tr(_word("DURATION", traits.duration)),
			_tr(_word("SOFTNESS", traits.softness)),
			_tr(_word("LOUDNESS", traits.loudness)),
		]
	)


## Key such as WORD_SIZE_2.
static func _word(measure: String, value: float) -> String:
	return "WORD_%s_%d" % [measure, step_of(measure, value)]


## Which of the three words it is.
static func step_of(measure: String, value: float) -> int:
	var steps: Vector2 = STEPS[measure]
	return int(value > steps.x) + int(value > steps.y)


static func _tr(key: String) -> String:
	return TranslationServer.translate(key)
