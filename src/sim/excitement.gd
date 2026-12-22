class_name Excitement
extends RefCounted
## What the crowd feels during a show, second by second, from the rules in the design
## document. The planner shows the curve live, the result screen names the rules.

enum Rule {
	CONTRAST,
	REPETITION,
	SILENCE,
	THEME,
	WASHED_OUT,
	FINALE,
	WEAK_END,
	FULL_SKY,
	SOFT_LANDING,
	HELD_BREATH,
}

const RULE_KEYS: PackedStringArray = [
	"RULE_CONTRAST",
	"RULE_REPETITION",
	"RULE_SILENCE",
	"RULE_THEME",
	"RULE_WASHED_OUT",
	"RULE_FINALE",
	"RULE_WEAK_END",
	"RULE_FULL_SKY",
	"RULE_SOFT_LANDING",
	"RULE_HELD_BREATH",
]
const STEP: float = 0.5
## Light the eye can take before colours drown.
const BRIGHTNESS_BUDGET: float = 2.6
## In the finale a full sky is what they came for.
const FINALE_BUDGET: float = 9.0
## The last seconds, and the shells that fill the sky in them.
const LAST_SECONDS: float = 10.0
const FULL_SKY: int = 36
const QUIET: float = 3.0
## Strength compared with the strongest shell of the night that makes a big break.
const BIG_SHARE: float = 0.7
const THEME_LENGTH: int = 3
const FINALE_SHARE: float = 0.22


## A rule that spoke during the show.
class Note:
	extends RefCounted
	var at: float
	var rule: Rule

	func _init(time: float, which: Rule) -> void:
		at = time
		rule = which


## 0 to 1, one value every STEP seconds.
var curve: PackedFloat32Array = PackedFloat32Array()
var notes: Array[Note] = []
## 0 to 100.
var score: int = 0


static func of(programme: ShowProgramme, recipes: Array[Recipe]) -> Excitement:
	var result: Excitement = Excitement.new()
	result._run(programme, recipes)
	return result


func count(rule: Rule) -> int:
	var result: int = 0
	for note: Note in notes:
		if note.rule == rule:
			result += 1
	return result


func value_at(time: float) -> float:
	if curve.is_empty():
		return 0.0
	var place: float = clampf(time / STEP, 0.0, float(curve.size() - 1))
	var index: int = int(place)
	return lerpf(curve[index], curve[mini(index + 1, curve.size() - 1)], place - float(index))


## Stars out of five for the town's memory.
func stars() -> int:
	return clampi(int(float(score) / 22.0), 0, 3)


## How strong one shell is by itself, 0 to 1.
static func power(traits: BloomTraits) -> float:
	return clampf(
		(
			0.3 * traits.size / 90.0
			+ 0.32 * sqrt(traits.brightness)
			+ 0.12 * traits.duration / 5.0
			+ 0.13 * traits.loudness
			+ 0.13 * traits.surprise
		),
		0.0,
		1.0
	)


## Several of one shell together are more, but not as much more as they are many.
static func volley_power(single: float, volley: int) -> float:
	return 1.0 - pow(1.0 - single, sqrt(float(volley)))


## How different two shells look, 0 to 1.
static func difference(a: BloomTraits, b: BloomTraits) -> float:
	var colours: float = 0.0
	for colour: int in a.palette.size():
		colours += absf(a.palette[colour] - b.palette[colour]) * 0.5
	var form: float = 0.0 if a.shape == b.shape else 1.0
	return clampf(
		0.5 * colours + 0.25 * form + 0.25 * minf(absf(a.softness - b.softness) * 2.0, 1.0),
		0.0,
		1.0
	)


func _run(programme: ShowProgramme, recipes: Array[Recipe]) -> void:
	curve.resize(int(programme.seconds / STEP) + 9)
	if programme.cues.is_empty():
		return
	var strongest: float = 0.0
	for cue: ShowProgramme.Cue in programme.cues:
		var alone: float = power(recipes[cue.recipe].traits())
		strongest = maxf(strongest, volley_power(alone, cue.volley))
	var theme: int = 0
	for index: int in programme.cues.size():
		var cue: ShowProgramme.Cue = programme.cues[index]
		var traits: BloomTraits = recipes[cue.recipe].traits()
		var strength: float = volley_power(power(traits), cue.volley)
		if index > 0:
			var before: ShowProgramme.Cue = programme.cues[index - 1]
			var last: BloomTraits = recipes[before.recipe].traits()
			var same: bool = last.main_colour() == traits.main_colour()
			strength *= _against(cue, before, theme, recipes, strength / strongest)
			theme = theme + 1 if same else 1
		else:
			theme = 1
		strength *= _clear_sky(programme, recipes, index)
		_add(cue.at, strength, traits.duration)
	_judge(programme)


