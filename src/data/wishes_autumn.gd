class_name WishesAutumn
extends RefCounted
## Commissions of season one, weeks one to three. What they are about: docs/story.md.

static var _makers: Dictionary[String, Callable] = {
	"MARTA_OVEN": _marta,
	"TWINS_RACE": _twins,
	"EDVIN_HARBOUR": _edvin,
	"ADA_SCHOOL": _ada,
	"ANSELM_WILLOW": _anselm,
	"INES_FERRY": _ines,
	"SIGNE_SHELTER": _signe_shelter,
	"HOLM_NINE": _holm_nine,
	"RASMUS_CRATE": _rasmus_crate,
	"TWINS_QUARREL": _twins_quarrel,
	"BIRGIT_AGENDA": _birgit_agenda,
	"MARTA_SHOP": _marta_shop,
	"HOLM_WALL": _holm_wall,
	"EDVIN_FLARE": _edvin_flare,
	"INES_BEHIND": _ines_behind,
	"TWINS_TWO": _twins_two,
	"ADA_LEAVES": _ada_leaves,
	"ANSELM_PHOTO": _anselm_photo,
	"MARTA_SOUP": _marta_soup,
	"SIGNE_GEESE": _signe_geese,
}


static func ids() -> PackedStringArray:
	return PackedStringArray(_makers.keys())


static func find(id: String) -> Wish:
	return _makers[id].call()


## The baker opens again after the fire: warm as an oven, round as a loaf, and quiet,
## because she starts work at three in the morning.
static func _marta() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.ranged(WishTrait.Kind.WARMTH, 0.6),
		WishTrait.in_shape(BloomShape.Id.BALL),
		WishTrait.ranged(WishTrait.Kind.LOUDNESS, -INF, 0.42),
	]
	return Wish.new("MARTA_OVEN", "marta", wanted, 46)


## The twins want a finish line for their boat race: a ring, in green, that snaps.
static func _twins() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.in_shape(BloomShape.Id.RING),
		WishTrait.in_colours([StarColours.Id.GREEN], 0.35),
		WishTrait.ranged(WishTrait.Kind.LOUDNESS, 0.5),
	]
	return Wish.new("TWINS_RACE", "twins", wanted, 58)


## The fisherman wants the boats to see it from the far bank: white, big, lasting.
static func _edvin() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.in_colours([StarColours.Id.WHITE], 0.6),
		WishTrait.ranged(WishTrait.Kind.SIZE, 62.0),
		WishTrait.ranged(WishTrait.Kind.DENSITY, 0.55),
	]
	return Wish.new("EDVIN_HARBOUR", "edvin", wanted, 84)


## The teacher's class drew a heart for the caretaker who retires.
static func _ada() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.in_shape(BloomShape.Id.HEART),
		WishTrait.in_colours([StarColours.Id.PINK], 0.6),
		WishTrait.ranged(WishTrait.Kind.SYMMETRY, 0.62),
	]
	return Wish.new("ADA_SCHOOL", "ada", wanted, 76)


## The widower remembers a willow over the water and a long goodbye.
static func _anselm() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.ranged(WishTrait.Kind.SOFTNESS, 0.8),
		WishTrait.ranged(WishTrait.Kind.DURATION, 4.4),
		WishTrait.in_colours([StarColours.Id.GOLD], 0.5),
		WishTrait.ranged(WishTrait.Kind.LOUDNESS, -INF, 0.42),
	]
	return Wish.new("ANSELM_WILLOW", "anselm", wanted, 84)


## The ferry captain retires her old boat for a new one: one thing that becomes another.
static func _ines() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.ranged(WishTrait.Kind.SURPRISE, 0.6),
		WishTrait.ranged(WishTrait.Kind.CONTRAST, 0.45),
		WishTrait.ranged(WishTrait.Kind.SIZE, 60.0),
	]
	return Wish.new("INES_FERRY", "ines", wanted, 88)


## Thirty-one animals under one bed: nothing that bangs, and still worth looking up for.
static func _signe_shelter() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.ranged(WishTrait.Kind.LOUDNESS, -INF, 0.22),
		WishTrait.ranged(WishTrait.Kind.DURATION, 3.6),
		WishTrait.ranged(WishTrait.Kind.SOFTNESS, 0.75),
	]
	return Wish.new("SIGNE_SHELTER", "signe", wanted, 78)


## Nine days retired. Nine lights, evenly spaced; he will count them.
static func _holm_nine() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.exactly(9),
		WishTrait.ranged(WishTrait.Kind.SYMMETRY, 0.7),
		WishTrait.ranged(WishTrait.Kind.LOUDNESS, -INF, 0.5),
	]
	return Wish.new("HOLM_NINE", "holm", wanted, 64)


