class_name WishesSpring
extends RefCounted
## Commissions of season three, weeks seven to nine. What they are about: docs/story.md.

static var _makers: Dictionary[String, Callable] = {
	"TORVALD_LOW": _torvald_low,
	"LENE_SPEC": _lene_spec,
	"ODA_FEET": _oda_feet,
	"SIGNE_FORM": _signe_form,
	"TWINS_FLAG": _twins_flag,
	"MARTA_TWICE": _marta_twice,
	"ANSELM_CLOCK": _anselm_clock,
	"ADA_PETALS": _ada_petals,
	"INES_LIGHTS": _ines_lights,
	"RASMUS_HALF": _rasmus_half,
	"TORVALD_HOOK": _torvald_hook,
	"SIGNE_EGGS": _signe_eggs,
	"LENE_SEVEN": _lene_seven,
	"EDVIN_BOTH": _edvin_both,
	"ODA_SIGNAL": _oda_signal,
	"MARTA_FIRST": _marta_first,
	"BIRGIT_QUESTION": _birgit_question,
	"HOLM_TWELVE": _holm_twelve,
}


static func ids() -> PackedStringArray:
	return PackedStringArray(_makers.keys())


static func find(id: String) -> Wish:
	return _makers[id].call()


## He does not look up. It has to come down to where he is: touch the water, not drown in it.
static func _torvald_low() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.ranged(WishTrait.Kind.LOWEST, 0.0, 8.0),
		WishTrait.ranged(WishTrait.Kind.LOUDNESS, -INF, 0.46),
		WishTrait.ranged(WishTrait.Kind.SOFTNESS, 0.6),
	]
	return Wish.new("TORVALD_LOW", "torvald", wanted, 112)


## An engineer orders in numbers. Three of them, and each is a different tool.
static func _lene_spec() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.exactly(60),
		WishTrait.ranged(WishTrait.Kind.SIZE, 50.0, 54.0),
		WishTrait.ranged(WishTrait.Kind.HEIGHT, 86.0, 94.0),
	]
	return Wish.new("LENE_SPEC", "lene", wanted, 124)


## She hears with her feet. Loud, and low enough that the rock passes it on.
static func _oda_feet() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.ranged(WishTrait.Kind.LOUDNESS, 0.8),
		WishTrait.ranged(WishTrait.Kind.LOWEST, -INF, 30.0),
		WishTrait.ranged(WishTrait.Kind.SIZE, 65.0),
	]
	return Wish.new("ODA_FEET", "oda", wanted, 128)


## A new form. It begins as a question and ends as permission, and nobody is woken by it.
static func _signe_form() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.turning(StarColours.Id.LEMON, StarColours.Id.GREEN, 0.5),
		WishTrait.ranged(WishTrait.Kind.LOUDNESS, -INF, 0.46),
	]
	return Wish.new("SIGNE_FORM", "signe", wanted, 118)


## Port and starboard. Red on one side, green on the other, one shell.
static func _twins_flag() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.halved(StarColours.Id.RED, StarColours.Id.GREEN),
		WishTrait.in_shape(BloomShape.Id.BALL),
	]
	return Wish.new("TWINS_FLAG", "twins", wanted, 122)


## Dough rises twice. The first shell with another one inside it.
static func _marta_twice() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.ranged(WishTrait.Kind.OPENINGS, 2.0, 2.0),
		WishTrait.ranged(WishTrait.Kind.WARMTH, 0.4),
	]
	return Wish.new("MARTA_TWICE", "marta", wanted, 132)


## A clock face from a drawing. On the back of the drawing is a list.
static func _anselm_clock() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.in_shape(BloomShape.Id.CLOCK),
		WishTrait.ranged(WishTrait.Kind.LOUDNESS, -INF, 0.46),
	]
	return Wish.new("ANSELM_CLOCK", "anselm", wanted, 128).with_drawing(BloomShape.Id.CLOCK)


## Biology, chapter six: a flower with six petals, drawn from the middle.
static func _ada_petals() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.with_petals(6),
		WishTrait.in_colours([StarColours.Id.PINK], 0.4),
	]
	return Wish.new("ADA_PETALS", "ada", wanted, 124)


