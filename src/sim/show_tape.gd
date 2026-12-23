class_name ShowTape
extends RefCounted
## What flew in a show: which shell left which mortar, and when. A sky is a pure function of
## time, so this is all that is needed to see a night again from anywhere.


## A shell, or a volley of it.
class Shot:
	extends RefCounted
	var bloom: Bloom
	var mortar: int
	var volley: int
	## Seconds after the start of the show at which it leaves the mortar.
	var at: float

	func _init(shell: Bloom, from: int, together: int, time: float) -> void:
		bloom = shell
		mortar = from
		volley = together
		at = time

	func bursts_at() -> float:
		return at + bloom.burst_at


var place: Shows.Place = Shows.Place.PIER
var mortars: int = 3
var shots: Array[Shot] = []
## Whether somebody held the match.
var by_hand: bool = false
## What the harbour sent up after it. Its shells are the last ones in shots.
var answer: FinaleAnswer.Kind = FinaleAnswer.Kind.NONE
var beacon: Beacon = Beacon.new(Beacon.Rule.LIT)


## Tonight's show, the way it flew. After a pause in the open bay only the board remembers it,
## without the hand.
static func of_tonight(story: Campaign) -> ShowTape:
	if story.tape == null and story.kept.has(story.show_id()):
		story.tape = story.kept[story.show_id()].tape()
	elif story.tape == null:
		story.tape = of_programme(story.programme, story.show_recipes(), story.show_place())
	return story.tape


## A show as the board fires it.
static func of_programme(
	programme: ShowProgramme, recipes: Array[Recipe], from: Shows.Place
) -> ShowTape:
	return of_run(ShowRun.new(programme, recipes, false), programme, recipes, from)


## A show as it was: a shell that was fired by hand leaves when the hand let it.
static func of_run(
	run: ShowRun, programme: ShowProgramme, recipes: Array[Recipe], from: Shows.Place
) -> ShowTape:
	var result: ShowTape = ShowTape.new()
	result.place = from
	result.mortars = programme.mortars
	result.by_hand = run.by_hand
	result.beacon = Beacon.new(programme.beacon)
	for shot: ShowRun.Shot in run.shots:
		var at: float = shot.fired_at if is_finite(shot.fired_at) else shot.due
		var bloom: Bloom = recipes[shot.cue.recipe].bloom()
		result.shots.append(Shot.new(bloom, shot.cue.mortar, shot.cue.volley, at))
		result.beacon.note(at, at + bloom.burst_at, recipes[shot.cue.recipe].traits().loudness)
	var reply: FinaleAnswer = FinaleAnswer.of(run, programme.mortars)
	result.answer = reply.kind
	result.shots.append_array(reply.shots)
	return result


static func of_night(night: OpenNight) -> ShowTape:
	var programme: ShowProgramme = night.programme()
	programme.cues = night.cues
	return of_programme(programme, night.shells, night.place)


## The moment the first shell leaves. Below 0 when it has far to climb.
func starts_at() -> float:
	var result: float = 0.0
	for shot: Shot in shots:
		result = minf(result, shot.at)
	return result


## When the last spark is out.
func ends_at() -> float:
	var result: float = 0.0
	for shot: Shot in shots:
		result = maxf(result, shot.at + shot.bloom.duration)
	return result
