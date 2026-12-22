class_name Campaign
extends RefCounted
## The story so far and the rules that move it on. Everything here is saved, so the game
## can stop and come back at any moment.

signal moved

enum Phase { PAGE, VISIT, BENCH, REACTION, SHOP, SHOW_PLAN, SHOW_RUN, SHOW_RESULT, WEEK_END }

const START_MONEY: int = 80
## A show pays this much of its fee whatever happens, and this much more for a full score.
const LEAST_SHOW_PAY: float = 0.5
const SCORE_PAY: float = 0.35

var phase: Phase = Phase.PAGE
var evening: int = 0
## Index into the visits of the evening.
var visit: int = 0
var money: int = START_MONEY
var reputation: int = 0
var stock: Stock = Stock.new()
## Names of what was bought to make the workshop comfortable.
var comforts: PackedStringArray = PackedStringArray()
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
## Score of every show that was played, by id. Left out ones are missing.
var shows: Dictionary[String, int] = {}

var _town: Array[Recipe] = TownStock.recipes()


func _init() -> void:
	stock.refill()
	bench = BenchState.new(stock)
	programme = Shows.programme("FIRST_LIGHT")


## The commission of this visit, or null on an evening without customers.
func wish() -> Wish:
	var ids: PackedStringArray = Calendar.visits(evening)
	return Wishes.find(ids[visit]) if visit < ids.size() else null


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
		Phase.WEEK_END:
			if Calendar.is_last(evening):
				return
			_next_evening()
		_:
			return
	moved.emit()


## Id of tonight's show, "" on other evenings.
func show_id() -> String:
	return Calendar.show_of(evening)


## What can go into tonight's show: every shell that was delivered, then the stock of the
## town, without those that are too loud for the night. Entries of a programme count in this
## list.
func show_recipes() -> Array[Recipe]:
	var loudest: float = 1.0 if show_id().is_empty() else Shows.loudest(show_id())
	var result: Array[Recipe] = []
	for recipe: Recipe in recipes + _town:
		if loudest >= 1.0 or recipe.traits().loudness <= loudest:
			result.append(recipe)
	return result


## Leaves an optional show out. The week ends without it.
func skip_show() -> bool:
	if phase != Phase.SHOW_PLAN or not Shows.is_optional(show_id()):
		return false
	phase = Phase.WEEK_END
	moved.emit()
	return true


func keepsakes() -> PackedStringArray:
	return Keepsakes.owned(verdicts)


func helped_by(effect: Keepsakes.Effect) -> float:
	return Keepsakes.total(verdicts, effect)


## Kinds of stars that lie on the bench: what is on the shelf, in the order of the store.
func bench_kinds() -> Array[int]:
	var result: Array[int] = []
	for kind: int in Catalogue.kinds(evening):
		if bench.stock.star_count(kind) > 0:
			result.append(kind)
	for kind: int in bench.stock.stars:
		if bench.stock.star_count(kind) > 0 and not result.has(kind):
			result.append(kind)
	return result


## A little longer to press the button in a show, for those who own a good clock.
func beat_window() -> float:
	return ShowRun.WINDOW + helped_by(Keepsakes.Effect.WIDER_BEAT)


func price_of_stars(kind: int) -> int:
	return _reduced(Catalogue.bag_price(kind))


func price_of_casing(casing: int) -> int:
	return _reduced(Casings.price(casing))


func price_of_comfort(comfort: int) -> int:
	return _reduced(Comforts.price(comfort))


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
	verdicts[asked.id] = verdict
	money += verdict.money
	reputation += verdict.reputation
	learn(asked)
	phase = Phase.REACTION
	moved.emit()
	return verdict


## Once a shell has flown for somebody, their words make sense.
func learn(asked: Wish) -> void:
	for index: int in asked.traits.size():
		var key: String = asked.note_key(index)
		if not notes.has(key):
			notes.append(key)


func buy_stars(kind: int) -> bool:
	var price: int = price_of_stars(kind)
	if price <= 0 or money < price or not Catalogue.kinds(evening).has(kind):
		return false
	money -= price
	stock.add_stars(kind, Catalogue.BAG)
	return true


func buy_casing(casing: int) -> bool:
	var price: int = price_of_casing(casing)
	if money < price or not Catalogue.casings(evening).has(casing):
		return false
	money -= price
	stock.add_casings(casing, 1)
	return true


func buy_comfort(comfort: int) -> bool:
	var price: int = price_of_comfort(comfort)
	if money < price or not Comforts.on_sale(evening, comforts).has(comfort):
		return false
	money -= price
	comforts.append(Comforts.name_of(comfort))
	return true


## The show is over: score from the curve, pay and a bonus for firing by hand.
func finish_show(run: ShowRun) -> void:
	if phase != Phase.SHOW_RUN:
		return
	show_score = Excitement.of(programme, show_recipes()).score
	var share: float = LEAST_SHOW_PAY + float(show_score) / 100.0 * SCORE_PAY
	var extra: float = helped_by(Keepsakes.Effect.SHOW_PAY)
	if run.by_hand:
		extra += run.bonus() + helped_by(Keepsakes.Effect.MORE_BONUS) * run.exactness()
	show_money = roundi(float(Shows.pay(show_id())) * share * (1.0 + extra))
	shows[show_id()] = show_score
	money += show_money
	reputation += roundi(float(show_score) / 10.0)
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
	phase = Phase.SHOW_PLAN
	moved.emit()


