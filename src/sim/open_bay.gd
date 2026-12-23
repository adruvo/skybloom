class_name OpenBay
extends Campaign
## The bay after the story: every part, every tool, every place, no money and nobody waiting. It
## answers the same questions as a campaign, so bench, board and show work in it as they are.
## The shells of the story are in the box too; they stay in the story and cannot be thrown away. So
## do its shows, which hang next to the player's own.

const PLENTY: int = 9999
const PLENTY_OF_CASINGS: int = 99
## Shells that can be kept.
const MOST_SHELLS: int = 120
## Families in the demo.
const DEMO_FAMILIES: PackedInt32Array = [
	StarFamilies.Id.PEONY, StarFamilies.Id.CHRYSANTHEMUM, StarFamilies.Id.WILLOW
]
## What comes along from the story.
const LEGACY: PackedStringArray = ["recipes", "verdicts", "comforts", "shows", "kept_shows"]
const DEMO_EVENING: int = Calendar.WEEK - 1

## The show on the board, and its place, length and season.
var night: OpenNight = OpenNight.new()
var book: NightBook = NightBook.new()
## Weeks whose theme was met, by number of the week.
var met: Array[int] = []
## Places a show has gone up from.
var places: Array[int] = []
var week: int = 0:
	set(value):
		week = value
		_wish = null
## True when only the demo has opened it so far. The full game keeps what is in it and opens it
## again after its own story.
var is_foretaste: bool = false
## True in the demo: fewer parts.
var is_small: bool = false
## What the last shell was to the theme of the week. Null when none was made since the door opened.
var last_verdict: Verdict
## The page that is open, kept while the bench or the board is in between.
var is_on_nights: bool = false

## Shells that were made in the story, and how the save file holds them.
var _guests: Array[Recipe] = []
var _story: Dictionary = {}


func _init(in_demo: bool = false) -> void:
	super()
	is_small = in_demo
	if is_small:
		families = DEMO_FAMILIES
	phase = Phase.BAY
	evening = DEMO_EVENING if is_small else Calendar.size() - 1
	coach = BenchCoach.from_dict(BenchCoach.knowing_all())
	_fill_up()
	night.length = 1
	programme = new_programme()


## What the save file needs so that the bay is open from now on: the shells of the story that
## has just ended, and the workshop as it looks by now. Own shells and shows stay.
static func opened_by(story: Campaign, before: Dictionary, in_demo: bool = false) -> Dictionary:
	var result: Dictionary = before.duplicate()
	var whole: Dictionary = story.to_dict()
	var legacy: Dictionary = {}
	for key: String in LEGACY:
		legacy[key] = whole[key]
	result["story"] = legacy
	result["foretaste"] = in_demo and (before.is_empty() or Fields.flag(before, "foretaste"))
	return result


## Whether a save file lets the player in.
static func is_open(data: Dictionary, in_demo: bool) -> bool:
	return not data.is_empty() and (in_demo or not Fields.flag(data, "foretaste"))


## Whether the story in it still lacks its shows, because an earlier version of the game has put it
## there. Then it is worth asking the story once more, as long as it is the same one.
static func lacks_shows(data: Dictionary) -> bool:
	return not data.is_empty() and not Fields.table(data, "story").has("kept_shows")


## The shows of the story that can be seen again, in the order in which they were played.
func story_shows() -> Array[StoryShow]:
	var result: Array[StoryShow] = []
	for evening_of_it: int in Calendar.size():
		var id: String = Calendar.show_of(evening_of_it)
		if kept.has(id):
			result.append(kept[id])
	return result


## Whether something is missing there which was played before the game began to keep it. Every
## story has a first show, and one that was left out has no score.
func has_lost_shows() -> bool:
	return not _story.is_empty() and (kept.is_empty() or kept.size() < shows.size())


## Lets the shells of a story into the box and hangs its keepsakes on the wall.
func _invite(legacy: Dictionary) -> void:
	_story = legacy
	var story: Campaign = Campaign.from_dict(legacy)
	_guests = story.recipes
	verdicts = story.verdicts
	goods = story.goods
	shows = story.shows
	kept = story.kept


func is_open_bay() -> bool:
	return true


func wish() -> Wish:
	if _wish == null:
		_wish = Themes.find(Themes.of_week(week, is_small))
	return _wish


