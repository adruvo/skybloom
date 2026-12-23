class_name Campaign
extends RefCounted
## The story so far and the rules that move it on. Everything here is saved, so the game
## can stop and come back at any moment.

signal moved
## Something worth saving has changed, but the phase is the same.
signal touched

enum Phase {
	PAGE,
	VISIT,
	BENCH,
	REACTION,
	SHOP,
	SHOW_PLAN,
	SHOW_RUN,
	SHOW_RESULT,
	WEEK_END,
	ENDING,
	CREDITS,
	## The place everything starts from in the open bay, see OpenBay.
	BAY,
}

const START_MONEY: int = 80
## A show pays this much of its fee whatever happens, and this much more for a full score.
const LEAST_SHOW_PAY: float = 0.5
const SCORE_PAY: float = 0.35

## Stars of the plain shell that stands in for an earlier commission nobody answered.
const FALLBACK_STARS: int = 40

var phase: Phase = Phase.PAGE
var evening: int = 0
## Index into the visits of the evening.
var visit: int = 0
var money: int = START_MONEY
var reputation: int = 0
var stock: Stock = Stock.new()
## Names of what was bought and stays, see Goods.
var goods: PackedStringArray = PackedStringArray()
## What was bought since the door of the store opened. It can be given back until it closes.
var receipt: Array[Till.Purchase] = []
## An earlier wish from the nail that is on the bench once more, "" for the one of the visit.
var again: String = ""
## What the last delivery brought in.
var gained_money: int = 0
var gained_name: int = 0
var bench: BenchState
var coach: BenchCoach = BenchCoach.new()
var recipes: Array[Recipe] = []
## Notebook lines the player has found: keys of what a customer's word meant.
var notes: PackedStringArray = PackedStringArray()
var verdicts: Dictionary[String, Verdict] = {}
var programme: ShowProgramme
## How tonight's show is run. Chosen at the board, not saved.
var by_hand: bool = false
var show_score: int = 0
var show_money: int = 0
## By your hand: shells on time, all shells, crowns for it. Empty when the board fired alone.
var show_hand: PackedInt32Array = PackedInt32Array()
## Score of every show that was played, by id. Left out ones are missing.
var shows: Dictionary[String, int] = {}
## The same shows whole, to be seen again and sent to somebody. A show from before they were kept
## has only its score.
var kept: Dictionary[String, StoryShow] = {}

## Star families that can be had, for a smaller game; empty for all of them.
var families: PackedInt32Array = PackedInt32Array()
## The show of tonight as it flew, until another evening begins. Not saved.
var tape: ShowTape

var _town: Array[Recipe] = TownStock.recipes()
var _wish: Wish


func _init() -> void:
	stock.refill()
	bench = BenchState.new(stock)
	programme = Shows.programme("FIRST_LIGHT")


## The commission on the bench: the one of this visit or one from the nail. Null on an evening
## without customers.
func wish() -> Wish:
	var ids: PackedStringArray = Calendar.visits(evening)
	var id: String = again
	if again.is_empty():
		if visit >= ids.size():
			return null
		id = ids[visit]
	if _wish == null or _wish.id != id:
		_wish = commission(id)
	return _wish


## A wish as this story knows it: with the shell of an earlier evening when it asks for one.
func commission(id: String) -> Wish:
	var result: Wish = Wishes.find(id)
	if not result.earlier.is_empty():
		result.answered_with(_shell_for(result.earlier))
	return result


func _shell_for(wish_id: String) -> ShellDesign:
	for index: int in range(recipes.size() - 1, -1, -1):
		if recipes[index].wish_id == wish_id:
			return recipes[index].design
	return ShellDesign.ball(Casings.Id.THREE, Catalogue.FREE_KINDS[0], FALLBACK_STARS)


## Wishes that were not met. They hang on a nail by the hatch and can be made again.
func nail() -> PackedStringArray:
	var result: PackedStringArray = PackedStringArray()
	for id: String in verdicts:
		if verdicts[id].mood() >= Verdict.Mood.KIND:
			result.append(id)
	return result


## Takes a slip from the nail before the evening begins.
func try_again(id: String) -> bool:
	if phase != Phase.PAGE or not nail().has(id):
		return false
	again = id
	_open_bench()
	phase = Phase.BENCH
	moved.emit()
	return true


## True when the shell on the bench can be left alone without disappointing anybody.
func can_put_back() -> bool:
	return phase == Phase.BENCH and not again.is_empty()


## Hangs the slip back without another shell.
func put_back() -> bool:
	if not can_put_back():
		return false
	if wish().old_shell != null:
		# Its parts were put on the shelf for the repair and leave with the slip.
		stock.take(wish().old_shell)
	again = ""
	phase = Phase.PAGE
	moved.emit()
	return true


