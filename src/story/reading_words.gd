class_name ReadingWords
extends RefCounted
## Writes a measured part of a wish for the card after a test and for the slip of the answer: what
## it is, what the sky showed and where the limit is.

const PARTS: Dictionary[TraitReading.Part, String] = {
	TraitReading.Part.BEGINNING: "PART_BEGINNING",
	TraitReading.Part.ENDING: "PART_ENDING",
	TraitReading.Part.LEFT: "PART_LEFT",
	TraitReading.Part.RIGHT: "PART_RIGHT",
}
## Shares that people know as a number and not as a part of a hundred.
const BARE: Array[WishTrait.Kind] = [
	WishTrait.Kind.WARMTH,
	WishTrait.Kind.SOFTNESS,
	WishTrait.Kind.LOUDNESS,
	WishTrait.Kind.DENSITY,
	WishTrait.Kind.SYMMETRY,
	WishTrait.Kind.SURPRISE,
	WishTrait.Kind.CONTRAST,
]


static func name(line: TraitReading) -> String:
	if line.unit == TraitReading.Unit.FIGURE or line.wanted == TraitReading.NOTHING:
		var key: String = "READING_" + WishTrait.KEYS[line.kind]
		if line.kind == WishTrait.Kind.MEETING and line.unit == TraitReading.Unit.SECONDS:
			key += "_LATE"
		return _tr(key)
	var colour: String = _tr(StarColours.KEYS[line.wanted])
	return colour if line.part == TraitReading.Part.ALL else _tr(PARTS[line.part]) % colour


static func value(line: TraitReading) -> String:
	if line.unit == TraitReading.Unit.FIGURE:
		return _tr(BloomShape.KEYS[line.seen])
	if line.kind == WishTrait.Kind.PETALS and line.value < 1.0:
		return _tr("READING_NONE")
	return _number(line, line.value)


## Empty when nobody drew a line.
static func limit(line: TraitReading) -> String:
	if line.unit == TraitReading.Unit.FIGURE:
		return _tr("LIMIT_FIGURE") % _tr(BloomShape.KEYS[line.wanted])
	if line.low > -INF and line.high < INF:
		if is_equal_approx(line.low, line.high):
			return _tr("LIMIT_EXACT") % _number(line, line.low)
		return _tr("LIMIT_BETWEEN") % [decimal(line.low, line.unit), _number(line, line.high)]
	if line.low > -INF:
		return _tr("LIMIT_LEAST") % _number(line, line.low)
	return _tr("LIMIT_MOST") % _number(line, line.high) if line.high < INF else ""


## All of a line in one breath.
static func sentence(line: TraitReading) -> String:
	var said: String = "%s: %s" % [name(line), value(line)]
	return "%s (%s)" % [said, limit(line)] if line.has_limits() else said


static func furthest(part: WishTrait.Kind) -> String:
	return _tr("READING_LIKENESS_LEAST") % _tr("READING_" + WishTrait.KEYS[part])


## A number the way this language writes it.
static func decimal(number: float, unit: TraitReading.Unit = TraitReading.Unit.SECONDS) -> String:
	if unit != TraitReading.Unit.SECONDS:
		return str(roundi(number))
	return ("%.1f" % number).replace(".", _tr("DECIMAL_POINT"))


static func _number(line: TraitReading, number: float) -> String:
	var written: String = decimal(number, line.unit)
	match line.unit:
		TraitReading.Unit.METRES:
			return _tr("UNIT_METRES") % written
		TraitReading.Unit.SECONDS:
			return _tr("UNIT_SECONDS") % written
		TraitReading.Unit.SHARE:
			return written if BARE.has(line.kind) else _tr("UNIT_SHARE") % written
	return written


static func _tr(key: String) -> String:
	return TranslationServer.translate(key)
