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
		WishTrait.ranged(WishTrait.Kind.SYMMETRY, 0.65),
	]
	return Wish.new("CASIMIR_COPY", "casimir", wanted, 98).from_photo(OldShells.city_shell())


## A boy who cannot tell red from green can tell blue from yellow. And he likes to be dizzy.
static func _ada_jonas() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.in_shape(BloomShape.Id.SPIRAL),
		WishTrait.in_colours([StarColours.Id.BLUE, StarColours.Id.LEMON], 0.25),
	]
	return Wish.new("ADA_JONAS", "ada", wanted, 81)


## A drawing by a friend: a star that is not the same star at the end.
static func _rasmus_drawing() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.in_shape(BloomShape.Id.STAR),
		WishTrait.ranged(WishTrait.Kind.SURPRISE, 0.45),
		WishTrait.ranged(WishTrait.Kind.SIZE, 50.0),
	]
	return Wish.new("RASMUS_DRAWING", "rasmus", wanted, 77)


## The horn of the new ferry has frozen. Something has to scream until it thaws.
static func _ines_whistle() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.ranged(WishTrait.Kind.LOUDNESS, 0.75),
		WishTrait.ranged(WishTrait.Kind.DURATION, 2.0),
		WishTrait.in_colours([StarColours.Id.SILVER], 0.4),
	]
	return Wish.new("INES_WHISTLE", "ines", wanted, 79)


## The town has paid for one crate of blue and one of white. It should look like more.
static func _birgit_budget() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.ranged(WishTrait.Kind.SIZE, 75.0),
		WishTrait.in_colours([StarColours.Id.BLUE, StarColours.Id.WHITE], 0.33),
		WishTrait.in_shape(BloomShape.Id.BALL),
	]
	return Wish.new("BIRGIT_BUDGET", "birgit", wanted, 91).from_tin(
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
		WishTrait.ranged(WishTrait.Kind.WARMTH, 0.5),
		WishTrait.ranged(WishTrait.Kind.SOFTNESS, 0.45),
	]
	return Wish.new("MARTA_STAR", "marta", wanted, 72)


## It has not snowed yet and there is a plan. Pim throws one in whenever the hand lets go.
static func _twins_snow() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.in_colours([StarColours.Id.SILVER], 0.55),
		WishTrait.ranged(WishTrait.Kind.SOFTNESS, 0.6),
		WishTrait.ranged(WishTrait.Kind.LOUDNESS, -INF, 0.45),
	]
	return Wish.new("TWINS_SNOW", "twins", wanted, 73).twisted(
		BenchTwist.with_helper(BenchTwist.Helper.PIM)
	)


## The channel freezes. She wants to hear it break. Nothing is delivered across the ice, so all
## there is comes out of the locker of the ferry, and not all of that is cold.
static func _ines_ice() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.ranged(WishTrait.Kind.LOUDNESS, 0.55),
		WishTrait.ranged(WishTrait.Kind.WARMTH, -INF, -0.35),
		WishTrait.ranged(WishTrait.Kind.SIZE, 56.0),
	]
	return Wish.new("INES_ICE", "ines", wanted, 83).from_tin(OldShells.ferry_locker())


## Forty-seven shopping lists in a clock case. One light for each, and gently: laid by hand, as one
## puts down paper.
static func _anselm_lists() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.exactly(47),
		WishTrait.ranged(WishTrait.Kind.SOFTNESS, 0.7),
		WishTrait.ranged(WishTrait.Kind.LOUDNESS, -INF, 0.45),
	]
	return Wish.new("ANSELM_LISTS", "anselm", wanted, 84).twisted(BenchTwist.by_hand())


## A bloom inside a bloom, laid evenly, by a hand that does not shake.
static func _casimir_hand() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.in_shape(BloomShape.Id.DOUBLE),
		WishTrait.ranged(WishTrait.Kind.SYMMETRY, 0.65),
		WishTrait.ranged(WishTrait.Kind.CONTRAST, 0.35),
	]
	return Wish.new("CASIMIR_HAND", "casimir", wanted, 104)


## A letter. It stands on every delivery note and nobody has asked what for. The brass ran out
## before the leg was done, so the end of it is drawn by hand.
static func _rasmus_name() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.in_shape(BloomShape.Id.LETTER_R),
		WishTrait.ranged(WishTrait.Kind.LOUDNESS, -INF, 0.55),
		WishTrait.ranged(WishTrait.Kind.SIZE, 42.0),
	]
	return Wish.new("RASMUS_NAME", "rasmus", wanted, 82).twisted(
		BenchTwist.with_broken(Catalogue.Tool.LETTER_R)
	)


