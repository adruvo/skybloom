extends GdUnitTestSuite
## The first week from the first page to the last, and a save after every move.


## Reads the story back from text, as after closing the game.
func _reloaded(story: Campaign) -> Campaign:
	var stored: Dictionary = JSON.parse_string(JSON.stringify(story.to_dict()))
	return Campaign.from_dict(stored)


func _pack(story: Campaign) -> void:
	var star: int = Catalogue.FREE_KINDS[0]
	var bench: BenchState = story.bench
	bench.advance()
	for fold: int in 6:
		var at: Vector2 = Vector2(0.15 * float(fold), 0.0)
		bench.lay(Catalogue.Tool.HAND, BenchGeometry.Layer.OUTER, at, star, 12)
	bench.advance()
	bench.pour_charge(0.4)
	bench.advance()
	bench.close()
	bench.advance()
	bench.advance()


func test_the_week_runs_to_its_end_and_survives_every_reload() -> void:
	var story: Campaign = Campaign.new()
	var seen: Array[int] = []
	for step: int in 60:
		var before: Dictionary = story.to_dict()
		story = _reloaded(story)
		assert_str(JSON.stringify(story.to_dict())).is_equal(JSON.stringify(before))
		if not seen.has(story.phase):
			seen.append(story.phase)
		if story.phase == Campaign.Phase.WEEK_END:
			break
		_play(story)
	assert_int(story.phase).is_equal(Campaign.Phase.WEEK_END)
	assert_int(story.recipes.size()).is_equal(6)
	assert_int(story.verdicts.size()).is_equal(6)
	assert_array(seen).contains_exactly_in_any_order(range(9).filter(_is_saved))


## A running show is saved as its plan.
func _is_saved(phase: int) -> bool:
	return phase != Campaign.Phase.SHOW_RUN


func _play(story: Campaign) -> void:
	match story.phase:
		Campaign.Phase.BENCH:
			_pack(story)
			assert_object(story.deliver()).is_not_null()
		Campaign.Phase.SHOW_PLAN:
			story.programme.add(0, 10.0, 0)
			story.programme.add(1, 20.0, 1)
			story.go_on()
			assert_int(story.phase).is_equal(Campaign.Phase.SHOW_RUN)
			assert_int(_reloaded(story).phase).is_equal(Campaign.Phase.SHOW_PLAN)
			story.finish_show(ShowRun.new(story.programme, story.recipes, false))
		_:
			story.go_on()


func test_a_test_flight_costs_nothing() -> void:
	var story: Campaign = Campaign.new()
	story.go_on()
	story.go_on()
	_pack(story)
	var before: String = JSON.stringify(story.to_dict())
	assert_float(story.try_out().total).is_greater(0.0)
	assert_str(JSON.stringify(story.to_dict())).is_equal(before)


func test_delivering_uses_stock_pays_and_teaches() -> void:
	var story: Campaign = Campaign.new()
	story.go_on()
	assert_object(story.deliver()).is_null()
	story.go_on()
	_pack(story)
	var stars: int = story.stock.star_count(Catalogue.FREE_KINDS[0])
	var verdict: Verdict = story.deliver()
	assert_int(story.money).is_equal(Week.START_MONEY + verdict.money)
	assert_int(story.stock.star_count(Catalogue.FREE_KINDS[0])).is_less(stars)
	assert_int(story.notes.size()).is_equal(story.wish().traits.size())


func test_the_store_sells_only_what_tonight_has_and_money_covers() -> void:
	var story: Campaign = Campaign.new()
	var red: int = Shells.kind(StarFamilies.Id.PEONY, StarColours.Id.RED)
	var blue: int = Shells.kind(StarFamilies.Id.PEONY, StarColours.Id.BLUE)
	assert_bool(story.buy_stars(red)).is_true()
	assert_int(story.stock.star_count(red)).is_equal(Catalogue.BAG)
	assert_bool(story.buy_stars(blue)).is_false()
	assert_bool(story.buy_casing(Casings.Id.TWELVE)).is_false()
	story.money = 0
	assert_bool(story.buy_stars(red)).is_false()


func test_planning_again_gives_the_pay_back() -> void:
	var story: Campaign = Campaign.new()
	for step: int in 60:
		if story.phase == Campaign.Phase.SHOW_RESULT:
			break
		_play(story)
	assert_int(story.show_money).is_greater(0)
	var earned: int = story.money - story.show_money
	story.plan_again()
	assert_int(story.phase).is_equal(Campaign.Phase.SHOW_PLAN)
	assert_int(story.money).is_equal(earned)


func test_a_damaged_story_still_opens() -> void:
	var story: Campaign = Campaign.from_dict(
		{
			"phase": Campaign.Phase.REACTION,
			"evening": 77,
			"visit": -4,
			"money": "lots",
			"recipes": [3, null, {}],
			"stock": [],
			"bench": {"step": 90}
		}
	)
	assert_int(story.evening).is_between(0, Week.EVENINGS.size() - 1)
	assert_int(story.phase).is_equal(Campaign.Phase.PAGE)


func test_recipes_measure_themselves() -> void:
	var recipe: Recipe = Shells.recipes(1)[0]
	assert_object(recipe.bloom()).is_same(recipe.bloom())
	var stored: Dictionary = JSON.parse_string(JSON.stringify(recipe.to_dict()))
	var back: Recipe = Recipe.from_dict(stored)
	assert_float(back.traits().size).is_equal_approx(recipe.traits().size, 1.0)
	assert_str(back.name_key()).is_equal(recipe.name_key())


func test_the_catalogue_grows_by_the_evening() -> void:
	for evening: int in range(1, Week.EVENINGS.size()):
		assert_int(Catalogue.kinds(evening).size()).is_greater(Catalogue.kinds(evening - 1).size())
	assert_array(Catalogue.tools(0)).not_contains([Catalogue.Tool.HEART])
	assert_array(Catalogue.tools(1)).contains([Catalogue.Tool.HEART])
