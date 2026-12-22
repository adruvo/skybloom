class_name WishesWinter
extends RefCounted
## Commissions of season two, weeks four to six. What they are about: docs/story.md.

static var _makers: Dictionary[String, Callable] = {
	"CASIMIR_COPY": _casimir_copy,
	"ADA_JONAS": _ada_jonas,
	"RASMUS_DRAWING": _rasmus_drawing,
	"INES_WHISTLE": _ines_whistle,
	"BIRGIT_BUDGET": _birgit_budget,
	"MARTA_STAR": _marta_star,
	"TWINS_SNOW": _twins_snow,
	"INES_ICE": _ines_ice,
	"ANSELM_LISTS": _anselm_lists,
	"CASIMIR_HAND": _casimir_hand,
	"RASMUS_NAME": _rasmus_name,
	"EDVIN_SALT": _edvin_salt,
	"SIGNE_LITTER": _signe_litter,
	"HOLM_MORTAR": _holm_mortar,
	"BIRGIT_MINUTES": _birgit_minutes,
	"MARTA_AGAIN": _marta_again,
	"CASIMIR_LAST": _casimir_last,
	"EDVIN_SNOW": _edvin_snow,
	"SIGNE_LEAD": _signe_lead,
	"ANSELM_BENCH": _anselm_bench,
}


static func ids() -> PackedStringArray:
	return PackedStringArray(_makers.keys())


static func find(id: String) -> Wish:
	return _makers[id].call()


## He shows a shell of his own once and wants to know who can make it again.
static func _casimir_copy() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.ranged(WishTrait.Kind.SYMMETRY, 0.7),
	]
	return Wish.new("CASIMIR_COPY", "casimir", wanted, 150).from_photo(OldShells.city_shell())


## A boy who cannot tell red from green can tell blue from yellow. And he likes to be dizzy.
static func _ada_jonas() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.in_shape(BloomShape.Id.SPIRAL),
		WishTrait.in_colours([StarColours.Id.BLUE, StarColours.Id.LEMON], 0.25),
	]
	return Wish.new("ADA_JONAS", "ada", wanted, 124)


## A drawing by a friend: a star that is not the same star at the end.
static func _rasmus_drawing() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.in_shape(BloomShape.Id.STAR),
		WishTrait.ranged(WishTrait.Kind.SURPRISE, 0.5),
		WishTrait.ranged(WishTrait.Kind.SIZE, 55.0),
	]
	return Wish.new("RASMUS_DRAWING", "rasmus", wanted, 118)


## The horn of the new ferry has frozen. Something has to scream until it thaws.
static func _ines_whistle() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.ranged(WishTrait.Kind.LOUDNESS, 0.8),
		WishTrait.ranged(WishTrait.Kind.DURATION, 2.2),
		WishTrait.in_colours([StarColours.Id.SILVER], 0.4),
	]
	return Wish.new("INES_WHISTLE", "ines", wanted, 122)


## The town has paid for one crate of blue and one of white. It should look like more.
static func _birgit_budget() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.ranged(WishTrait.Kind.SIZE, 80.0),
		WishTrait.in_colours([StarColours.Id.BLUE, StarColours.Id.WHITE], 0.3),
		WishTrait.in_shape(BloomShape.Id.BALL),
	]
	return Wish.new("BIRGIT_BUDGET", "birgit", wanted, 140).from_tin(
		OldShells.tin(
			Casings.Id.SIX,
			{
				OldShells.star(StarFamilies.Id.PEONY, StarColours.Id.BLUE): 60,
				OldShells.star(StarFamilies.Id.PEONY, StarColours.Id.WHITE): 60
			}
		)
	)


## Gingerbread. The cutter is a star and the kitchen is warm.
static func _marta_star() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.in_shape(BloomShape.Id.STAR),
		WishTrait.ranged(WishTrait.Kind.WARMTH, 0.6),
		WishTrait.ranged(WishTrait.Kind.SOFTNESS, 0.5),
	]
	return Wish.new("MARTA_STAR", "marta", wanted, 110)


## It has not snowed yet and there is a plan.
static func _twins_snow() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.in_colours([StarColours.Id.SILVER], 0.6),
		WishTrait.ranged(WishTrait.Kind.SOFTNESS, 0.65),
		WishTrait.ranged(WishTrait.Kind.LOUDNESS, -INF, 0.4),
	]
	return Wish.new("TWINS_SNOW", "twins", wanted, 112)


## The channel freezes. She wants to hear it break.
static func _ines_ice() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.ranged(WishTrait.Kind.LOUDNESS, 0.6),
		WishTrait.ranged(WishTrait.Kind.WARMTH, -INF, -0.45),
		WishTrait.ranged(WishTrait.Kind.SIZE, 60.0),
	]
	return Wish.new("INES_ICE", "ines", wanted, 128)


