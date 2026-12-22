class_name PaletteStrip
extends Control
## The colours of the shell on the bench as a strip, each as wide as its share of the stars,
## and one word for how well they get on. Teaches contrast while the hand still lays stars.

const HIGH: float = 16.0
const WORDS: PackedStringArray = ["BENCH_CONTRAST_0", "BENCH_CONTRAST_1", "BENCH_CONTRAST_2"]
const TEASE: float = 0.18
const QUARREL: float = 0.45

var _palette: PackedFloat32Array = PackedFloat32Array()


func _init() -> void:
	custom_minimum_size = Vector2(0.0, HIGH)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Returns the key of the word, "" while the shell is empty.
func show_design(design: ShellDesign) -> String:
	_palette = palette_of(design)
	queue_redraw()
	if design.is_empty():
		return ""
	var contrast: float = BloomAnalyser.contrast_of(_palette)
	if contrast >= QUARREL:
		return WORDS[2]
	return WORDS[1] if contrast >= TEASE else WORDS[0]


## Share of the stars in each colour. A star that changes counts for all its colours.
static func palette_of(design: ShellDesign) -> PackedFloat32Array:
	var result: PackedFloat32Array = PackedFloat32Array()
	result.resize(StarColours.COUNT)
	var total: float = 0.0
	var used: Dictionary[int, int] = design.used()
	for kind: int in used:
		var part: float = float(used[kind]) / 3.0
		for colour: int in [StarKind.colour(kind), StarKind.second(kind), StarKind.third(kind)]:
			result[colour] += part
			total += part
	for colour: int in result.size():
		result[colour] /= maxf(total, 1.0)
	return result


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(Palette.NIGHT_DEEP, 0.8))
	var from: float = 0.0
	for colour: int in _palette.size():
		var wide: float = _palette[colour] * size.x
		if wide > 0.0:
			draw_rect(Rect2(from, 0.0, wide, size.y), StarColours.PAINT[colour])
			from += wide
