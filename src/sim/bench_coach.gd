class_name BenchCoach
extends RefCounted
## Knows what the player has already done at the bench and gives one hint at a time: the next
## thing worth trying, and nothing once it has been learned. Saved with the story.

enum Lesson {
	CASING, LAY, STAR, TOOL, WHEEL, ERASE, LAYER, CHARGE, CLOSE, WRAP, FUSE, TWICE, HANDFUL
}

## How often something has to be done until it needs no words any more.
const WANTED: PackedInt32Array = [2, 2, 1, 1, 1, 1, 1, 2, 2, 2, 2, 1, 1]
## Shells handed over before a lesson of the star step is given.
const NOT_BEFORE: PackedInt32Array = [0, 0, 0, 0, 1, 1, 2, 0, 0, 0, 0, 0, 0]
## Shells after which a tip that nobody took is not repeated. One after the other, so that an
## ignored one does not stand in front of the next. Whoever wants to know finds it in the help.
const NOT_AFTER: Dictionary[int, int] = {
	Lesson.STAR: 4, Lesson.TOOL: 5, Lesson.WHEEL: 4, Lesson.ERASE: 6, Lesson.LAYER: 8
}
## Order in which the star step teaches.
const AT_THE_BOWL: Array[int] = [
	Lesson.TWICE, Lesson.LAY, Lesson.STAR, Lesson.TOOL, Lesson.WHEEL, Lesson.ERASE, Lesson.LAYER
]
const BY_STEP: Dictionary[int, int] = {
	BenchState.Step.CASING: Lesson.CASING,
	BenchState.Step.CHARGE: Lesson.CHARGE,
	BenchState.Step.CLOSE: Lesson.CLOSE,
	BenchState.Step.WRAP: Lesson.WRAP,
	BenchState.Step.FUSE: Lesson.FUSE,
}
const NONE: int = -1
## More charge than this may well be too much, so it is worth knowing how to take some out.
const PLENTY: float = 0.35
## Tools have their own help, so each one counts for itself.
const TOOL_BASE: int = 100

var _done: Dictionary[int, int] = {}


func did(lesson: Lesson) -> void:
	_done[lesson] = _done.get(lesson, 0) + 1


func used_tool(tool: Catalogue.Tool) -> void:
	if _done.get(Lesson.LAY, 0) > 0:
		did(Lesson.TWICE)
	did(Lesson.LAY)
	_done[TOOL_BASE + tool] = _done.get(TOOL_BASE + tool, 0) + 1


func knows(lesson: Lesson) -> bool:
	return _done.get(lesson, 0) >= WANTED[lesson]


## The lesson for this moment or NONE. kinds and tools: how many there are to choose from.
func lesson(bench: BenchState, tool: Catalogue.Tool, kinds: int, tools: int, delivered: int) -> int:
	if bench.step != BenchState.Step.STARS:
		var own: int = BY_STEP.get(bench.step, NONE)
		if own == Lesson.CHARGE and bench.design.charge > PLENTY:
			own = Lesson.HANDFUL
		return NONE if own == NONE or knows(own as Lesson) else own
	if _done.get(TOOL_BASE + tool, 0) < 1:
		return Lesson.LAY
	for next: int in AT_THE_BOWL:
		if knows(next as Lesson) or delivered < NOT_BEFORE[next]:
			continue
		if delivered >= NOT_AFTER.get(next, delivered + 1):
			continue
		var is_possible: bool = true
		if next == Lesson.STAR:
			is_possible = kinds > 1
		elif next == Lesson.TOOL:
			is_possible = tools > 1
		elif next == Lesson.ERASE:
			is_possible = not bench.points().is_empty()
		if is_possible:
			return next
	return NONE


func to_dict() -> Dictionary:
	var result: Dictionary = {}
	for lesson_id: int in _done:
		result[str(lesson_id)] = _done[lesson_id]
	return result


static func from_dict(data: Dictionary) -> BenchCoach:
	var result: BenchCoach = BenchCoach.new()
	for key: Variant in data:
		if key is String:
			var name: String = key
			if name.is_valid_int():
				result._done[name.to_int()] = clampi(Fields.to_int(data[key]), 0, 1000)
	return result


## For stories from before there was a coach: everything has been seen.
static func knowing_all() -> Dictionary:
	var result: Dictionary = {}
	for lesson_id: int in WANTED.size():
		result[str(lesson_id)] = WANTED[lesson_id]
	for tool: int in Catalogue.Tool.size():
		result[str(TOOL_BASE + tool)] = 1
	return result
