class_name ShowRun
extends RefCounted
## A show while it runs. The board fires by itself, or the player does: every shell sent up
## near its cue earns a bonus. A missed cue is fired by the crew, so nothing is ever lost.

## Usual window around a cue, and the part of it that counts as exact.
const WINDOW: float = 0.7
const EXACT: float = 0.12
## The last sparks are out, one more breath, then the crowd is heard.
const BREATH: float = 1.2
const LEAD_IN: float = 6.0
const MOST_BONUS: float = 0.25
## From this accuracy on the crowd would call it on time.
const ON_TIME: float = 0.75
## A press is as exact as it is saved, so that a night seen again is judged as it was.
const LATE_GRAIN: float = 0.001


## A shell of the running show.
class Shot:
	extends RefCounted
	var cue: ShowProgramme.Cue
	## When it leaves the mortar.
	var due: float
	var fired_at: float = INF
	var accuracy: float = 0.0
	## Seconds after its cue at which the button came down, below 0 when it was early.
	var late: float = 0.0

	func _init(source: ShowProgramme.Cue, launch: float) -> void:
		cue = source
		due = launch


var by_hand: bool = false
## Seconds around the cue in which a press belongs to it.
var window: float = WINDOW
var time: float = -LEAD_IN
var shots: Array[Shot] = []
var _dark_at: float = 0.0
var _last_burst: float = 0.0


func _init(programme: ShowProgramme, recipes: Array[Recipe], hand: bool) -> void:
	by_hand = hand
	for cue: ShowProgramme.Cue in programme.cues:
		var bloom: Bloom = recipes[cue.recipe].bloom()
		shots.append(Shot.new(cue, cue.at - bloom.burst_at))
		_last_burst = maxf(_last_burst, cue.at)
		_dark_at = maxf(_dark_at, cue.at + recipes[cue.recipe].traits().duration)
	shots.sort_custom(_sooner)


## Begins in the middle, for a rehearsal: early enough that every shell which bursts from
## this moment on can still leave its mortar. Earlier ones stay down.
func start_at(moment: float) -> void:
	time = moment
	for shot: Shot in shots:
		if shot.cue.at < moment:
			shot.fired_at = -INF
		else:
			time = minf(time, shot.due)


## Moves time on and returns the shells that leave now.
func step(delta: float) -> Array[Shot]:
	time += delta
	var result: Array[Shot] = []
	for shot: Shot in shots:
		if shot.fired_at != INF:
			continue
		var limit: float = shot.due + window if by_hand else shot.due
		if time >= limit:
			shot.fired_at = time
			shot.accuracy = 0.0
			result.append(shot)
	return result


## The player presses the button. The nearest waiting cue goes up; null when none is near.
func fire() -> Shot:
	if not by_hand:
		return null
	var best: Shot = null
	for shot: Shot in shots:
		if shot.fired_at == INF and absf(shot.due - time) <= window:
			if best == null or absf(shot.due - time) < absf(best.due - time):
				best = shot
	if best != null:
		_send(best, time)
	return best


func _send(shot: Shot, at: float) -> void:
	shot.fired_at = at
	shot.late = snappedf(at - shot.due, LATE_GRAIN)
	shot.accuracy = clampf(1.0 - maxf(absf(shot.late) - EXACT, 0.0) / (window - EXACT), 0.0, 1.0)


## Seconds after its moment at which every shell went up, in the order of the board. Together with
## the programme this is all there is to know about an evening.
func lateness(programme: ShowProgramme) -> PackedFloat32Array:
	var result: PackedFloat32Array = PackedFloat32Array()
	for cue: ShowProgramme.Cue in programme.cues:
		for shot: Shot in shots:
			if shot.cue == cue:
				result.append(snappedf(minf(shot.fired_at - shot.due, window), LATE_GRAIN))
	return result


## The other way round: everything flies as it did on that evening.
func recall(programme: ShowProgramme, late: PackedFloat32Array) -> void:
	for shot: Shot in shots:
		var index: int = programme.cues.find(shot.cue)
		if index < late.size():
			_send(shot, shot.due + late[index])


## The next shell that waits, or null.
func next() -> Shot:
	for shot: Shot in shots:
		if shot.fired_at == INF:
			return shot
	return null


func is_over() -> bool:
	return time > _dark_at + BREATH and next() == null


## Show time at which the last shell opens when everybody is on time.
func last_burst() -> float:
	return _last_burst


## Show time at which the last spark of the programme is out.
func dark_at() -> float:
	return _dark_at


## 0 to MOST_BONUS on top of the pay.
func bonus() -> float:
	return MOST_BONUS * exactness()


## How well the presses met their cues, 0 to 1. 0 when the board fired by itself.
func exactness() -> float:
	if not by_hand or shots.is_empty():
		return 0.0
	var total: float = 0.0
	for shot: Shot in shots:
		total += shot.accuracy
	return total / float(shots.size())


## Shells that the hand sent up on time.
func hits() -> int:
	var result: int = 0
	for shot: Shot in shots:
		result += int(shot.accuracy >= ON_TIME)
	return result


func _sooner(a: Shot, b: Shot) -> bool:
	return a.due < b.due
