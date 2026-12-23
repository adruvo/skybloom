class_name Feats
extends RefCounted
## The thirty-two things Steam may remember. Every one is read from what a story or the open bay
## already holds, so an older save gets its due as well. None needs many hours of the same, and
## what is not done in the story can be done in the open bay, where all parts are. Names, texts and
## pictures: store/achievements.csv.

const FIRST_BLOOM: String = "ACH_FIRST_BLOOM"
const FIRST_SHOW: String = "ACH_FIRST_SHOW"
const AUTUMN: String = "ACH_AUTUMN"
const WINTER: String = "ACH_WINTER"
const SPRING: String = "ACH_SPRING"
const SUMMER: String = "ACH_SUMMER"
const MOVED: String = "ACH_MOVED"
const PRACTICE: String = "ACH_PRACTICE"
const HEART: String = "ACH_HEART"
const SPIRAL: String = "ACH_SPIRAL"
const LETTER: String = "ACH_LETTER"
const NO_MOULD: String = "ACH_NO_MOULD"
const FROM_BEHIND: String = "ACH_FROM_BEHIND"
const DOLL: String = "ACH_DOLL"
const THOUSAND: String = "ACH_THOUSAND"
const TWELVE_INCH: String = "ACH_TWELVE_INCH"
const WHISPER: String = "ACH_WHISPER"
const THUNDER: String = "ACH_THUNDER"
const TURNS: String = "ACH_TURNS"
const WATER: String = "ACH_WATER"
const SIXTY: String = "ACH_SIXTY"
const WHEEL: String = "ACH_WHEEL"
const BY_HAND: String = "ACH_BY_HAND"
const ANSWER: String = "ACH_ANSWER"
const THREE_HORNS: String = "ACH_THREE_HORNS"
const FULL_HOUSE: String = "ACH_FULL_HOUSE"
const SIX_PLACES: String = "ACH_SIX_PLACES"
const OPEN_BAY: String = "ACH_OPEN_BAY"
const THEME: String = "ACH_THEME"
const OWN_NIGHT: String = "ACH_OWN_NIGHT"
const POST_OUT: String = "ACH_POST_OUT"
const POST_IN: String = "ACH_POST_IN"

const ALL: PackedStringArray = [
	FIRST_BLOOM,
	FIRST_SHOW,
	AUTUMN,
	WINTER,
	SPRING,
	SUMMER,
	MOVED,
	PRACTICE,
	HEART,
	SPIRAL,
	LETTER,
	NO_MOULD,
	FROM_BEHIND,
	DOLL,
	THOUSAND,
	TWELVE_INCH,
	WHISPER,
	THUNDER,
	TURNS,
	WATER,
	SIXTY,
	WHEEL,
	BY_HAND,
	ANSWER,
	THREE_HORNS,
	FULL_HOUSE,
	SIX_PLACES,
	OPEN_BAY,
	THEME,
	OWN_NIGHT,
	POST_OUT,
	POST_IN,
]
## The show that ends each season.
const SEASONS: Dictionary[String, String] = {
	AUTUMN: "BOATS_COME_IN",
	WINTER: "LONGEST_NIGHT",
	SPRING: "THE_HILL",
	SUMMER: "MIDSUMMER",
}
const LETTERS: Array[BloomShape.Id] = [BloomShape.Id.LETTER_G, BloomShape.Id.LETTER_R]
## Figures the roll has no mould for.
const DRAWN: Array[BloomShape.Id] = [
	BloomShape.Id.CLOCK, BloomShape.Id.QUESTION, BloomShape.Id.LETTER_K
]
const BREAKS: int = 3
## Casimir rounds.
const NEARLY_THOUSAND: int = 900
## A whisper is a whole shell and not three stars.
const QUIET: float = 0.18
const WHOLE: int = 60
const LOUD: float = 0.85
const TURNED: float = 0.7
const NOT_BEFORE: float = 0.2
## Metres above the water.
const TOUCHES: float = 3.0
const ARMS: int = 5
const GREAT_SCORE: int = 90


