class_name ShowComposer
extends RefCounted
## Composes a programme for any show from the shells there are: a slow start in which every
## shell is seen alone, a middle with more of them, a pause, and a finale that fills the sky.
## The bots and the look lab use it.

const START: float = 4.0
const SLOW: float = 4.0
const MIDDLE_SHARE: float = 0.42
const FASTER: float = 3.0
## Seconds before the end when the sky stays empty, and when the finale begins.
const PAUSE: float = 15.0
const FINALE: float = 10.5
const VOLLEYS: PackedInt32Array = [3, 1, 3]
## What the slow part has to leave for the finale.
const FINALE_SHARE: float = 0.66
## White outshines every colour beside it, so it is used sparingly.
const PALE: float = 0.45
## Mortars are used in this stride, so neighbours do not follow each other.
const STRIDE: int = 2


## Fills an empty programme.
static func compose(programme: ShowProgramme, recipes: Array[Recipe]) -> void:
	var used: Dictionary[int, int] = {}
	var last: int = -1
	var number: int = 0
	var most_before: int = roundi(float(programme.most_shells) * (1.0 - FINALE_SHARE))
	var time: float = START
	while time <= programme.seconds - PAUSE:
		var is_slow: bool = time < programme.seconds * MIDDLE_SHARE
		var volley: int = 1 if is_slow else VOLLEYS[number % VOLLEYS.size()]
		if programme.shells() + volley <= most_before:
			last = _put(programme, recipes, Vector2(time, volley), number, last, used)
		number += 1
		time += SLOW if is_slow else FASTER
	var gap: float = ShowProgramme.GRID
	while gap * float(programme.mortars) < programme.reload:
		gap += ShowProgramme.GRID
	time = programme.seconds - FINALE
	while time <= programme.seconds - ShowProgramme.GRID:
		var is_end: bool = programme.seconds - time < FINALE * 0.6
		var together: float = 5.0 if is_end else 3.0
		last = _put(programme, recipes, Vector2(time, together), number, last, used)
		number += 1
		time += gap


## Puts the shell that differs most from the last one and was seen least. at: second and
## how many together. Returns the shell that is now the last one.
static func _put(
	programme: ShowProgramme,
	recipes: Array[Recipe],
	at: Vector2,
	number: int,
	last: int,
	used: Dictionary[int, int]
) -> int:
	var best: int = 0
	var highest: float = -INF
	for index: int in recipes.size():
		var traits: BloomTraits = recipes[index].traits()
		var worth: float = Excitement.power(traits) * (0.8 if at.y > 1.0 else 0.3)
		var seen: int = used.get(index, 0)
		worth -= 0.35 * float(seen)
		var pale: float = (
			traits.palette[StarColours.Id.WHITE] + traits.palette[StarColours.Id.SILVER]
		)
		worth -= PALE * pale
		if last >= 0:
			worth += Excitement.difference(recipes[last].traits(), traits)
		if worth > highest and index != last:
			highest = worth
			best = index
	if programme.add(best, at.x, _mortar(number, programme.mortars), int(at.y)) == null:
		return last
	used[best] = used.get(best, 0) + 1
	return best


static func _mortar(number: int, count: int) -> int:
	var place: int = number * STRIDE
	if count % STRIDE == 0:
		place += floori(float(number * STRIDE) / float(count)) % STRIDE
	return place % count