func to_dict() -> Dictionary:
	var kept: Array = []
	for recipe: Recipe in recipes:
		kept.append(recipe.to_dict())
	var judged: Dictionary = {}
	for id: String in verdicts:
		judged[id] = verdicts[id].to_dict()
	return {
		"phase": phase,
		"evening": evening,
		"visit": visit,
		"money": money,
		"reputation": reputation,
		"stock": stock.to_dict(),
		"comforts": Array(comforts),
		"bench": bench.to_dict(),
		"coach": coach.to_dict(),
		"recipes": kept,
		"notes": Array(notes),
		"verdicts": judged,
		"programme": programme.to_dict(),
		"show_score": show_score,
		"show_money": show_money,
		"shows": shows.duplicate(),
	}


static func from_dict(data: Dictionary) -> Campaign:
	var result: Campaign = Campaign.new()
	result.phase = clampi(Fields.whole(data, "phase"), 0, Phase.WEEK_END) as Phase
	result.evening = clampi(Fields.whole(data, "evening"), 0, Calendar.size() - 1)
	result.visit = clampi(Fields.whole(data, "visit"), 0, Calendar.visits(result.evening).size())
	result.money = maxi(Fields.whole(data, "money"), 0)
	result.reputation = maxi(Fields.whole(data, "reputation"), 0)
	result.stock = Stock.from_dict(Fields.table(data, "stock"))
	result.comforts = Fields.words(data, "comforts")
	result.bench = BenchState.new(result.stock)
	result.bench.read(Fields.table(data, "bench"))
	result.coach = BenchCoach.from_dict(Fields.table(data, "coach"))
	for row: Variant in Fields.list(data, "recipes"):
		if row is Dictionary:
			var stored: Dictionary = row
			result.recipes.append(Recipe.from_dict(stored))
	result.notes = Fields.words(data, "notes")
	var judged: Dictionary = Fields.table(data, "verdicts")
	for id: String in Wishes.ids():
		if judged.has(id):
			result.verdicts[id] = Verdict.from_dict(Fields.table(judged, id))
	var played: Dictionary = Fields.table(data, "shows")
	for id: String in Shows.TABLE:
		if played.has(id):
			result.shows[id] = clampi(Fields.whole(played, id), 0, 100)
	if result.phase == Phase.BENCH and result.wish() != null and result.wish().tin != null:
		result.bench.stock = result.wish().tin
	result.bench.sheets = result._sheets()
	if not result.show_id().is_empty():
		result.programme = result._new_programme()
	result.programme.read(Fields.table(data, "programme"), result.show_recipes().size())
	result.show_score = Fields.whole(data, "show_score")
	result.show_money = Fields.whole(data, "show_money")
	result._repair()
	return result


## A show that was running starts again from its plan; a damaged file never locks the story.
func _repair() -> void:
	if phase == Phase.SHOW_RUN:
		phase = Phase.SHOW_PLAN
	var has_visits: bool = not Calendar.visits(evening).is_empty()
	var needs_visit: bool = phase in [Phase.VISIT, Phase.BENCH, Phase.REACTION]
	if needs_visit and not has_visits:
		phase = Phase.PAGE
	elif needs_visit:
		visit = mini(visit, Calendar.visits(evening).size() - 1)
	if phase == Phase.REACTION and not verdicts.has(wish().id):
		phase = Phase.VISIT
	var at_show: bool = phase in [Phase.SHOW_PLAN, Phase.SHOW_RESULT, Phase.WEEK_END]
	if at_show and (recipes.is_empty() or show_id().is_empty()):
		evening = 0
		visit = 0
		phase = Phase.PAGE


## The bench is cleared for what this customer brought.
func _open_bench() -> void:
	var asked: Wish = wish()
	bench.stock = stock if asked.tin == null else asked.tin
	bench.open_new()
	bench.sheets = _sheets()
	if asked.old_shell != null:
		# The parts of the old shell go on the shelf and leave again inside it.
		var parts: Dictionary[int, int] = asked.old_shell.used()
		for kind: int in parts:
			stock.add_stars(kind, parts[kind])
		stock.add_casings(asked.old_shell.casing, 1)
		bench.open_old(asked.old_shell)


func _open_board() -> void:
	programme = _new_programme()
	show_score = 0
	show_money = 0
	phase = Phase.SHOW_PLAN


func _new_programme() -> ShowProgramme:
	var result: ShowProgramme = Shows.programme(show_id())
	result.mortars += roundi(helped_by(Keepsakes.Effect.MORTAR))
	result.reload -= helped_by(Keepsakes.Effect.FASTER_RELOAD)
	return result


func _sheets() -> int:
	return 1 + roundi(helped_by(Keepsakes.Effect.DOUBLE_WRAP))


func _reduced(price: int) -> int:
	return roundi(float(price) * (1.0 - helped_by(Keepsakes.Effect.CHEAPER)))


func _next_evening() -> void:
	evening = mini(evening + 1, Calendar.size() - 1)
	visit = 0
	stock.refill()
	_bring_gifts()
	phase = Phase.PAGE


## What comes in every evening because somebody left something here.
func _bring_gifts() -> void:
	var more: int = roundi(helped_by(Keepsakes.Effect.FREE_STARS))
	for kind: int in Catalogue.FREE_KINDS:
		var level: int = Catalogue.FREE_STARS + more
		stock.stars[kind] = maxi(stock.star_count(kind), level)
	if helped_by(Keepsakes.Effect.FREE_CASING) > 0.0:
		stock.casings[Casings.Id.FOUR] = maxi(stock.casing_count(Casings.Id.FOUR), 1)
