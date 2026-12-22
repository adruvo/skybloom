class_name ShowProgramme
extends RefCounted
## The timeline of a show: which recipe bursts when, over which mortar.

const GRID: float = 0.25
## Two shells from one mortar need time to reload.
const RELOAD: float = 1.5
## How many shells of one design may leave together.
const VOLLEYS: PackedInt32Array = [1, 3, 5]


## One entry on the timeline: a shell, or a volley of the same shell side by side. at is the
## moment of the burst.
class Cue:
	extends RefCounted
	var recipe: int
	var at: float
	var mortar: int
	var volley: int

	func _init(which: int, time: float, from: int, together: int) -> void:
		recipe = which
		at = time
		mortar = from
		volley = together


var seconds: float
var mortars: int
## Seconds a mortar needs between two shells.
var reload: float = RELOAD
var most_cues: int
var most_shells: int
var cues: Array[Cue] = []


func _init(length: float, mortar_count: int, cue_limit: int, shell_limit: int) -> void:
	seconds = length
	mortars = mortar_count
	most_cues = cue_limit
	most_shells = shell_limit


static func snapped_time(time: float) -> float:
	return snappedf(time, GRID)


## The new cue, or null when the show is full or the mortar is still being loaded.
func add(recipe: int, time: float, mortar: int, volley: int = 1) -> Cue:
	var at: float = clampf(snapped_time(time), 0.0, seconds)
	var fits: bool = cues.size() < most_cues and shells() + volley <= most_shells
	if not VOLLEYS.has(volley) or not fits or not is_free(at, mortar, null):
		return null
	var cue: Cue = Cue.new(recipe, at, clampi(mortar, 0, mortars - 1), volley)
	cues.append(cue)
	_sort()
	return cue


func move(cue: Cue, time: float, mortar: int) -> bool:
	var at: float = clampf(snapped_time(time), 0.0, seconds)
	var to: int = clampi(mortar, 0, mortars - 1)
	if not is_free(at, to, cue):
		return false
	cue.at = at
	cue.mortar = to
	_sort()
	return true


## False when there are not enough shells left for it.
func set_volley(cue: Cue, volley: int) -> bool:
	if not VOLLEYS.has(volley) or shells() - cue.volley + volley > most_shells:
		return false
	cue.volley = volley
	return true


## The size after this one, around the end.
static func next_volley(volley: int, way: int) -> int:
	return VOLLEYS[posmod(VOLLEYS.find(volley) + way, VOLLEYS.size())]


## Shells in all entries together.
func shells() -> int:
	return shells_between(0.0, seconds)


func shells_between(from: float, to: float) -> int:
	var result: int = 0
	for cue: Cue in cues:
		if cue.at >= from and cue.at <= to:
			result += cue.volley
	return result


func remove(cue: Cue) -> void:
	cues.erase(cue)


func is_free(at: float, mortar: int, besides: Cue) -> bool:
	for cue: Cue in cues:
		if cue != besides and cue.mortar == mortar and absf(cue.at - at) < reload:
			return false
	return true


## The cue nearest to a place on the timeline, or null.
func nearest(time: float, mortar: int, within: float) -> Cue:
	var result: Cue = null
	var best: float = within
	for cue: Cue in cues:
		var off: float = absf(cue.at - time)
		if cue.mortar == mortar and off <= best:
			best = off
			result = cue
	return result


func to_dict() -> Dictionary:
	var rows: Array = []
	for cue: Cue in cues:
		rows.append([cue.recipe, cue.at, cue.mortar, cue.volley])
	return {"cues": rows}


## Reads cues; those of unknown recipes are left out.
func read(data: Dictionary, recipe_count: int) -> void:
	cues.clear()
	for row: Variant in Fields.list(data, "cues"):
		if row is Array:
			var numbers: Array = row
			if numbers.size() == 4 and Fields.to_int(numbers[0]) < recipe_count:
				add(
					Fields.to_int(numbers[0]),
					Fields.to_float(numbers[1]),
					Fields.to_int(numbers[2]),
					Fields.to_int(numbers[3])
				)


func _sort() -> void:
	cues.sort_custom(_earlier)


func _earlier(a: Cue, b: Cue) -> bool:
	return a.at < b.at if a.at != b.at else a.mortar < b.mortar
