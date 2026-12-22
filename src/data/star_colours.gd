class_name StarColours
extends RefCounted
## The colours a star can burn in: twelve plain ones, five pastels and two deep ones. Order
## is part of the save format: append only.
##
## light: linear colour of the flame, used by the sky, the analyser and the lights.
## paint: colour of the unlit star on the bench. mark: pattern on the star and in the UI, so
## no colour is ever told apart by hue alone.

enum Id {
	RED,
	ORANGE,
	AMBER,
	GOLD,
	LEMON,
	GREEN,
	TEAL,
	BLUE,
	VIOLET,
	PINK,
	SILVER,
	WHITE,
	ROSE,
	PEACH,
	MINT,
	SKY,
	LILAC,
	CRIMSON,
	INDIGO,
}
enum Mark {
	DOT,
	BAR,
	CROSS,
	RING,
	STAR,
	TRIANGLE,
	WAVE,
	SQUARE,
	DIAMOND,
	HEART,
	HALF,
	PLAIN,
	TWO_DOTS,
	TWO_BARS,
	SLANTED_CROSS,
	THREE_DOTS,
	MOON,
	FULL_SQUARE,
	FULL_DOT,
}

const LIGHT: Array[Color] = [
	Color(1.0, 0.075, 0.035),
	Color(1.0, 0.24, 0.03),
	Color(1.0, 0.41, 0.075),
	Color(1.0, 0.56, 0.2),
	Color(1.0, 0.82, 0.14),
	Color(0.09, 1.0, 0.2),
	Color(0.045, 0.85, 0.66),
	Color(0.07, 0.21, 1.0),
	Color(0.42, 0.11, 1.0),
	Color(1.0, 0.16, 0.42),
	Color(0.72, 0.84, 1.0),
	Color(1.0, 0.95, 0.86),
	Color(1.0, 0.42, 0.52),
	Color(1.0, 0.55, 0.3),
	Color(0.4, 1.0, 0.6),
	Color(0.33, 0.62, 1.0),
	Color(0.7, 0.44, 1.0),
	Color(0.82, 0.015, 0.09),
	Color(0.15, 0.05, 0.92),
]

const PAINT: Array[Color] = [
	Color("a8352c"),
	Color("c8642a"),
	Color("c98a35"),
	Color("b79a52"),
	Color("cdbb4e"),
	Color("4f8a52"),
	Color("3b8581"),
	Color("3c5fa8"),
	Color("6d4f9c"),
	Color("bf6486"),
	Color("9fa8b0"),
	Color("ddd6c6"),
	Color("dba3ae"),
	Color("e0b08c"),
	Color("a3cfae"),
	Color("97bcd6"),
	Color("b3a0cf"),
	Color("6e1a2c"),
	Color("2f2c72"),
]

const KEYS: PackedStringArray = [
	"COLOUR_RED",
	"COLOUR_ORANGE",
	"COLOUR_AMBER",
	"COLOUR_GOLD",
	"COLOUR_LEMON",
	"COLOUR_GREEN",
	"COLOUR_TEAL",
	"COLOUR_BLUE",
	"COLOUR_VIOLET",
	"COLOUR_PINK",
	"COLOUR_SILVER",
	"COLOUR_WHITE",
	"COLOUR_ROSE",
	"COLOUR_PEACH",
	"COLOUR_MINT",
	"COLOUR_SKY",
	"COLOUR_LILAC",
	"COLOUR_CRIMSON",
	"COLOUR_INDIGO",
]

## How warm a colour feels, -1 cold to 1 warm. Used by the analyser.
const WARMTH: PackedFloat32Array = [
	0.9,
	1.0,
	1.0,
	0.85,
	0.6,
	-0.45,
	-0.8,
	-1.0,
	-0.55,
	0.45,
	-0.5,
	0.1,
	0.5,
	0.9,
	-0.4,
	-0.8,
	-0.4,
	0.7,
	-0.85,
]

const COUNT: int = 19

## Who asks for blue is happy with a pale or a deep blue as well.
const RELATIVES: Dictionary[int, Array] = {
	Id.RED: [Id.CRIMSON],
	Id.ORANGE: [Id.PEACH],
	Id.GREEN: [Id.MINT],
	Id.BLUE: [Id.SKY, Id.INDIGO],
	Id.VIOLET: [Id.LILAC],
	Id.PINK: [Id.ROSE],
}


static func light(id: int) -> Color:
	return LIGHT[id]


## Share of a colour and its paler and deeper relatives in a palette.
static func share(palette: PackedFloat32Array, id: int) -> float:
	var result: float = palette[id]
	for relative: int in RELATIVES.get(id, []):
		result += palette[relative]
	return result


static func mark(id: int) -> Mark:
	return id as Mark
