class_name Beacon
extends RefCounted
## The lamp of the lighthouse on a show night, as a function of time and of the shells that flew.
## The running show, the replay and the open bay all ask this, so they cannot disagree.

## LIT: as on every night. CLEANED: Oda sits in the lens with a cloth, and there is no lighthouse
## all evening. SILENT: "The lighthouse goes out at the first shell and on again at the first
## bang."
enum Rule { LIT, CLEANED, SILENT }

## A lamp that size cools slowly and is lit with a switch.
const SECONDS_TO_GO_OUT: float = 1.8
const SECONDS_TO_LIGHT: float = 0.5
## "The lighthouse is getting a new lamp. Three nights without a light."
const DARK_EVENINGS: int = 3
## Phases of an evening on which a show is fired.
const SHOW_NIGHT: Array[Campaign.Phase] = [
	Campaign.Phase.SHOW_PLAN, Campaign.Phase.SHOW_RUN, Campaign.Phase.SHOW_RESULT
]

var _rule: Rule
var _first_shell: float = INF
var _first_bang: float = INF


func _init(rule: Rule) -> void:
	_rule = rule


## A shell has left its mortar. The order does not matter.
func note(launched: float, opens: float, loudness: float) -> void:
	_first_shell = minf(_first_shell, launched)
	if loudness > ShowProgramme.SILENT:
		_first_bang = minf(_first_bang, opens)


## 1 lit, 0 dark.
func light_at(time: float) -> float:
	if _rule == Rule.LIT:
		return 1.0
	if _rule == Rule.CLEANED:
		return 0.0
	var going_out: float = 1.0 - (time - _first_shell) / SECONDS_TO_GO_OUT
	var coming_on: float = (time - _first_bang) / SECONDS_TO_LIGHT
	return clampf(maxf(going_out, coming_on), 0.0, 1.0)


## The lamp outside the show itself.
static func tonight(story: Campaign) -> float:
	if story.is_open_bay():
		return 1.0
	if story.evening < DARK_EVENINGS:
		return 0.0
	# "At half past ten she lit the lamp again": when the last shell is out.
	var is_dark: bool = story.phase in [Campaign.Phase.SHOW_PLAN, Campaign.Phase.SHOW_RUN]
	return 0.0 if is_dark and Shows.beacon(story.show_id()) == Rule.CLEANED else 1.0