## Moves from a page, a visit or a result to what comes next.
func go_on() -> void:
	match phase:
		Phase.PAGE:
			if show_id().is_empty():
				phase = Phase.VISIT
			else:
				_open_board()
		Phase.VISIT:
			_open_bench()
			phase = Phase.BENCH
		Phase.REACTION when not again.is_empty():
			again = ""
			phase = Phase.PAGE
		Phase.REACTION:
			visit += 1
			var more: bool = visit < Calendar.visits(evening).size()
			phase = Phase.VISIT if more else Phase.SHOP
		Phase.SHOP:
			_next_evening()
		Phase.SHOW_PLAN:
			if programme.cues.is_empty():
				return
			phase = Phase.SHOW_RUN
		Phase.SHOW_RESULT:
			phase = Phase.WEEK_END
		Phase.WEEK_END when Calendar.is_last(evening):
			phase = Phase.ENDING
		Phase.WEEK_END:
			_next_evening()
		Phase.ENDING:
			phase = Phase.CREDITS
		_:
			return
	moved.emit()


## Id of tonight's show, "" on other evenings.
func show_id() -> String:
	return Calendar.show_of(evening)


## Where tonight's show is fired from.
func show_place() -> Shows.Place:
	return Shows.place(show_id())


func can_skip_show() -> bool:
	return Shows.is_optional(show_id())


## Whether this is the bay after the story, where nobody pays and nothing runs out.
func is_open_bay() -> bool:
	return false


## The evening of the story whose weather it is.
func weather_evening() -> int:
	return evening


## What can go into tonight's show: every shell that was delivered, then the stock of the
## town, without those that are too loud for the night. Entries of a programme count in this
## list.
func show_recipes() -> Array[Recipe]:
	var night: String = show_id()
	if night.is_empty() or not Shows.is_choosy(night):
		return recipes + _town
	var loudest: float = Shows.loudest(night)
	var softest: float = Shows.softest(night)
	var result: Array[Recipe] = []
	ShellMeasure.all(recipes + _town)
	for recipe: Recipe in recipes + _town:
		var loudness: float = recipe.traits().loudness
		if loudness <= loudest and loudness >= softest:
			result.append(recipe)
	return result


## The repeats the brass wheel knows.
func folds() -> PackedInt32Array:
	var has_disc: bool = helped_by(Keepsakes.Effect.ALL_FOLDS) > 0.0
	return BenchState.ALL_FOLDS if has_disc else BenchState.FOLDS


## Small shells that can go into a big one: those that were made in the smallest casing, the
## newest first, then the ones of the town.
func small_shells() -> Array[Recipe]:
	var result: Array[Recipe] = []
	if evening < Catalogue.TOOL_EVENING[Catalogue.Tool.SHELL]:
		return result
	for recipe: Recipe in recipes:
		if recipe.design.casing == Casings.Id.THREE:
			result.push_front(recipe)
	return result + _town


func has(good: Goods.Id) -> bool:
	return goods.has(Goods.name_of(good))


## Leaves an optional show out. The week ends without it.
func skip_show() -> bool:
	if phase != Phase.SHOW_PLAN or not can_skip_show():
		return false
	phase = Phase.WEEK_END
	moved.emit()
	return true


func helped_by(effect: Keepsakes.Effect) -> float:
	return Keepsakes.total(verdicts, effect)


## Kinds of stars that lie on the bench: what is on the shelf, in the order of the store.
func bench_kinds() -> Array[int]:
	var result: Array[int] = []
	for kind: int in Catalogue.kinds(evening, families):
		if bench.stock.star_count(kind) > 0:
			result.append(kind)
	for kind: int in bench.stock.stars:
		if bench.stock.star_count(kind) > 0 and not result.has(kind):
			result.append(kind)
	return result


## What the wish would make of the shell on the bench. Costs nothing: a test flight over
## the bay is part of the craft.
func try_out() -> Verdict:
	return WishJudge.judge(wish(), BloomAnalyser.measure(BloomBuilder.build(bench.design)))


func can_deliver() -> bool:
	return (
		phase == Phase.BENCH
		and bench.step == BenchState.Step.READY
		and bench.stock.covers(bench.design)
	)


## Hands the shell over. Stock is used, the customer pays, the notebook remembers.
func deliver() -> Verdict:
	if not can_deliver():
		return null
	var asked: Wish = wish()
	var recipe: Recipe = Recipe.new(asked.id, bench.design.copy(), 0.0)
	var verdict: Verdict = WishJudge.judge(asked, recipe.traits())
	recipe.total = verdict.total
	bench.stock.take(recipe.design)
	bench.stock = stock
	recipes.append(recipe)
	_settle(asked.id, verdict)
	learn(asked)
	phase = Phase.REACTION
	moved.emit()
	return verdict


## What the last shell was to the one who asked. The best one so far is in verdicts.
func answer() -> Verdict:
	return WishJudge.judge(wish(), recipes[-1].traits())