## Rules between two neighbours. share is the strength next to the strongest shell.
func _against(
	cue: ShowProgramme.Cue,
	before: ShowProgramme.Cue,
	theme: int,
	recipes: Array[Recipe],
	share: float
) -> float:
	var traits: BloomTraits = recipes[cue.recipe].traits()
	var last: BloomTraits = recipes[before.recipe].traits()
	var gap: float = cue.at - before.at
	var result: float = 1.0
	var apart: float = difference(last, traits)
	var together: bool = gap < 0.6
	if not together:
		result *= lerpf(0.62, 1.3, apart)
		if apart > 0.55:
			notes.append(Note.new(cue.at, Rule.CONTRAST))
		elif apart < 0.12 and theme >= THEME_LENGTH:
			notes.append(Note.new(cue.at, Rule.REPETITION))
	if gap >= QUIET and share >= BIG_SHARE:
		result += 0.3 * clampf((gap - QUIET + 1.0) / 3.0, 0.0, 1.0)
		notes.append(Note.new(cue.at, Rule.SILENCE))
	if theme >= THEME_LENGTH and last.main_colour() != traits.main_colour():
		result += 0.3
		notes.append(Note.new(cue.at, Rule.THEME))
	return result


## Too much light at once washes the colours out.
func _clear_sky(programme: ShowProgramme, recipes: Array[Recipe], index: int) -> float:
	var cue: ShowProgramme.Cue = programme.cues[index]
	var light: float = 0.0
	for other: ShowProgramme.Cue in programme.cues:
		var traits: BloomTraits = recipes[other.recipe].traits()
		var since: float = cue.at - other.at
		if since >= 0.0 and since < traits.duration:
			light += traits.brightness * sqrt(other.volley) * (1.0 - since / traits.duration)
	var is_finale: bool = cue.at >= programme.seconds * (1.0 - FINALE_SHARE)
	var budget: float = FINALE_BUDGET if is_finale else BRIGHTNESS_BUDGET
	if light <= budget:
		return 1.0
	notes.append(Note.new(cue.at, Rule.WASHED_OUT))
	return maxf(budget / light, 0.4)


## A burst lifts the crowd at once and lets it down over its life; bursts add up softly.
func _add(at: float, strength: float, lasting: float) -> void:
	var length: float = maxf(lasting, 1.0) + 2.0
	for step: int in curve.size():
		var since: float = float(step) * STEP - at
		if since >= -STEP and since < length:
			var level: float = strength * (1.0 - smoothstep(length * 0.3, length, maxf(since, 0.0)))
			curve[step] = 1.0 - (1.0 - curve[step]) * (1.0 - clampf(level * 0.8, 0.0, 0.95))


func _judge(programme: ShowProgramme) -> void:
	if programme.quiet_from < programme.seconds:
		_judge_landing(programme)
		return
	var turn: int = int(programme.seconds * (1.0 - FINALE_SHARE) / STEP)
	var before: float = 0.0
	var end: float = 0.0
	var mean: float = 0.0
	for step: int in curve.size():
		if step < turn:
			before = maxf(before, curve[step])
		else:
			end = maxf(end, curve[step])
		mean += minf(curve[step] / 0.55, 1.0) / float(curve.size())
	var tops: bool = end > before * 1.02
	notes.append(Note.new(programme.seconds, Rule.FINALE if tops else Rule.WEAK_END))
	var peak: float = maxf(before, end)
	var finale: float = clampf(end / maxf(before, 0.2) - 0.35, 0.0, 1.0)
	var last: int = programme.shells_between(programme.seconds - LAST_SECONDS, programme.seconds)
	var wanted: int = programme.full_sky(FULL_SKY)
	var fullness: float = clampf(float(last) / float(wanted), 0.0, 1.0)
	if tops and last >= wanted:
		notes.append(Note.new(programme.seconds, Rule.FULL_SKY))
	if programme.quiet_until > 0.0 and programme.shells_between(0.0, programme.quiet_until) > 0:
		notes.append(Note.new(programme.quiet_until, Rule.HELD_BREATH))
	var variety: float = _variety(programme)
	var sum: float = 0.4 * mean + 0.18 * peak + 0.17 * finale + 0.12 * variety + 0.13 * fullness
	score = clampi(roundi(100.0 * sum), 0, 100)


static func _variety(programme: ShowProgramme) -> float:
	var kinds: Dictionary[int, bool] = {}
	for cue: ShowProgramme.Cue in programme.cues:
		kinds[cue.recipe] = true
	return clampf(float(kinds.size()) / 4.0, 0.0, 1.0)


## A night that ends quietly: the height comes before, then it lets the crowd down step by step
## and never drops them.
func _judge_landing(programme: ShowProgramme) -> void:
	var turn: int = int(programme.quiet_from / STEP)
	var steps: int = int(programme.seconds / STEP)
	var peak: float = 0.0
	var mean: float = 0.0
	var held: float = 0.0
	for step: int in turn:
		peak = maxf(peak, curve[step])
		mean += minf(curve[step] / 0.55, 1.0) / float(turn)
	for step: int in range(turn, steps):
		held += minf(curve[step] / 0.2, 1.0) / float(steps - turn)
	var last: float = curve[steps - 1]
	var landed: bool = held > 0.7 and last > 0.05 and last < peak * 0.75
	notes.append(Note.new(programme.seconds, Rule.SOFT_LANDING if landed else Rule.WEAK_END))
	var end: float = held * (1.0 if landed else 0.5)
	var sum: float = 0.34 * mean + 0.2 * peak + 0.34 * end + 0.12 * _variety(programme)
	score = clampi(roundi(100.0 * sum), 0, 100)