## Forty-seven shopping lists in a clock case. One light for each, and gently.
static func _anselm_lists() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.exactly(47),
		WishTrait.ranged(WishTrait.Kind.SOFTNESS, 0.75),
		WishTrait.ranged(WishTrait.Kind.LOUDNESS, -INF, 0.4),
	]
	return Wish.new("ANSELM_LISTS", "anselm", wanted, 130)


## A bloom inside a bloom, laid evenly, by a hand that does not shake.
static func _casimir_hand() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.in_shape(BloomShape.Id.DOUBLE),
		WishTrait.ranged(WishTrait.Kind.SYMMETRY, 0.7),
		WishTrait.ranged(WishTrait.Kind.CONTRAST, 0.4),
	]
	return Wish.new("CASIMIR_HAND", "casimir", wanted, 160)


## A letter. It stands on every delivery note and nobody has asked what for.
static func _rasmus_name() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.in_shape(BloomShape.Id.LETTER_R),
		WishTrait.ranged(WishTrait.Kind.LOUDNESS, -INF, 0.5),
		WishTrait.ranged(WishTrait.Kind.SIZE, 45.0),
	]
	return Wish.new("RASMUS_NAME", "rasmus", wanted, 126)


## Edvin wants it to last, Ines wants it to bang. They have been waiting for the ice together.
static func _edvin_salt() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.ranged(WishTrait.Kind.DURATION, 4.2),
		WishTrait.ranged(WishTrait.Kind.LOUDNESS, 0.5),
		WishTrait.in_colours([StarColours.Id.WHITE], 0.3),
	]
	return Wish.new("EDVIN_SALT", "edvin", wanted, 138).with_guest("ines")


## Seven kittens in the drawer with the invoices. Seven lights, no noise.
static func _signe_litter() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.exactly(7),
		WishTrait.ranged(WishTrait.Kind.LOUDNESS, -INF, 0.25),
		WishTrait.ranged(WishTrait.Kind.WARMTH, 0.4),
	]
	return Wish.new("SIGNE_LITTER", "signe", wanted, 120)


## A new mortar has to be tried with something heavy.
static func _holm_mortar() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.ranged(WishTrait.Kind.HEIGHT, 140.0),
		WishTrait.ranged(WishTrait.Kind.SIZE, 100.0),
		WishTrait.ranged(WishTrait.Kind.SYMMETRY, 0.6),
	]
	return Wish.new("HOLM_MORTAR", "holm", wanted, 210)


## It begins as one thing and is corrected before it is over.
static func _birgit_minutes() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.ranged(WishTrait.Kind.SURPRISE, 0.6),
		WishTrait.in_colours([StarColours.Id.SKY, StarColours.Id.INDIGO], 0.2),
		WishTrait.ranged(WishTrait.Kind.LOUDNESS, -INF, 0.5),
	]
	return Wish.new("BIRGIT_MINUTES", "birgit", wanted, 150)


## The last shell Ilse packed for a Midsummer that did not come. Half of it is mice.
static func _marta_again() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.ranged(WishTrait.Kind.SOFTNESS, 0.8),
		WishTrait.in_colours([StarColours.Id.GOLD], 0.5),
		WishTrait.ranged(WishTrait.Kind.DURATION, 4.6),
	]
	return Wish.new("MARTA_AGAIN", "marta", wanted, 150).repairing(OldShells.last_willow())


## He sends up one of his own, slowly, and yours should be there when it opens.
static func _casimir_last() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.ranged(WishTrait.Kind.CONTRAST, 0.35),
		WishTrait.ranged(WishTrait.Kind.LOUDNESS, -INF, 0.6),
	]
	return Wish.new("CASIMIR_LAST", "casimir", wanted, 190).meeting(OldShells.slow_white())


## Few lights, far apart, for a long time. As when you are out there.
static func _edvin_snow() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.ranged(WishTrait.Kind.DENSITY, -INF, 0.3),
		WishTrait.ranged(WishTrait.Kind.DURATION, 4.8),
		WishTrait.ranged(WishTrait.Kind.WARMTH, -INF, -0.2),
	]
	return Wish.new("EDVIN_SNOW", "edvin", wanted, 140)


## The first evening the dogs may stay outside. Holm wants to see it from the wall as well.
static func _signe_lead() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.ranged(WishTrait.Kind.LOUDNESS, -INF, 0.42),
		WishTrait.ranged(WishTrait.Kind.SIZE, 80.0),
		WishTrait.ranged(WishTrait.Kind.SOFTNESS, 0.7),
	]
	return Wish.new("SIGNE_LEAD", "signe", wanted, 160).with_guest("holm")


## The willow once more, in silver, because it is winter and she would have asked.
static func _anselm_bench() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.in_colours([StarColours.Id.SILVER], 0.6),
		WishTrait.ranged(WishTrait.Kind.DURATION, 5.0),
		WishTrait.ranged(WishTrait.Kind.SOFTNESS, 0.85),
		WishTrait.ranged(WishTrait.Kind.LOUDNESS, -INF, 0.4),
	]
	return Wish.new("ANSELM_BENCH", "anselm", wanted, 170)