## Shells of the box: own ones first, the latest at the front, then those of the story.
func box() -> Array[Recipe]:
	var result: Array[Recipe] = recipes.duplicate()
	result.reverse()
	return result + _guests


func show_recipes() -> Array[Recipe]:
	return box() + _town


func bench_kinds() -> Array[int]:
	return Catalogue.kinds(evening, families)


## Every machine is there. The mortars belong to the night, see OpenNight.
func show_id() -> String:
	return "OPEN"


func has(good: Goods.Id) -> bool:
	return Goods.group(good) != Goods.Group.COMFORT


func helped_by(effect: Keepsakes.Effect) -> float:
	return float(int(effect in [Keepsakes.Effect.ALL_FOLDS, Keepsakes.Effect.NUMBERS]))


func show_place() -> Shows.Place:
	return night.place


func can_skip_show() -> bool:
	return true


func weather_evening() -> int:
	return OpenNight.SEASONS[night.season]


## An empty bench, or a shell of the box on it, to see how it was made and make another one.
func make_shell(from: ShellDesign = null) -> void:
	if phase != Phase.BAY:
		return
	_fill_up()
	BenchSetup.open(self)
	if from != null:
		bench.load_design(from)
	phase = Phase.BENCH
	moved.emit()


## Into the box with it. Theme or not, there is no wrong shell here.
func deliver() -> Verdict:
	if not can_deliver():
		return null
	var recipe: Recipe = Recipe.new("", bench.design.copy(), 0.0)
	recipe.title = _free_title(recipe.design)
	last_verdict = WishJudge.judge(wish(), recipe.traits())
	if last_verdict.mood() == Verdict.Mood.MOVED and not met.has(week):
		met.append(week)
	_keep_shell(recipe)
	is_on_nights = false
	phase = Phase.BAY
	moved.emit()
	return last_verdict


func can_put_back() -> bool:
	return phase == Phase.BENCH


## Back without a shell.
func put_back() -> bool:
	if not can_put_back():
		return false
	last_verdict = null
	phase = Phase.BAY
	moved.emit()
	return true


## False when the box is full.
func _keep_shell(recipe: Recipe) -> bool:
	if recipes.size() >= MOST_SHELLS:
		return false
	recipes.append(recipe)
	return true


## A shell from somebody else. It belongs to the player from now on, under the name it came with
## when it had one of its own. Null when the box is full.
func take_in(recipe: Recipe) -> Recipe:
	var own: Recipe = Recipe.new("", recipe.design, 0.0)
	own.title = recipe.title if recipe.wish_id.is_empty() else _free_title(recipe.design)
	return own if _keep_shell(own) else null


## Takes an own shell out for good. Shows that were kept have their own copy of it.
func throw_away(recipe: Recipe) -> void:
	_from_board()
	recipes.erase(recipe)
	_onto_board()


func plan_show() -> void:
	if phase != Phase.BAY:
		return
	_onto_board()
	phase = Phase.SHOW_PLAN
	moved.emit()


## Another place, length or number of mortars. What no longer fits falls off the board.
func change_night(place: Shows.Place, length: int, mortars: int, season: int) -> void:
	_from_board()
	night.place = place
	night.length = length
	night.mortars = mortars
	night.season = season
	_onto_board()


func new_programme() -> ShowProgramme:
	return night.programme()


func skip_show() -> bool:
	if phase != Phase.SHOW_PLAN:
		return false
	_from_board()
	phase = Phase.BAY
	moved.emit()
	return true


## Nobody pays. The town still says what it thought.
func finish_show(run: ShowRun) -> void:
	if phase != Phase.SHOW_RUN:
		return
	show_score = Excitement.of(programme, show_recipes()).score
	tape = ShowTape.of_run(run, programme, show_recipes(), show_place())
	if not places.has(show_place()):
		places.append(show_place())
	_from_board()
	phase = Phase.SHOW_RESULT
	moved.emit()


func plan_again() -> void:
	if phase == Phase.SHOW_RESULT:
		phase = Phase.SHOW_PLAN
		moved.emit()


func go_on() -> void:
	if phase == Phase.SHOW_PLAN and not programme.cues.is_empty():
		phase = Phase.SHOW_RUN
	elif phase == Phase.SHOW_RESULT:
		phase = Phase.BAY
	else:
		return
	moved.emit()


