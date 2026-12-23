class_name WishesSummer
extends RefCounted
## Commissions of season four, weeks ten to twelve. What they are about: docs/story.md.

static var _makers: Dictionary[String, Callable] = {
	"ANSELM_K": _anselm_k,
	"LENE_TREMBLE": _lene_tremble,
	"TWINS_FAST": _twins_fast,
	"ADA_CLASS": _ada_class,
	"HOLM_CHAIRS": _holm_chairs,
	"INES_BELLS": _ines_bells,
	"RASMUS_LONG": _rasmus_long,
	"CASIMIR_THOUSAND": _casimir_thousand,
	"MARTA_ALL": _marta_all,
	"SIGNE_DOOR": _signe_door,
	"TORVALD_SUN": _torvald_sun,
	"BIRGIT_CROWN": _birgit_crown,
	"ODA_LAMP": _oda_lamp,
	"TWINS_SAME": _twins_same,
	"CASIMIR_LENE": _casimir_lene,
	"ADA_RAINBOW": _ada_rainbow,
	"EDVIN_COMPASS": _edvin_compass,
	"RASMUS_OWN": _rasmus_own,
	"ANSELM_MINUTE": _anselm_minute,
	"ANSELM_LOUD": _anselm_loud,
}


static func ids() -> PackedStringArray:
	return PackedStringArray(_makers.keys())


static func find(id: String) -> Wish:
	return _makers[id].call()


## A letter in her handwriting, for the bench. He has not told anybody what it stands for. The
## lamp is out, and he holds his own over the hand.
static func _anselm_k() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.in_shape(BloomShape.Id.LETTER_K),
		WishTrait.in_colours([StarColours.Id.GOLD], 0.5),
		WishTrait.ranged(WishTrait.Kind.LOUDNESS, -INF, 0.46),
	]
	var result: Wish = Wish.new("ANSELM_K", "anselm", wanted, 150)
	return result.with_drawing(BloomShape.Id.LETTER_K).twisted(BenchTwist.in_the_dark())


## Every shell of her father's factory is perfect. She wants one that is not.
static func _lene_tremble() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.ranged(WishTrait.Kind.SYMMETRY, -INF, 0.45),
		WishTrait.ranged(WishTrait.Kind.SIZE, 65.0),
		WishTrait.ranged(WishTrait.Kind.CONTRAST, 0.25),
	]
	return Wish.new("LENE_TREMBLE", "lene", wanted, 150)


## Tove has built a shell. Pim needs one that opens first, and higher.
static func _twins_fast() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.ranged(WishTrait.Kind.MOMENT, -INF, 3.4),
		WishTrait.ranged(WishTrait.Kind.HEIGHT, 101.0),
		WishTrait.ranged(WishTrait.Kind.LOUDNESS, 0.4),
	]
	return Wish.new("TWINS_FAST", "twins", wanted, 146).racing(OldShells.toves_shell())


## The class photograph: twenty-four in a ring and one in the middle, who is new.
static func _ada_class() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.exactly(25),
		WishTrait.in_shape(BloomShape.Id.RING),
	]
	return Wish.new("ADA_CLASS", "ada", wanted, 138)


## Ninety-nine chairs for the harbour. One light for each, and he will count. He has set up the
## first rows himself.
static func _holm_chairs() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.exactly(99),
		WishTrait.ranged(WishTrait.Kind.WARMTH, 0.4),
	]
	return Wish.new("HOLM_CHAIRS", "holm", wanted, 144).repairing(OldShells.first_rows())


## Eight bells: the end of the watch. The old boat gets a proper one.
static func _ines_bells() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.ranged(WishTrait.Kind.OPENINGS, 8.0, 8.0),
		WishTrait.ranged(WishTrait.Kind.SIZE, 85.0),
	]
	return Wish.new("INES_BELLS", "ines", wanted, 230)


## He wants to know how long one can wait for something.
static func _rasmus_long() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.ranged(WishTrait.Kind.MOMENT, 7.2),
		WishTrait.ranged(WishTrait.Kind.SOFTNESS, 0.55),
		WishTrait.ranged(WishTrait.Kind.SIZE, 70.0),
	]
	return Wish.new("RASMUS_LONG", "rasmus", wanted, 168)


## By the thousand, he used to say. Now a thousand by hand, in one; he lets nine hundred pass.
static func _casimir_thousand() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.ranged(WishTrait.Kind.COUNT, 900.0),
		WishTrait.ranged(WishTrait.Kind.SYMMETRY, 0.65),
	]
	return Wish.new("CASIMIR_THOUSAND", "casimir", wanted, 260).twisted(
		BenchTwist.with_small_cup(0.5)
	)


## What is left in the drawers of the bakery. All of it goes in, nothing goes back. Four hands lay
## it: whatever is taken, Marta adds the next one from the biggest heap.
static func _marta_all() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.ranged(WishTrait.Kind.COUNT, 208.0),
		WishTrait.in_shape(BloomShape.Id.BALL),
		WishTrait.ranged(WishTrait.Kind.SIZE, 60.0),
	]
	var result: Wish = Wish.new("MARTA_ALL", "marta", wanted, 150)
	return result.from_tin(OldShells.bakery_drawer()).twisted(
		BenchTwist.with_helper(BenchTwist.Helper.MARTA)
	)