## The harbour lights change every five seconds. She wants it to open on the change.
static func _ines_lights() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.ranged(WishTrait.Kind.MOMENT, 4.8, 5.2),
		WishTrait.in_colours([StarColours.Id.WHITE], 0.5),
	]
	return Wish.new("INES_LIGHTS", "ines", wanted, 130)


## He has packed one side himself. The other side is for somebody else.
static func _rasmus_half() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.in_shape(BloomShape.Id.BALL),
		WishTrait.ranged(WishTrait.Kind.CONTRAST, 0.3),
		WishTrait.ranged(WishTrait.Kind.LOUDNESS, 0.3),
	]
	return Wish.new("RASMUS_HALF", "rasmus", wanted, 126).repairing(OldShells.apprentice_half())


## A herring. He says it is not for him. How big it was he shows with his hands, and that is how
## big it has to be.
static func _torvald_hook() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.in_shape(BloomShape.Id.FISH),
		WishTrait.in_colours([StarColours.Id.SILVER], 0.5),
		WishTrait.ranged(WishTrait.Kind.SIZE, 58.0, 66.0),
	]
	return Wish.new("TORVALD_HOOK", "torvald", wanted, 130)


## A nest under the harbour wall. The big one opens and then the little ones do.
static func _signe_eggs() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.ranged(WishTrait.Kind.OPENINGS, 5.0, 5.0),
		WishTrait.ranged(WishTrait.Kind.LOUDNESS, -INF, 0.6),
		WishTrait.ranged(WishTrait.Kind.LATER, 0.8),
	]
	return Wish.new("SIGNE_EGGS", "signe", wanted, 146)


## Seven of anything cannot be done by eye. She brings the disc and wants to be shown the hand.
static func _lene_seven() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.with_petals(7),
		WishTrait.ranged(WishTrait.Kind.SIZE, 70.0),
	]
	return Wish.new("LENE_SEVEN", "lene", wanted, 150)


## Edvin wants it high, Torvald wants it to reach the water. One shell, two brothers.
static func _edvin_both() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.ranged(WishTrait.Kind.HEIGHT, 145.0),
		WishTrait.ranged(WishTrait.Kind.LOWEST, 0.0, 12.0),
		WishTrait.ranged(WishTrait.Kind.DURATION, 4.0),
	]
	return Wish.new("EDVIN_BOTH", "edvin", wanted, 158).with_guest("torvald")


## The old signal of the light: one, a pause, and then the others.
static func _oda_signal() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.ranged(WishTrait.Kind.OPENINGS, 3.0, 3.0),
		WishTrait.ranged(WishTrait.Kind.LATER, 1.0),
		WishTrait.in_colours([StarColours.Id.WHITE], 0.5),
	]
	return Wish.new("ODA_SIGNAL", "oda", wanted, 152)


## The first shell you ever made for her flies again, and wants company.
static func _marta_first() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.ranged(WishTrait.Kind.WARMTH, 0.3),
		WishTrait.ranged(WishTrait.Kind.SURPRISE, 0.35),
	]
	return Wish.new("MARTA_FIRST", "marta", wanted, 140).meeting_own("MARTA_OVEN")


## An item for the agenda that nobody wants to read aloud: a question mark. She has drawn it from
## her side of the table.
static func _birgit_question() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.in_shape(BloomShape.Id.QUESTION),
		WishTrait.ranged(WishTrait.Kind.SIZE, 55.0),
	]
	var result: Wish = Wish.new("BIRGIT_QUESTION", "birgit", wanted, 142)
	return result.with_drawing(BloomShape.Id.QUESTION).twisted(BenchTwist.upside_down())


## The first twelve inch shell in twelve years. As wide as it goes and still polite.
static func _holm_twelve() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.ranged(WishTrait.Kind.SIZE, 120.0),
		WishTrait.ranged(WishTrait.Kind.LOUDNESS, -INF, 0.66),
		WishTrait.ranged(WishTrait.Kind.SOFTNESS, 0.55),
	]
	return Wish.new("HOLM_TWELVE", "holm", wanted, 240)
