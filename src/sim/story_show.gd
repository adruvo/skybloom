class_name StoryShow
extends RefCounted
## A show night of the story as it was played: the programme with its shells, what the town gave for
## it, and the hand that fired it. The save file only says which shells of the story flew, not what
## is in them, so twelve of these together are smaller than one shell.

## Fewer numbers than this do not make a hand, see Campaign.show_hand.
const HAND_PARTS: int = 3

var night: OpenNight = OpenNight.new()
var score: int = 0
var by_hand: bool = false
## Shells that the hand sent up on time.
var hits: int = 0
## Seconds around a cue in which a press belonged to it.
var window: float = ShowRun.WINDOW
## Seconds after its moment at which every entry of the programme went up. Empty when the board
## fired by itself, and for shows from before this was written down.
var late: PackedFloat32Array = PackedFloat32Array()


## The show of tonight. run is null when only its plan is left.
static func of(story: Campaign, run: ShowRun) -> StoryShow:
	var result: StoryShow = StoryShow.new()
	result.night.belongs_to(story.show_id())
	result.night.mortars = story.programme.mortars
	result.night.reload = story.programme.reload
	result.night.take(story.programme, story.show_recipes())
	result.score = story.show_score
	result.by_hand = story.show_hand.size() == HAND_PARTS
	if result.by_hand:
		result.hits = story.show_hand[0]
	if result.by_hand and run != null:
		result.window = run.window
		result.late = run.lateness(story.programme)
	return result


func title_key() -> String:
	return night.name_key()


## Entries of the programme: as often as this the button was wanted.
func presses() -> int:
	return night.cues.size()


## The night once more, with every shell leaving when it left.
func run() -> ShowRun:
	var board: ShowProgramme = _board()
	var result: ShowRun = ShowRun.new(board, night.shells, by_hand and not late.is_empty())
	result.window = window
	result.recall(board, late)
	return result


func tape() -> ShowTape:
	return ShowTape.of_run(run(), _board(), night.shells, night.place)


func _board() -> ShowProgramme:
	var result: ShowProgramme = night.programme()
	result.cues = night.cues
	return result


## story is where the shells come from.
func to_dict(story: Array[Recipe]) -> Dictionary:
	var shells: Array = []
	for recipe: Recipe in night.shells:
		var number: int = story.find(recipe)
		shells.append(recipe.wish_id if number < 0 else str(number))
	var result: Dictionary = _board().to_dict()
	result.merge({"shells": shells, "mortars": night.mortars, "reload": night.reload})
	result.merge({"score": score, "by_hand": by_hand})
	if by_hand:
		result.merge({"hits": hits, "window": window, "late": Array(late)})
	return result


## Null when nothing of it can be read.
static func from_dict(id: String, data: Dictionary, story: Array[Recipe]) -> StoryShow:
	var result: StoryShow = StoryShow.new()
	var usual: ShowProgramme = Shows.programme(id)
	result.night.belongs_to(id)
	result.night.mortars = clampi(Fields.whole(data, "mortars"), usual.mortars, Shows.MOST_MORTARS)
	result.night.reload = clampf(
		Fields.number(data, "reload"), ShowProgramme.LEAST_RELOAD, ShowProgramme.RELOAD
	)
	for word: String in Fields.words(data, "shells"):
		var recipe: Recipe = _find(word, story)
		if recipe == null:
			return null
		result.night.shells.append(recipe)
	var board: ShowProgramme = result.night.programme()
	board.read(data, result.night.shells.size())
	if board.cues.is_empty():
		return null
	result.night.cues = board.cues
	result.score = clampi(Fields.whole(data, "score"), 0, 100)
	result.by_hand = Fields.flag(data, "by_hand")
	if result.by_hand:
		result._read_hand(data)
	return result


func _read_hand(data: Dictionary) -> void:
	hits = clampi(Fields.whole(data, "hits"), 0, presses())
	window = clampf(Fields.number(data, "window"), ShowRun.WINDOW, ShowRun.WINDOW * 2.0)
	var times: Array = Fields.list(data, "late")
	if times.size() != presses():
		return
	for time: Variant in times:
		late.append(clampf(Fields.to_float(time), -window, window))


static func _find(word: String, story: Array[Recipe]) -> Recipe:
	if word.is_valid_int():
		var number: int = word.to_int()
		return story[number] if number >= 0 and number < story.size() else null
	return TownStock.find(word)
