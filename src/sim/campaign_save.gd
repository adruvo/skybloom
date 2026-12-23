class_name CampaignSave
extends RefCounted
## The story as a plain table for the save file, and the way back. Reading accepts anything:
## damaged parts fall back and never lock the story.


static func write(story: Campaign) -> Dictionary:
	var kept: Array = []
	for recipe: Recipe in story.recipes:
		kept.append(recipe.to_dict())
	var judged: Dictionary = {}
	for id: String in story.verdicts:
		judged[id] = story.verdicts[id].to_dict()
	return {
		"phase": story.phase,
		"evening": story.evening,
		"visit": story.visit,
		"again": story.again,
		"gained": [story.gained_money, story.gained_name],
		"money": story.money,
		"reputation": story.reputation,
		"stock": story.stock.to_dict(),
		"comforts": Array(story.goods),
		"bench": story.bench.to_dict(),
		"coach": story.coach.to_dict(),
		"recipes": kept,
		"notes": Array(story.notes),
		"verdicts": judged,
		"programme": story.programme.to_dict(),
		"show_score": story.show_score,
		"show_money": story.show_money,
		"show_hand": Array(story.show_hand),
		"shows": story.shows.duplicate(),
		"kept_shows": shows_of(story),
	}


## Every show that was kept, by its id.
static func shows_of(story: Campaign) -> Dictionary:
	var result: Dictionary = {}
	for id: String in story.kept:
		result[id] = story.kept[id].to_dict(story.recipes)
	return result


static func read(data: Dictionary) -> Campaign:
	var result: Campaign = Campaign.new()
	result.phase = clampi(Fields.whole(data, "phase"), 0, Campaign.Phase.CREDITS) as Campaign.Phase
	result.evening = clampi(Fields.whole(data, "evening"), 0, Calendar.size() - 1)
	result.visit = clampi(Fields.whole(data, "visit"), 0, Calendar.visits(result.evening).size())
	result.money = maxi(Fields.whole(data, "money"), 0)
	result.reputation = maxi(Fields.whole(data, "reputation"), 0)
	result.stock = Stock.from_dict(Fields.table(data, "stock"))
	result.goods = Fields.words(data, "comforts")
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
	var again: String = Fields.text(data, "again")
	if result.verdicts.has(again):
		result.again = again
	var gained: Array = Fields.list(data, "gained")
	if gained.size() == 2:
		result.gained_money = Fields.to_int(gained[0])
		result.gained_name = Fields.to_int(gained[1])
	if result.phase == Campaign.Phase.BENCH and result.wish() != null:
		result.bench.twist = result.wish().twist
		if result.wish().tin != null:
			result.bench.stock = result.wish().tin
	BenchSetup.equip(result)
	if not result.show_id().is_empty() and result.phase >= Campaign.Phase.SHOW_PLAN:
		result.programme = result.new_programme()
	result.programme.read(Fields.table(data, "programme"), result.show_recipes().size())
	result.show_score = Fields.whole(data, "show_score")
	result.show_money = Fields.whole(data, "show_money")
	for value: Variant in Fields.list(data, "show_hand"):
		result.show_hand.append(maxi(Fields.to_int(value), 0))
	_repair(result)
	_read_shows(result, Fields.table(data, "kept_shows"))
	return result


## A story from before shows were kept still knows one of them: tonight's hangs on the board until
## another evening begins. The hand that fired it is gone, what it was worth is not.
static func _read_shows(story: Campaign, stored: Dictionary) -> void:
	for id: String in story.shows:
		var show: StoryShow = StoryShow.from_dict(id, Fields.table(stored, id), story.recipes)
		if show != null:
			story.kept[id] = show
	var tonight: String = story.show_id()
	var is_over: bool = story.phase >= Campaign.Phase.SHOW_RESULT and story.shows.has(tonight)
	if is_over and not story.kept.has(tonight) and not story.programme.cues.is_empty():
		story.kept[tonight] = StoryShow.of(story, null)


## A show that was running starts again from its plan; a damaged file never locks the story.
static func _repair(story: Campaign) -> void:
	if story.phase == Campaign.Phase.SHOW_RUN:
		story.phase = Campaign.Phase.SHOW_PLAN
	var has_visits: bool = not Calendar.visits(story.evening).is_empty()
	if not story.again.is_empty():
		if not story.phase in [Campaign.Phase.BENCH, Campaign.Phase.REACTION]:
			story.again = ""
		return
	var needs_visit: bool = (
		story.phase in [Campaign.Phase.VISIT, Campaign.Phase.BENCH, Campaign.Phase.REACTION]
	)
	if needs_visit and not has_visits:
		story.phase = Campaign.Phase.PAGE
	elif needs_visit:
		story.visit = mini(story.visit, Calendar.visits(story.evening).size() - 1)
	if story.phase == Campaign.Phase.REACTION and not story.verdicts.has(story.wish().id):
		story.phase = Campaign.Phase.VISIT
	var at_show: bool = story.phase >= Campaign.Phase.SHOW_PLAN
	if at_show and (story.recipes.is_empty() or story.show_id().is_empty()):
		story.evening = 0
		story.visit = 0
		story.phase = Campaign.Phase.PAGE