## Exactly as loud as a door. The town should know what it is agreeing to.
static func _signe_door() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.ranged(WishTrait.Kind.LOUDNESS, 0.5, 0.56),
		WishTrait.ranged(WishTrait.Kind.DURATION, 4.0),
		WishTrait.ranged(WishTrait.Kind.SOFTNESS, 0.45),
	]
	return Wish.new("SIGNE_DOOR", "signe", wanted, 156)


## The sun going down, all the way into the water, for people who go to bed early. He has cut the
## fuse himself while he talked, and too short.
static func _torvald_sun() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.turning(StarColours.Id.AMBER, StarColours.Id.INDIGO, 0.4),
		WishTrait.ranged(WishTrait.Kind.LOWEST, -12.0, 10.0),
	]
	return Wish.new("TORVALD_SUN", "torvald", wanted, 154).twisted(BenchTwist.with_fuse(0.04))


## The mayor's chain is at the cleaner's. A crown will do, for one evening, with the five stones
## that Marta found in the soup.
static func _birgit_crown() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.in_shape(BloomShape.Id.CROWN),
		WishTrait.in_colours([StarColours.Id.GOLD], 0.5),
		WishTrait.ranged(WishTrait.Kind.SIZE, 55.0),
	]
	return Wish.new("BIRGIT_CROWN", "birgit", wanted, 160).twisted(
		BenchTwist.with_stones(OldShells.stones_of_the_chain())
	)


## One light. High up, for as long as it can.
static func _oda_lamp() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.exactly(1),
		WishTrait.ranged(WishTrait.Kind.HEIGHT, 110.0),
		WishTrait.ranged(WishTrait.Kind.DURATION, 5.0),
	]
	return Wish.new("ODA_LAMP", "oda", wanted, 150)


## Their first finish line once more, made again from a photograph, but so that nobody jumps.
static func _twins_same() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.ranged(WishTrait.Kind.LOUDNESS, -INF, 0.45),
	]
	return Wish.new("TWINS_SAME", "twins", wanted, 148).remaking("TWINS_RACE")


## Father and daughter want one shell. He wants it even, she wants to see what is inside.
static func _casimir_lene() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.ranged(WishTrait.Kind.OPENINGS, 6.0),
		WishTrait.ranged(WishTrait.Kind.SYMMETRY, 0.65),
		WishTrait.ranged(WishTrait.Kind.CONTRAST, 0.25),
	]
	return Wish.new("CASIMIR_LENE", "casimir", wanted, 236).with_guest("lene")


## The last lesson before the holidays is about light, and everything has to be in it.
static func _ada_rainbow() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.in_colours([StarColours.Id.RED, StarColours.Id.BLUE], 0.2),
		WishTrait.ranged(WishTrait.Kind.SURPRISE, 0.55),
		WishTrait.in_shape(BloomShape.Id.BALL),
	]
	return Wish.new("ADA_RAINBOW", "ada", wanted, 152)


## Four points, so that both of them find the harbour with their backs to it. The wheel lost its
## four on the new boat.
static func _edvin_compass() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.with_petals(4),
		WishTrait.ranged(WishTrait.Kind.HEIGHT, 110.0),
		WishTrait.ranged(WishTrait.Kind.SOFTNESS, 0.45),
	]
	return Wish.new("EDVIN_COMPASS", "edvin", wanted, 158).twisted(BenchTwist.without_fold(4))


## His first shell is ready and he does not want it to go up alone.
static func _rasmus_own() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.in_colours([StarColours.Id.GREEN], 0.4),
		WishTrait.ranged(WishTrait.Kind.LOUDNESS, -INF, 0.65),
	]
	return Wish.new("RASMUS_OWN", "rasmus", wanted, 150).meeting(OldShells.first_shell())


## The first minute. Large, golden, and one should be able to hear the water. It is wrapped in ten
## of the lists.
static func _anselm_minute() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.ranged(WishTrait.Kind.LOUDNESS, -INF, 0.35),
		WishTrait.ranged(WishTrait.Kind.SIZE, 60.0),
		WishTrait.in_colours([StarColours.Id.GOLD], 0.5),
		WishTrait.ranged(WishTrait.Kind.DURATION, 5.0),
	]
	return Wish.new("ANSELM_MINUTE", "anselm", wanted, 190).twisted(BenchTwist.with_own_paper())


## And after it as loud as it goes, because she would have been furious to be the reason.
static func _anselm_loud() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.ranged(WishTrait.Kind.LOUDNESS, 0.92),
		WishTrait.ranged(WishTrait.Kind.OPENINGS, 7.0),
		WishTrait.ranged(WishTrait.Kind.SIZE, 110.0),
	]
	return Wish.new("ANSELM_LOUD", "anselm", wanted, 260)
