class_name Figures
extends RefCounted
## Figures drawn with a pen: strokes in the unit circle, x right, z down the picture. A pen
## lifts between two strokes. Letters, signs and the moulds and drawings that show them.

const STROKES: Dictionary[int, Array] = {
	BloomShape.Id.LETTER_G:
	[
		[
			Vector2(0.62, -0.58),
			Vector2(0.3, -0.82),
			Vector2(-0.12, -0.84),
			Vector2(-0.5, -0.6),
			Vector2(-0.68, -0.2),
			Vector2(-0.68, 0.24),
			Vector2(-0.48, 0.62),
			Vector2(-0.1, 0.84),
			Vector2(0.32, 0.8),
			Vector2(0.64, 0.52),
			Vector2(0.66, 0.08),
			Vector2(0.18, 0.08),
		],
	],
	BloomShape.Id.LETTER_R:
	[
		[
			Vector2(-0.54, 0.84),
			Vector2(-0.54, -0.84),
			Vector2(0.16, -0.84),
			Vector2(0.5, -0.64),
			Vector2(0.54, -0.36),
			Vector2(0.36, -0.08),
			Vector2(0.0, 0.0),
			Vector2(-0.4, 0.0),
		],
		[Vector2(0.12, 0.12), Vector2(0.56, 0.84)],
	],
	# Five minutes to twelve would be sad. It says ten past ten, like every clock in a shop.
	BloomShape.Id.CLOCK:
	[
		[
			Vector2(0.0, -0.96),
			Vector2(0.48, -0.83),
			Vector2(0.83, -0.48),
			Vector2(0.96, 0.0),
			Vector2(0.83, 0.48),
			Vector2(0.48, 0.83),
			Vector2(0.0, 0.96),
			Vector2(-0.48, 0.83),
			Vector2(-0.83, 0.48),
			Vector2(-0.96, 0.0),
			Vector2(-0.83, -0.48),
			Vector2(-0.48, -0.83),
			Vector2(0.0, -0.96),
		],
		[Vector2(-0.4, -0.26), Vector2(0.0, 0.0), Vector2(0.52, -0.34)],
	],
	BloomShape.Id.FISH:
	[
		[
			Vector2(0.94, -0.42),
			Vector2(0.5, 0.0),
			Vector2(0.14, 0.3),
			Vector2(-0.3, 0.42),
			Vector2(-0.68, 0.28),
			Vector2(-0.94, 0.0),
			Vector2(-0.68, -0.28),
			Vector2(-0.3, -0.42),
			Vector2(0.14, -0.3),
			Vector2(0.5, 0.0),
			Vector2(0.94, 0.42),
			Vector2(0.94, -0.42),
		],
	],
	BloomShape.Id.QUESTION:
	[
		[
			Vector2(-0.5, -0.46),
			Vector2(-0.34, -0.76),
			Vector2(0.0, -0.9),
			Vector2(0.34, -0.78),
			Vector2(0.5, -0.48),
			Vector2(0.38, -0.18),
			Vector2(0.08, 0.04),
			Vector2(0.0, 0.36),
		],
		[Vector2(-0.07, 0.78), Vector2(0.07, 0.78), Vector2(0.0, 0.9), Vector2(-0.07, 0.78)],
	],
	BloomShape.Id.CROWN:
	[
		[
			Vector2(-0.78, 0.6),
			Vector2(-0.94, -0.46),
			Vector2(-0.44, 0.06),
			Vector2(0.0, -0.66),
			Vector2(0.44, 0.06),
			Vector2(0.94, -0.46),
			Vector2(0.78, 0.6),
			Vector2(-0.78, 0.6),
		],
	],
	BloomShape.Id.LETTER_K:
	[
		[Vector2(-0.52, -0.86), Vector2(-0.52, 0.86)],
		[Vector2(0.52, -0.86), Vector2(-0.42, 0.06)],
		[Vector2(-0.12, -0.2), Vector2(0.56, 0.86)],
	],
}


## A place on the strokes of a figure by the share of ink used so far.
static func on_strokes(shape: int, along: float) -> Vector2:
	var lines: Array[PackedVector2Array] = []
	var ink: float = 0.0
	for corners: Array in STROKES[shape]:
		for index: int in range(1, corners.size()):
			var line: PackedVector2Array = PackedVector2Array([corners[index - 1], corners[index]])
			ink += line[0].distance_to(line[1])
			lines.append(line)
	var left: float = along * ink
	for line: PackedVector2Array in lines:
		var length: float = line[0].distance_to(line[1])
		if left <= length:
			return line[0].lerp(line[1], left / length)
		left -= length
	return lines[-1][1]


## The strokes as drawn lines, for a picture of the figure.
static func lines_of(shape: int) -> Array[PackedVector2Array]:
	var result: Array[PackedVector2Array] = []
	for corners: Array in STROKES.get(shape, []):
		result.append(PackedVector2Array(corners))
	return result
