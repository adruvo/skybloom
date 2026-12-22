class_name ShellPalette
extends RefCounted
## The colours of a shell as shares of its stars, and one word for how well they get on.
## Teaches contrast while the hand still lays stars.

const WORDS: PackedStringArray = ["BENCH_CONTRAST_0", "BENCH_CONTRAST_1", "BENCH_CONTRAST_2"]
const TEASE: float = 0.18
const QUARREL: float = 0.45


## Share of the stars in each colour. A star that changes counts for all its colours.
static func of(design: ShellDesign) -> PackedFloat32Array:
	var result: PackedFloat32Array = PackedFloat32Array()
	result.resize(StarColours.COUNT)
	var total: float = 0.0
	var used: Dictionary[int, int] = _burning(design)
	for kind: int in used:
		var part: float = float(used[kind]) / 3.0
		for colour: int in [StarKind.colour(kind), StarKind.second(kind), StarKind.third(kind)]:
			result[colour] += part
			total += part
	for colour: int in result.size():
		result[colour] /= maxf(total, 1.0)
	return result


## The kind that most stars of a shell are of.
static func main_kind(design: ShellDesign) -> int:
	var used: Dictionary[int, int] = _burning(design)
	var result: int = 0
	for kind: int in used:
		if used[kind] > used.get(result, 0):
			result = kind
	return result


## Stars by kind, with those of the small shells inside.
static func _burning(design: ShellDesign) -> Dictionary[int, int]:
	var result: Dictionary[int, int] = design.used()
	if not design.inner_at.is_empty():
		var small: Dictionary[int, int] = design.inner.used()
		for kind: int in small:
			result[kind] = result.get(kind, 0) + small[kind] * design.inner_at.size()
	return result


## Key of the word, "" while the shell is empty.
static func word(design: ShellDesign) -> String:
	if design.is_empty():
		return ""
	var contrast: float = BloomAnalyser.contrast_of(of(design))
	if contrast >= QUARREL:
		return WORDS[2]
	return WORDS[1] if contrast >= TEASE else WORDS[0]