## Puts the show on the board away. False when there is no room for another one.
func keep_night() -> bool:
	_from_board()
	if night.cues.is_empty():
		return false
	var copy: OpenNight = night.copy()
	copy.title = (book.nights.size() * 7 + night.shells[0].title) % Recipe.TITLES
	return book.add(copy)


## Hangs another show on the board: a kept one, one of the story, one that somebody sent, or an
## empty one. Shells that came with it and are not in the box go into it, as far as there is room.
func hang(other: OpenNight) -> void:
	night = other.as_own()
	_borrow(night.shells)
	_onto_board()


func _borrow(shells: Array[Recipe]) -> void:
	var known: Dictionary[int, bool] = {}
	for recipe: Recipe in show_recipes():
		known[recipe.design.fingerprint()] = true
	for recipe: Recipe in shells:
		if not known.has(recipe.design.fingerprint()):
			_keep_shell(recipe)


## The board keeps numbers of shells, and those change with the box. So the night remembers the
## shells themselves whenever something happens to the box.
func _from_board() -> void:
	night.take(programme, show_recipes())


func _onto_board() -> void:
	programme = new_programme()
	var places: Dictionary[int, int] = {}
	var all: Array[Recipe] = show_recipes()
	for index: int in range(all.size() - 1, -1, -1):
		places[all[index].design.fingerprint()] = index
	for cue: ShowProgramme.Cue in night.cues:
		var place: int = places.get(night.shells[cue.recipe].design.fingerprint(), -1)
		if place >= 0 and cue.at <= programme.seconds:
			programme.add(place, cue.at, mini(cue.mortar, night.mortars - 1), cue.volley)


func _fill_up() -> void:
	for kind: int in bench_kinds():
		stock.stars[kind] = PLENTY
	for casing: int in Catalogue.casings(evening):
		stock.casings[casing] = PLENTY_OF_CASINGS


## A name that no other shell of the box has, chosen by the shell itself.
func _free_title(design: ShellDesign) -> int:
	var taken: Dictionary[int, bool] = {}
	for recipe: Recipe in recipes:
		taken[recipe.title] = true
	var first: int = posmod(design.fingerprint(), Recipe.TITLES)
	for step: int in Recipe.TITLES:
		if not taken.has((first + step) % Recipe.TITLES):
			return (first + step) % Recipe.TITLES
	return first


func to_dict() -> Dictionary:
	if phase == Phase.SHOW_PLAN:
		_from_board()
	var shells: Array = []
	for recipe: Recipe in recipes:
		shells.append(recipe.to_dict())
	return {
		"phase": Phase.BENCH if phase == Phase.BENCH else Phase.BAY,
		"bench": bench.to_dict(),
		"shells": shells,
		"night": "" if night.cues.is_empty() else ShareCode.of_show(night),
		"nights": book.to_codes(),
		"met": met,
		"places": places,
		"story": _story,
		"foretaste": is_foretaste,
	}


## Reads what to_dict wrote. A show is stored as its code, so a damaged one is simply missing.
static func open(data: Dictionary, in_demo: bool) -> OpenBay:
	var result: OpenBay = OpenBay.new(in_demo)
	result._invite(Fields.table(data, "story"))
	result.is_foretaste = Fields.flag(data, "foretaste")
	for row: Variant in Fields.list(data, "shells"):
		if row is Dictionary and result.recipes.size() < MOST_SHELLS:
			var stored: Dictionary = row
			var recipe: Recipe = Recipe.from_dict(stored)
			if not recipe.design.is_empty():
				result.recipes.append(recipe)
	result.book.read(Fields.words(data, "nights"))
	var last: OpenNight = ShareCode.read(Fields.text(data, "night")).show
	if last != null:
		result.night = last
	for number: Variant in Fields.list(data, "met"):
		result.met.append(Fields.to_int(number))
	for number: Variant in Fields.list(data, "places"):
		result.places.append(Fields.to_int(number))
	if Fields.whole(data, "phase") == Phase.BENCH:
		result.phase = Phase.BENCH
		result.bench.read(Fields.table(data, "bench"))
	BenchSetup.equip(result)
	return result