## Edvin wants it to last, Ines wants it to bang. They have been waiting for the ice together. She
## adds a scoop when nobody looks, and he does not want it past the pier.
static func _edvin_salt() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.ranged(WishTrait.Kind.DURATION, 3.5),
		WishTrait.ranged(WishTrait.Kind.LOUDNESS, 0.58),
		WishTrait.in_colours([StarColours.Id.WHITE], 0.33),
		WishTrait.ranged(WishTrait.Kind.SIZE, -INF, 42.0),
	]
	var result: Wish = Wish.new("EDVIN_SALT", "edvin", wanted, 90).with_guest("ines")
	return result.twisted(BenchTwist.with_helper(BenchTwist.Helper.INES))


## Seven kittens in the drawer with the invoices. Seven lights, no noise. The one that is angry came
## along, and it takes a star.
static func _signe_litter() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.exactly(7),
		WishTrait.ranged(WishTrait.Kind.LOUDNESS, -INF, 0.3),
		WishTrait.ranged(WishTrait.Kind.WARMTH, 0.3),
	]
	return Wish.new("SIGNE_LITTER", "signe", wanted, 78).twisted(
		BenchTwist.with_helper(BenchTwist.Helper.KITTEN)
	)


## A new mortar has to be tried with something heavy.
static func _holm_mortar() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.ranged(WishTrait.Kind.HEIGHT, 140.0),
		WishTrait.ranged(WishTrait.Kind.SIZE, 95.0),
		WishTrait.ranged(WishTrait.Kind.SYMMETRY, 0.55),
	]
	return Wish.new("HOLM_MORTAR", "holm", wanted, 136)


## It begins as one thing and is corrected before it is over.
static func _birgit_minutes() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.ranged(WishTrait.Kind.SURPRISE, 0.55),
		WishTrait.in_colours([StarColours.Id.SKY, StarColours.Id.INDIGO], 0.2),
		WishTrait.ranged(WishTrait.Kind.LOUDNESS, -INF, 0.55),
	]
	return Wish.new("BIRGIT_MINUTES", "birgit", wanted, 98)


## The last shell Ilse packed for a Midsummer that did not come. One half is hers and whole, the
## other was the mice's.
static func _marta_again() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.in_shape(BloomShape.Id.BALL),
		WishTrait.ranged(WishTrait.Kind.SOFTNESS, 0.74),
		WishTrait.in_colours([StarColours.Id.GOLD], 0.8),
		WishTrait.ranged(WishTrait.Kind.DURATION, 4.5),
	]
	return Wish.new("MARTA_AGAIN", "marta", wanted, 98).repairing(OldShells.last_willow())


## He sends up one of his own, slowly, and yours should be there when it opens.
static func _casimir_last() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.ranged(WishTrait.Kind.CONTRAST, 0.3),
		WishTrait.ranged(WishTrait.Kind.LOUDNESS, -INF, 0.65),
	]
	return Wish.new("CASIMIR_LAST", "casimir", wanted, 124).meeting(OldShells.slow_white())


## Few lights, far apart, for a long time. As when you are out there.
static func _edvin_snow() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.ranged(WishTrait.Kind.DENSITY, -INF, 0.35),
		WishTrait.ranged(WishTrait.Kind.DURATION, 4.6),
		WishTrait.ranged(WishTrait.Kind.WARMTH, -INF, -0.1),
	]
	return Wish.new("EDVIN_SNOW", "edvin", wanted, 91)


## The first evening the dogs may stay outside. Holm wants to see it from the wall as well. The dogs
## lie under the bench and say what they think of the powder.
static func _signe_lead() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.ranged(WishTrait.Kind.LOUDNESS, -INF, 0.46),
		WishTrait.ranged(WishTrait.Kind.SIZE, 80.0),
		WishTrait.ranged(WishTrait.Kind.SOFTNESS, 0.65),
	]
	var result: Wish = Wish.new("SIGNE_LEAD", "signe", wanted, 104).with_guest("holm")
	return result.twisted(BenchTwist.with_helper(BenchTwist.Helper.DOGS))


## The willow once more, in silver, because it is winter and she would have asked. The golden one of
## that autumn evening flies next to it: two on one bench.
static func _anselm_bench() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.in_colours([StarColours.Id.SILVER], 0.55),
		WishTrait.ranged(WishTrait.Kind.DURATION, 5.0),
		WishTrait.ranged(WishTrait.Kind.SOFTNESS, 0.8),
	]
	return Wish.new("ANSELM_BENCH", "anselm", wanted, 110).meeting_own("ANSELM_WILLOW")
