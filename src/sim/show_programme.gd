class_name ShowProgramme
extends RefCounted
## The timeline of a show: which recipe bursts when, over which mortar.

## What the board answers when a shell does not fit: too many entries or shells, a shell that has to
## fly alone or has flown, too loud for the quiet beginning or end, a mortar that is still loading,
## and a passage that would run over the end.
enum Refusal { NONE, NO_ENTRIES, NO_SHELLS, ALONE, TWICE, LOUD_EARLY, LOUD_LATE, LOADING, TOO_LONG }

const GRID: float = 0.25
## Two shells from one mortar need time to reload.
const RELOAD: float = 1.5
## With everything that anybody has built for the rails.
const LEAST_RELOAD: float = 1.25
## A shell this loud or less can open in a quiet passage.
const SILENT: float = 0.3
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
## Every design flies at most once, alone.
var once: bool = false
## Seconds before and from which only silent shells may open.
var quiet_until: float = 0.0
var quiet_from: float = INF
## What the lighthouse does.
var beacon: Beacon.Rule = Beacon.Rule.LIT
## Loudness of every recipe of the night, in their order. Needed for the quiet passages.
var loudness: PackedFloat32Array = PackedFloat32Array()
var cues: Array[Cue] = []


func _init(length: float, mortar_count: int, cue_limit: int, shell_limit: int) -> void:
	seconds = length
	mortars = mortar_count
	most_cues = cue_limit
	most_shells = shell_limit


static func snapped_time(time: float) -> float:
	return snappedf(time, GRID)


## Why a shell cannot open at a moment from a mortar, or NONE. A shell that is moved does not stand
## in its own way: that is besides.
func why_not(
	recipe: int, time: float, mortar: int, volley: int = 1, besides: Cue = null
) -> Refusal:
	var at: float = _on_grid(time)
	if besides == null and cues.size() >= most_cues:
		return Refusal.NO_ENTRIES
	if shells() - _shells_of(besides) + volley > most_shells:
		return Refusal.NO_SHELLS
	if once and volley > 1:
		return Refusal.ALONE
	if once and uses(recipe) > int(besides != null and besides.recipe == recipe):
		return Refusal.TWICE
	if not may_open(recipe, at):
		return Refusal.LOUD_EARLY if at < quiet_until else Refusal.LOUD_LATE
	return Refusal.NONE if is_free(at, mortar, besides) else Refusal.LOADING


## The new cue, or null when the show is full, the mortar is still being loaded or the night does
## not want it there. why_not says which.
func add(recipe: int, time: float, mortar: int, volley: int = 1) -> Cue:
	if not VOLLEYS.has(volley) or why_not(recipe, time, mortar, volley) != Refusal.NONE:
		return null
	var cue: Cue = Cue.new(recipe, _on_grid(time), clampi(mortar, 0, mortars - 1), volley)
	cues.append(cue)
	_sort()
	return cue


func move(cue: Cue, time: float, mortar: int) -> bool:
	var to: int = clampi(mortar, 0, mortars - 1)
	if why_not(cue.recipe, time, to, cue.volley, cue) != Refusal.NONE:
		return false
	cue.at = _on_grid(time)
	cue.mortar = to
	_sort()
	return true


## False when there are not enough shells left for it, or every shell flies alone.
func set_volley(cue: Cue, volley: int) -> bool:
	if not VOLLEYS.has(volley):
		return false
	if why_not(cue.recipe, cue.at, cue.mortar, volley, cue) != Refusal.NONE:
		return false
	cue.volley = volley
	return true


func _on_grid(time: float) -> float:
	return clampf(snapped_time(time), 0.0, seconds)


static func _shells_of(cue: Cue) -> int:
	return 0 if cue == null else cue.volley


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


## How often a recipe is on the board.
func uses(recipe: int) -> int:
	var result: int = 0
	for cue: Cue in cues:
		result += int(cue.recipe == recipe)
	return result


## Whether the night is quiet at a moment, by its own rule.
func is_quiet_at(at: float) -> bool:
	return at < quiet_until or at >= quiet_from


func has_quiet_part() -> bool:
	return quiet_until > 0.0 or quiet_from < seconds


func may_open(recipe: int, at: float) -> bool:
	return not is_quiet_at(at) or recipe >= loudness.size() or loudness[recipe] <= SILENT


## How many shells of the last seconds make the sky full, for a night of this size.
func full_sky(most: int) -> int:
	return clampi(roundi(float(most_shells) * 0.3), 4, most)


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
