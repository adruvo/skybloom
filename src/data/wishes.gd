class_name Wishes
extends RefCounted
## Every commission of the game: what each customer hopes to see. The words are in
## locale/story.csv. A bot proves that each one can be met with the parts of its evening.

const IDS: PackedStringArray = [
	"MARTA_OVEN", "TWINS_RACE", "EDVIN_HARBOUR", "ADA_SCHOOL", "ANSELM_WILLOW", "INES_FERRY"
]


static func find(id: String) -> Wish:
	match id:
		"MARTA_OVEN":
			return _marta()
		"TWINS_RACE":
			return _twins()
		"EDVIN_HARBOUR":
			return _edvin()
		"ADA_SCHOOL":
			return _ada()
		"ANSELM_WILLOW":
			return _anselm()
	return _ines()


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
	return Wish.new("TWINS_RACE", "twins", wanted, 50)


## The fisherman wants the boats to see it from the far bank: white, big, lasting.
static func _edvin() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.in_colours([StarColours.Id.WHITE], 0.6),
		WishTrait.ranged(WishTrait.Kind.SIZE, 62.0),
		WishTrait.ranged(WishTrait.Kind.DENSITY, 0.55),
	]
	return Wish.new("EDVIN_HARBOUR", "edvin", wanted, 72)


## The teacher's class drew a heart for the caretaker who retires.
static func _ada() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.in_shape(BloomShape.Id.HEART),
		WishTrait.in_colours([StarColours.Id.PINK], 0.6),
		WishTrait.ranged(WishTrait.Kind.SYMMETRY, 0.62),
	]
	return Wish.new("ADA_SCHOOL", "ada", wanted, 68)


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
