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
## A night of so few shells is not a show but a clock.
const STROKES: int = 12
## Seconds from one quiet shell of the end to the next.
const LANDING: float = 2.5


## Fills an empty programme.
static func compose(programme: ShowProgramme, recipes: Array[Recipe]) -> void:
	var used: Dictionary[int, int] = {}
	if programme.most_shells <= STROKES:
		_strike(programme, recipes, used)
		return
	# A quiet end is laid first, so that the finale before it leaves enough for it.
	var close: float = minf(programme.seconds, programme.quiet_from)
	var number: int = _land(programme, recipes, used)
	var laid: int = programme.shells()
	var last: int = -1
	var room: float = float(programme.most_shells - laid)
	var most_before: int = laid + roundi(room * (1.0 - FINALE_SHARE))
	var time: float = START
	while time <= close - PAUSE:
		var is_slow: bool = time < maxf(close * MIDDLE_SHARE, programme.quiet_until)
		var volley: int = 1 if is_slow or programme.once else VOLLEYS[number % VOLLEYS.size()]
		if programme.shells() + volley <= most_before:
			last = _put(programme, recipes, Vector2(time, volley), number, last, used)
		number += 1
		time += SLOW if is_slow else FASTER
	var gap: float = ShowProgramme.GRID
	while gap * float(programme.mortars) < programme.reload:
		gap += ShowProgramme.GRID
	time = close - FINALE
	while time <= close - ShowProgramme.GRID:
		var is_end: bool = close - time < FINALE * 0.6
		var together: float = 5.0 if is_end else 3.0
		if programme.once:
			together = 1.0
		last = _put(programme, recipes, Vector2(time, together), number, last, used)
		number += 1
		time += gap


## Twelve strokes and nothing else, evenly, with the largest last.
static func _strike(
	programme: ShowProgramme, recipes: Array[Recipe], used: Dictionary[int, int]
) -> void:
	var last: int = -1
	var beat: float = ShowProgramme.snapped_time(programme.seconds / float(programme.most_shells))
	for number: int in programme.most_shells:
		var at: Vector2 = Vector2(beat * (float(number) + 0.75), 1.0)
		last = _put(programme, recipes, at, number, last, used)


## Quiet shells one after the other to the end. Returns how many there are.
static func _land(
	programme: ShowProgramme, recipes: Array[Recipe], used: Dictionary[int, int]
) -> int:
	var number: int = 0
	var last: int = -1
	var time: float = programme.quiet_from + LANDING * 0.5
	while time < programme.seconds:
		last = _put(programme, recipes, Vector2(time, 1.0), number, last, used)
		number += 1
		time += LANDING
	return number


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
	var best: int = -1
	var highest: float = -INF
	for index: int in recipes.size():
		if not programme.may_open(index, at.x) or (programme.once and used.has(index)):
			continue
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
	if best < 0 or programme.add(best, at.x, _mortar(number, programme.mortars), int(at.y)) == null:
		return last
	used[best] = used.get(best, 0) + 1
	return best


static func _mortar(number: int, count: int) -> int:
	var place: int = number * STRIDE
	if count % STRIDE == 0:
		place += floori(float(number * STRIDE) / float(count)) % STRIDE
	return place % count