## Two bags the chandlery cannot sell. Nothing else goes in, and they should not look alike.
static func _rasmus_crate() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.ranged(WishTrait.Kind.CONTRAST, 0.5),
		WishTrait.ranged(WishTrait.Kind.LOUDNESS, 0.5),
	]
	return Wish.new("RASMUS_CRATE", "rasmus", wanted, 70).from_tin(
		OldShells.tin(
			Casings.Id.FOUR,
			{
				OldShells.star(StarFamilies.Id.CRACKLE, StarColours.Id.LEMON): 50,
				OldShells.star(StarFamilies.Id.CHRYSANTHEMUM, StarColours.Id.VIOLET): 80
			}
		)
	)


## Pim wants it loud, Tove wants it soft. There is one shell.
static func _twins_quarrel() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.ranged(WishTrait.Kind.LOUDNESS, 0.45),
		WishTrait.ranged(WishTrait.Kind.SOFTNESS, 0.36),
		WishTrait.in_colours([StarColours.Id.RED, StarColours.Id.GREEN], 0.22),
	]
	return Wish.new("TWINS_QUARREL", "twins", wanted, 82)


## The colours of the town, large enough for the council, short enough for the agenda.
static func _birgit_agenda() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.in_colours([StarColours.Id.BLUE, StarColours.Id.WHITE], 0.3),
		WishTrait.ranged(WishTrait.Kind.SIZE, 62.0),
		WishTrait.ranged(WishTrait.Kind.DURATION, -INF, 3.4),
	]
	return Wish.new("BIRGIT_AGENDA", "birgit", wanted, 96)


## A shell from Ilse's shelf that lost half its stars. What is left in it stays.
static func _marta_shop() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.in_shape(BloomShape.Id.BALL),
		WishTrait.ranged(WishTrait.Kind.WARMTH, 0.6),
		WishTrait.ranged(WishTrait.Kind.DENSITY, 0.6),
	]
	return Wish.new("MARTA_SHOP", "marta", wanted, 84).repairing(OldShells.torn_loaf())


## Thirty years of harbour wall: long, silver, and it must not fall over at once.
static func _holm_wall() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.in_colours([StarColours.Id.SILVER], 0.5),
		WishTrait.ranged(WishTrait.Kind.DURATION, 4.2),
		WishTrait.ranged(WishTrait.Kind.SIZE, 60.0),
	]
	return Wish.new("HOLM_WALL", "holm", wanted, 98)


## For a boat behind the headland: high above the rock, red, and wide.
static func _edvin_flare() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.ranged(WishTrait.Kind.HEIGHT, 108.0),
		WishTrait.in_colours([StarColours.Id.RED], 0.6),
		WishTrait.ranged(WishTrait.Kind.SIZE, 70.0),
	]
	return Wish.new("EDVIN_FLARE", "edvin", wanted, 112)


## The first letter of the old ferry, for those who stand behind it.
static func _ines_behind() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.from_behind(BloomShape.Id.LETTER_G),
		WishTrait.ranged(WishTrait.Kind.SIZE, 50.0),
		WishTrait.ranged(WishTrait.Kind.LOUDNESS, -INF, 0.55),
	]
	return Wish.new("INES_BEHIND", "ines", wanted, 104)


## One boat inside the other, because there are two now.
static func _twins_two() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.in_shape(BloomShape.Id.DOUBLE),
		WishTrait.in_colours([StarColours.Id.GREEN, StarColours.Id.ORANGE], 0.25),
		WishTrait.ranged(WishTrait.Kind.SIZE, 45.0),
	]
	return Wish.new("TWINS_TWO", "twins", wanted, 98)


## The third class has pressed two hundred leaves. This one falls by itself.
static func _ada_leaves() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.in_colours([StarColours.Id.ORANGE, StarColours.Id.LEMON], 0.25),
		WishTrait.ranged(WishTrait.Kind.DURATION, 5.0),
		WishTrait.ranged(WishTrait.Kind.SOFTNESS, 0.8),
	]
	return Wish.new("ADA_LEAVES", "ada", wanted, 110)


## A photograph gone brown. What colour it was he does not remember; the picture shows the rest.
static func _anselm_photo() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.ranged(WishTrait.Kind.LOUDNESS, -INF, 0.4),
	]
	return Wish.new("ANSELM_PHOTO", "anselm", wanted, 116).from_photo(OldShells.photograph())


## Embers under a pot, for people who come in from the cold.
static func _marta_soup() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.ranged(WishTrait.Kind.WARMTH, 0.7),
		WishTrait.ranged(WishTrait.Kind.DURATION, 3.8),
		WishTrait.ranged(WishTrait.Kind.SIZE, -INF, 48.0),
	]
	return Wish.new("MARTA_SOUP", "marta", wanted, 90)


## Forty geese cross at a hundred metres. Stay under them and do not shout.
static func _signe_geese() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.ranged(WishTrait.Kind.HEIGHT, -INF, 66.0),
		WishTrait.ranged(WishTrait.Kind.LOUDNESS, -INF, 0.3),
		WishTrait.ranged(WishTrait.Kind.DENSITY, 0.5),
	]
	return Wish.new("SIGNE_GEESE", "signe", wanted, 104)
