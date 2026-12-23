class_name ShowPassage
extends RefCounted
## A piece of a programme that is laid again at another place: the same shells from the same
## mortars, as far from each other as they were.

## Moment of the first of them on the board they were taken from.
var from: float = 0.0
## Times count from the first one.
var cues: Array[ShowProgramme.Cue] = []


## Everything that opens between two moments. Empty when nothing does.
static func between(programme: ShowProgramme, one: float, other: float) -> ShowPassage:
	var result: ShowPassage = ShowPassage.new()
	for cue: ShowProgramme.Cue in programme.cues:
		if cue.at < minf(one, other) or cue.at > maxf(one, other):
			continue
		if result.cues.is_empty():
			result.from = cue.at
		result.cues.append(
			ShowProgramme.Cue.new(cue.recipe, cue.at - result.from, cue.mortar, cue.volley)
		)
	return result


func is_empty() -> bool:
	return cues.is_empty()


## Seconds from the first shell to the last.
func length() -> float:
	return 0.0 if cues.is_empty() else cues[-1].at


func shells() -> int:
	var result: int = 0
	for cue: ShowProgramme.Cue in cues:
		result += cue.volley
	return result


## Why it cannot begin at a moment, or NONE. It goes on the board whole or not at all.
func why_not(programme: ShowProgramme, at: float) -> ShowProgramme.Refusal:
	var start: float = ShowProgramme.snapped_time(at)
	if start < 0.0 or start + length() > programme.seconds:
		return ShowProgramme.Refusal.TOO_LONG
	if programme.cues.size() + cues.size() > programme.most_cues:
		return ShowProgramme.Refusal.NO_ENTRIES
	if programme.shells() + shells() > programme.most_shells:
		return ShowProgramme.Refusal.NO_SHELLS
	for cue: ShowProgramme.Cue in cues:
		var why: ShowProgramme.Refusal = programme.why_not(
			cue.recipe, start + cue.at, cue.mortar, cue.volley
		)
		if why != ShowProgramme.Refusal.NONE:
			return why
	return ShowProgramme.Refusal.NONE


func lay(programme: ShowProgramme, at: float) -> bool:
	if why_not(programme, at) != ShowProgramme.Refusal.NONE:
		return false
	for cue: ShowProgramme.Cue in cues:
		programme.add(cue.recipe, ShowProgramme.snapped_time(at) + cue.at, cue.mortar, cue.volley)
	return true
