class_name OpenNight
extends RefCounted
## A show in the open bay: where, how long, with how many mortars, in which season, and the
## shells and the programme for it. It carries its shells with it, so it can be sent to somebody
## who does not have them.

const LENGTHS: PackedFloat32Array = [30.0, 60.0, 90.0, 120.0]
const LEAST_MORTARS: int = 3
## Evenings of the story whose weather each season has.
const SEASONS: PackedInt32Array = [4, 20, 32, 44]
const SEASON_KEYS: PackedStringArray = [
	"SEASON_AUTUMN", "SEASON_WINTER", "SEASON_SPRING", "SEASON_SUMMER"
]
const PLACE_KEYS: PackedStringArray = [
	"PLACE_PIER", "PLACE_BEACH", "PLACE_BOAT", "PLACE_MOLE", "PLACE_CASTLE", "PLACE_HILL"
]
## Entries and shells for every second, as in the largest night of the story.
const CUES_A_SECOND: float = 0.92
const SHELLS_A_SECOND: float = 2.34

var title: int = 0
var place: Shows.Place = Shows.Place.PIER
## Index into LENGTHS.
var length: int = 1
var mortars: int = 5
## Index into SEASONS.
var season: int = 3
var shells: Array[Recipe] = []
var cues: Array[ShowProgramme.Cue] = []


## An empty board of this night.
func programme() -> ShowProgramme:
	var seconds: float = LENGTHS[length]
	return ShowProgramme.new(
		seconds, mortars, roundi(seconds * CUES_A_SECOND), roundi(seconds * SHELLS_A_SECOND)
	)


## Keeps what hangs on a board, with only those shells that it needs.
func take(board: ShowProgramme, box: Array[Recipe]) -> void:
	shells.clear()
	cues.clear()
	var places: Dictionary[int, int] = {}
	for cue: ShowProgramme.Cue in board.cues:
		if not places.has(cue.recipe):
			places[cue.recipe] = shells.size()
			shells.append(box[cue.recipe])
		cues.append(ShowProgramme.Cue.new(places[cue.recipe], cue.at, cue.mortar, cue.volley))


func copy() -> OpenNight:
	var result: OpenNight = OpenNight.new()
	result.title = title
	result.place = place
	result.length = length
	result.mortars = mortars
	result.season = season
	result.shells = shells.duplicate()
	result.cues = cues.duplicate()
	return result
