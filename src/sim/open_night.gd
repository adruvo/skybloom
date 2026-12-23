class_name OpenNight
extends RefCounted
## A show in the open bay: where, how long, with how many mortars, in which season, and the
## shells and the programme for it. It carries its shells with it, so it can be sent to somebody
## who does not have them. A show of the story is one too, with the board it was made for.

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
## Evenings of the story in one season.
const SEASON_LONG: int = 12

var title: int = 0
var place: Shows.Place = Shows.Place.PIER
## Index into LENGTHS.
var length: int = 1
var mortars: int = 5
## Index into SEASONS.
var season: int = 3
## Seconds a mortar needs between two shells.
var reload: float = ShowProgramme.RELOAD
## The show of the story that this was, see Shows. "" for all others. It decides over place,
## length and season then.
var story: String = ""
var shells: Array[Recipe] = []
var cues: Array[ShowProgramme.Cue] = []


## An empty board of this night.
func programme() -> ShowProgramme:
	var result: ShowProgramme = _own_board(LENGTHS[length])
	if not story.is_empty():
		result = Shows.programme(story)
		result.mortars = mortars
	result.reload = reload
	return result


func _own_board(seconds: float) -> ShowProgramme:
	return ShowProgramme.new(
		seconds, mortars, roundi(seconds * CUES_A_SECOND), roundi(seconds * SHELLS_A_SECOND)
	)


func name_key() -> String:
	return Recipe.title_key(title) if story.is_empty() else Shows.text_key(story, "TITLE")


## The evening of the story whose weather it has.
func weather_evening() -> int:
	return SEASONS[season] if story.is_empty() else Calendar.evening_of(story)


## Makes it a show of the story: what that night was like comes from there.
func belongs_to(show: String) -> void:
	story = show
	place = Shows.place(show)
	@warning_ignore("integer_division")
	season = Calendar.evening_of(show) / SEASON_LONG


## The same show as one of the player's own, on the shortest board that takes all of it. Rules of
## that one night in the story do not come along.
func as_own() -> OpenNight:
	var result: OpenNight = copy()
	if story.is_empty():
		return result
	result.story = ""
	var together: int = 0
	for cue: ShowProgramme.Cue in cues:
		together += cue.volley
	for index: int in range(LENGTHS.size() - 1, -1, -1):
		var board: ShowProgramme = result._own_board(LENGTHS[index])
		var is_long: bool = LENGTHS[index] >= Shows.programme(story).seconds
		if is_long and board.most_cues >= cues.size() and board.most_shells >= together:
			result.length = index
	return result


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
	result.reload = reload
	result.story = story
	result.shells = shells.duplicate()
	result.cues = cues.duplicate()
	return result
