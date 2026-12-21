class_name StarColours
extends RefCounted
## The twelve colours a star can burn in. Order is part of the save format: append only.
##
## light: linear colour of the flame, used by the sky, the analyser and the lights.
## paint: colour of the unlit star on the bench. mark: pattern on the star and in the UI, so
## no colour is ever told apart by hue alone.

enum Id { RED, ORANGE, AMBER, GOLD, LEMON, GREEN, TEAL, BLUE, VIOLET, PINK, SILVER, WHITE }
enum Mark { DOT, BAR, CROSS, RING, STAR, TRIANGLE, WAVE, SQUARE, DIAMOND, HEART, HALF, PLAIN }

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
]

## How warm a colour feels, -1 cold to 1 warm. Used by the analyser.
const WARMTH: PackedFloat32Array = [
	0.9, 1.0, 1.0, 0.85, 0.6, -0.45, -0.8, -1.0, -0.55, 0.45, -0.5, 0.1
]

const COUNT: int = 12


static func light(id: int) -> Color:
	return LIGHT[id]


static func mark(id: int) -> Mark:
	return id as Mark