## Everything that is true of this story or this bay now. Shells nobody has measured yet wait.
static func earned(of: Campaign) -> PackedStringArray:
	var result: PackedStringArray = PackedStringArray()
	for season: String in SEASONS:
		_add(result, season, of.shows.has(SEASONS[season]))
	_add(result, FIRST_SHOW, not of.shows.is_empty())
	for id: String in of.verdicts:
		_add(result, MOVED, of.verdicts[id].mood() == Verdict.Mood.MOVED)
	for recipe: Recipe in of.recipes:
		_add(result, FIRST_BLOOM, true)
		if recipe.is_measured():
			of_shell(result, recipe)
	for id: String in of.shows:
		_add(result, FULL_HOUSE, of.shows[id] >= GREAT_SCORE)
	if of.phase == Campaign.Phase.SHOW_RESULT:
		_of_tonight(result, of)
	_add(result, SIX_PLACES, _places(of).size() == Shows.Place.size())
	if of is OpenBay:
		var bay: OpenBay = of
		_add(result, OPEN_BAY, true)
		_add(result, THEME, not bay.met.is_empty())
		_add(result, OWN_NIGHT, not bay.book.nights.is_empty())
	return result


static func of_shell(result: PackedStringArray, recipe: Recipe) -> void:
	var traits: BloomTraits = recipe.traits()
	_add(result, HEART, traits.shape == BloomShape.Id.HEART)
	_add(result, SPIRAL, traits.shape == BloomShape.Id.SPIRAL)
	_add(result, LETTER, LETTERS.has(traits.shape))
	var is_for_ferry: bool = _is_for_ferry(traits)
	_add(result, NO_MOULD, DRAWN.has(traits.shape) and not is_for_ferry)
	_add(result, FROM_BEHIND, is_for_ferry)
	_add(result, DOLL, traits.openings >= BREAKS)
	_add(result, THOUSAND, traits.lights >= NEARLY_THOUSAND)
	_add(result, TWELVE_INCH, recipe.design.casing == Casings.Id.TWELVE)
	_add(result, WHISPER, traits.loudness <= QUIET and traits.lights >= WHOLE)
	_add(result, THUNDER, traits.loudness >= LOUD)
	_add(result, TURNS, _turns(traits))
	_add(result, WATER, traits.lowest <= TOUCHES)
	_add(result, SIXTY, traits.lights == WHOLE)
	_add(result, WHEEL, traits.clear_arms() >= ARMS)


static func _of_tonight(result: PackedStringArray, of: Campaign) -> void:
	_add(result, FIRST_SHOW, true)
	_add(result, FULL_HOUSE, of.show_score >= GREAT_SCORE)
	if of.tape == null:
		return
	_add(result, BY_HAND, of.tape.by_hand)
	_add(result, ANSWER, of.tape.answer != FinaleAnswer.Kind.NONE)
	_add(result, THREE_HORNS, of.tape.answer == FinaleAnswer.Kind.THREE)


## A letter there and none from the pier. A ring looks a little like a G from everywhere.
static func _is_for_ferry(traits: BloomTraits) -> bool:
	var is_plain: bool = LETTERS.has(traits.shape) or traits.shape == BloomShape.Id.RING
	return LETTERS.has(traits.shape_from_behind()) and not is_plain


## One colour gives way to another that was not there before.
static func _turns(traits: BloomTraits) -> bool:
	for colour: int in traits.late.size():
		if traits.late[colour] >= TURNED and traits.early[colour] <= NOT_BEFORE:
			return true
	return false


static func _places(of: Campaign) -> Dictionary[int, bool]:
	var result: Dictionary[int, bool] = {}
	for id: String in of.shows:
		result[Shows.place(id)] = true
	if of is OpenBay:
		var bay: OpenBay = of
		for place: int in bay.places:
			result[place] = true
	return result


static func _add(to: PackedStringArray, id: String, is_so: bool) -> void:
	if is_so and not to.has(id):
		to.append(id)