## Pays for a wish. For one from the nail only what is better than the first time.
func _settle(id: String, verdict: Verdict) -> void:
	gained_money = verdict.money
	gained_name = verdict.reputation
	if not again.is_empty():
		gained_money = maxi(verdict.money - verdicts[id].money, 0)
		gained_name = maxi(verdict.reputation - verdicts[id].reputation, 0)
	if again.is_empty() or verdict.total > verdicts[id].total:
		verdicts[id] = verdict
	money += gained_money
	gained_name = maxi(gained_name, -reputation)
	reputation += gained_name


## Once a shell has flown for somebody, their words make sense.
func learn(asked: Wish) -> void:
	for index: int in asked.traits.size():
		var key: String = asked.note_key(index)
		if not notes.has(key):
			notes.append(key)


## The show is over: score from the curve, pay and a bonus for firing by hand.
func finish_show(run: ShowRun) -> void:
	if phase != Phase.SHOW_RUN:
		return
	show_score = Excitement.of(programme, show_recipes()).score
	var share: float = LEAST_SHOW_PAY + float(show_score) / 100.0 * SCORE_PAY
	var extra: float = helped_by(Keepsakes.Effect.SHOW_PAY)
	var fee: float = float(Shows.pay(show_id())) * share
	show_hand.clear()
	show_money = roundi(fee * (1.0 + extra))
	if run.by_hand:
		var skill: float = run.bonus() + helped_by(Keepsakes.Effect.MORE_BONUS) * run.exactness()
		show_hand = PackedInt32Array([run.hits(), run.shots.size(), roundi(fee * skill)])
		show_money += show_hand[2]
	shows[show_id()] = show_score
	money += show_money
	reputation += roundi(float(show_score) / 10.0)
	kept[show_id()] = StoryShow.of(self, run)
	tape = ShowTape.of_run(run, programme, show_recipes(), show_place())
	phase = Phase.SHOW_RESULT
	moved.emit()


## Back to the board after the show, to try another programme. Nothing is paid twice.
func plan_again() -> void:
	if phase != Phase.SHOW_RESULT:
		return
	money -= show_money
	reputation -= roundi(float(show_score) / 10.0)
	show_money = 0
	show_score = 0
	shows.erase(show_id())
	kept.erase(show_id())
	phase = Phase.SHOW_PLAN
	moved.emit()


func to_dict() -> Dictionary:
	return CampaignSave.write(self)


static func from_dict(data: Dictionary) -> Campaign:
	return CampaignSave.read(data)


## The bench is cleared for what this customer brought.
func _open_bench() -> void:
	var asked: Wish = wish()
	bench.stock = stock if asked.tin == null else asked.tin
	bench.open()
	bench.sheets = sheets_at_once()
	if asked.old_shell != null:
		# The parts of the old shell go on the shelf and leave again inside it.
		var parts: Dictionary[int, int] = asked.old_shell.used()
		for kind: int in parts:
			stock.add_stars(kind, parts[kind])
		stock.add_casings(asked.old_shell.casing, 1)
		bench.open(asked.old_shell)


func _open_board() -> void:
	programme = new_programme()
	show_score = 0
	show_money = 0
	phase = Phase.SHOW_PLAN


## The board of tonight with everything that people have built for it.
func new_programme() -> ShowProgramme:
	var result: ShowProgramme = Shows.programme(show_id())
	result.mortars += roundi(helped_by(Keepsakes.Effect.MORTAR))
	result.mortars += int(has(Goods.Id.SIXTH_MORTAR)) + int(has(Goods.Id.SEVENTH_MORTAR))
	result.mortars = mini(result.mortars, Shows.MOST_MORTARS)
	# Measuring every shell takes time, and after the result nobody lays anything any more.
	if result.has_quiet_part() and phase <= Phase.SHOW_RESULT:
		ShellMeasure.all(show_recipes())
		for recipe: Recipe in show_recipes():
			result.loudness.append(recipe.traits().loudness)
	result.reload -= helped_by(Keepsakes.Effect.FASTER_RELOAD)
	return result


## Sheets of paper that one turn of the shell takes up.
func sheets_at_once() -> int:
	if has(Goods.Id.WINDER):
		return ShellDesign.MAX_WRAPS
	return 1 + roundi(helped_by(Keepsakes.Effect.DOUBLE_WRAP))


func _next_evening() -> void:
	evening = mini(evening + 1, Calendar.size() - 1)
	visit = 0
	programme = Shows.programme("FIRST_LIGHT")
	stock.refill(Catalogue.free_casings(evening))
	_bring_supplies()
	phase = Phase.PAGE


## What comes in every evening because somebody left something here.
func _bring_supplies() -> void:
	var more: int = roundi(helped_by(Keepsakes.Effect.FREE_STARS))
	for kind: int in Catalogue.FREE_KINDS:
		var level: int = Catalogue.FREE_STARS + more
		stock.stars[kind] = maxi(stock.star_count(kind), level)
	if helped_by(Keepsakes.Effect.FREE_CASING) > 0.0:
		stock.casings[Casings.Id.FOUR] = maxi(stock.casing_count(Casings.Id.FOUR), 1)
