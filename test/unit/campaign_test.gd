extends GdUnitTestSuite
## The whole story from the first page to the last, and a save after every move.


## Reads the story back from text, as after closing the game.
func _reloaded(story: Campaign) -> Campaign:
	var stored: Dictionary = JSON.parse_string(JSON.stringify(story.to_dict()))
	return Campaign.from_dict(stored)


func _pack(story: Campaign) -> void:
	var bench: BenchState = story.bench
	var star: int = Catalogue.FREE_KINDS[0]
	if story.wish().tin != null:
		star = bench.stock.stars.keys()[0]
		var casing: int = bench.stock.casings.keys()[0]
		bench.choose_casing(casing)
	if bench.step == BenchState.Step.CASING:
		bench.advance()
	for fold: int in 2:
		var at: Vector2 = Vector2(0.15 * float(fold), 0.0)
		bench.lay(Catalogue.Tool.HAND, BenchGeometry.Layer.OUTER, at, star, 4)
	for stone: int in bench.twist.stones:
		bench.lay(Catalogue.Tool.HAND, BenchGeometry.Layer.PLATE, Vector2(0.0, 0.8), stone, 5)
	bench.advance()
	bench.pour_charge(0.4)
	bench.advance()
	bench.close()
	while not bench.can_advance():
		bench.wrap()
	bench.advance()
	bench.advance()


func test_the_story_runs_to_its_end_and_survives_every_reload() -> void:
	var story: Campaign = Campaign.new()
	var seen: Array[int] = []
	for step: int in 900:
		var before: Dictionary = story.to_dict()
		story = _reloaded(story)
		assert_str(JSON.stringify(story.to_dict())).is_equal(JSON.stringify(before))
		if not seen.has(story.phase):
			seen.append(story.phase)
		if story.phase == Campaign.Phase.CREDITS:
			break
		_play(story)
	assert_int(story.phase).is_equal(Campaign.Phase.CREDITS)
	assert_int(story.recipes.size()).is_equal(Wishes.ids().size())
	assert_int(story.verdicts.size()).is_equal(Wishes.ids().size())
	assert_int(story.shows.size()).is_equal(Shows.TABLE.size())
	assert_int(Keepsakes.owned(story.verdicts).size()).is_equal(Keepsakes.TABLE.size())
	assert_array(seen).contains_exactly_in_any_order(
		range(Campaign.Phase.size()).filter(_is_of_the_story)
	)


## A running show is saved as its plan, and the bay is no evening of the story.
func _is_of_the_story(phase: int) -> bool:
	return phase != Campaign.Phase.SHOW_RUN and phase != Campaign.Phase.BAY


func _play(story: Campaign) -> void:
	match story.phase:
		Campaign.Phase.BENCH:
			_pack(story)
			assert_object(story.deliver()).is_not_null()
		Campaign.Phase.SHOW_PLAN:
			story.programme.add(0, 10.0, 0)
			story.programme.add(mini(1, story.show_recipes().size() - 1), 20.0, 1)
			story.go_on()
			assert_int(story.phase).is_equal(Campaign.Phase.SHOW_RUN)
			assert_int(_reloaded(story).phase).is_equal(Campaign.Phase.SHOW_PLAN)
			story.finish_show(ShowRun.new(story.programme, story.show_recipes(), false))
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
	assert_int(story.money).is_equal(Campaign.START_MONEY + verdict.money)
	assert_int(story.stock.star_count(Catalogue.FREE_KINDS[0])).is_less(stars)
	assert_int(story.notes.size()).is_equal(story.wish().traits.size())


func test_the_store_sells_only_what_tonight_has_and_money_covers() -> void:
	var story: Campaign = Campaign.new()
	var red: int = Shells.kind(StarFamilies.Id.PEONY, StarColours.Id.RED)
	var blue: int = Shells.kind(StarFamilies.Id.PEONY, StarColours.Id.BLUE)
	assert_bool(Till.buy(story, Till.Shelf.STARS, red)).is_true()
	assert_int(story.stock.star_count(red)).is_equal(Catalogue.BAG)
	assert_bool(Till.buy(story, Till.Shelf.STARS, blue)).is_false()
	assert_bool(Till.buy(story, Till.Shelf.CASINGS, Casings.Id.TWELVE)).is_false()
	story.money = 0
	assert_bool(Till.buy(story, Till.Shelf.STARS, red)).is_false()


func test_a_comfort_is_bought_once_and_stays() -> void:
	var story: Campaign = Campaign.new()
	story.evening = Calendar.size() - 1
	story.money = 1000
	assert_bool(Till.buy(story, Till.Shelf.GOODS, Goods.Id.RUG)).is_true()
	assert_int(story.money).is_equal(1000 - Goods.price(Goods.Id.RUG))
	assert_bool(Till.buy(story, Till.Shelf.GOODS, Goods.Id.RUG)).is_false()
	assert_array(Array(story.goods)).contains_exactly(["RUG"])
	assert_array(Array(Campaign.from_dict(story.to_dict()).goods)).contains_exactly(["RUG"])
	assert_array(Goods.on_sale(story.evening, story.goods)).not_contains([Goods.Id.RUG])
	assert_array(Goods.on_sale(0, PackedStringArray())).is_empty()
	story.money = Goods.price(Goods.Id.RADIO) - 1
	assert_bool(Till.buy(story, Till.Shelf.GOODS, Goods.Id.RADIO)).is_false()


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
	assert_int(story.evening).is_between(0, Calendar.size() - 1)
	assert_int(story.phase).is_equal(Campaign.Phase.PAGE)


func test_recipes_measure_themselves() -> void:
	var recipe: Recipe = Shells.recipes(1)[0]
	assert_object(recipe.bloom()).is_same(recipe.bloom())
	var stored: Dictionary = JSON.parse_string(JSON.stringify(recipe.to_dict()))
	var back: Recipe = Recipe.from_dict(stored)
	assert_float(back.traits().size).is_equal_approx(recipe.traits().size, 1.0)
	assert_str(back.name_key()).is_equal(recipe.name_key())


func test_the_catalogue_grows_by_the_week() -> void:
	for week: int in range(1, Calendar.week_of(Calendar.size() - 1) + 1):
		var evening: int = week * Calendar.WEEK
		var before: int = Catalogue.kinds(evening - Calendar.WEEK).size()
		assert_int(Catalogue.kinds(evening).size()).is_greater(before)
	assert_array(Catalogue.tools(0)).not_contains([Catalogue.Tool.HEART])
	assert_array(Catalogue.tools(1)).contains([Catalogue.Tool.HEART])


## Plays until the story stands before a wanted commission.
func _story_at(wish_id: String) -> Campaign:
	var story: Campaign = Campaign.new()
	for step: int in 900:
		if story.phase == Campaign.Phase.VISIT and story.wish().id == wish_id:
			break
		_play(story)
	return story


func test_an_old_shell_keeps_its_stars_and_costs_only_the_new_ones() -> void:
	var story: Campaign = _story_at("MARTA_SHOP")
	var shell: ShellDesign = story.wish().old_shell
	var amber: int = shell.lower_kinds[0]
	var before: int = story.stock.star_count(amber)
	story.go_on()
	var bench: BenchState = story.bench
	assert_int(bench.old_stars).is_equal(shell.lower.size())
	assert_int(bench.left_of(amber)).is_equal(before)
	bench.clear_half()
	bench.pick_up(BenchGeometry.Layer.OUTER, Vector2(0.5, 0.0), 12)
	assert_int(bench.points().size()).is_equal(shell.lower.size())
	assert_bool(bench.go_to((bench.step - 1) as BenchState.Step)).is_false()
	bench.load_design(ShellDesign.new())
	assert_int(bench.points().size()).is_equal(shell.lower.size())
	story = _reloaded(story)
	assert_int(story.bench.old_stars).is_equal(shell.lower.size())
	_pack(story)
	var laid: int = story.bench.design.kinds().size() - shell.kinds().size()
	assert_object(story.deliver()).is_not_null()
	assert_int(story.stock.star_count(amber)).is_equal(before - laid)


func test_a_tin_holds_all_there_is() -> void:
	var story: Campaign = _story_at("RASMUS_CRATE")
	var shelf: String = JSON.stringify(story.stock.to_dict())
	story.go_on()
	assert_int(story.bench.stock.star_count(Catalogue.FREE_KINDS[0])).is_equal(0)
	assert_int(_reloaded(story).bench.stock.star_count(Catalogue.FREE_KINDS[0])).is_equal(0)
	_pack(story)
	assert_object(story.deliver()).is_not_null()
	assert_str(JSON.stringify(story.stock.to_dict())).is_equal(shelf)
	assert_object(story.bench.stock).is_same(story.stock)


func test_only_optional_shows_can_be_left_out() -> void:
	var story: Campaign = Campaign.new()
	for step: int in 900:
		if story.phase == Campaign.Phase.SHOW_PLAN:
			if Shows.is_optional(story.show_id()):
				break
			assert_bool(story.skip_show()).is_false()
		_play(story)
	var money: int = story.money
	assert_bool(story.skip_show()).is_true()
	assert_int(story.phase).is_equal(Campaign.Phase.WEEK_END)
	assert_int(story.money).is_equal(money)
	assert_bool(story.shows.has(story.show_id())).is_false()
	story.go_on()
	assert_int(story.phase).is_equal(Campaign.Phase.PAGE)


func test_keepsakes_help_once_they_are_there() -> void:
	var story: Campaign = Campaign.new()
	var red: int = Shells.kind(StarFamilies.Id.PEONY, StarColours.Id.RED)
	var full: int = Till.price(story, Till.Shelf.STARS, red)
	assert_int(story.bench.sheets).is_equal(1)
	story.verdicts["RASMUS_CRATE"] = Verdict.new()
	story.verdicts["CASIMIR_HAND"] = Verdict.new()
	assert_int(Till.price(story, Till.Shelf.STARS, red)).is_less(full)
	assert_int(_reloaded(story).bench.sheets).is_equal(2)
	assert_array(Array(Keepsakes.owned(story.verdicts))).contains_exactly(
		["PRICE_BOOK", "ILSES_BRUSH"]
	)
	assert_str(Keepsakes.left_by("HOLM_WALL")).is_equal("WALL_STONE")
	assert_str(Keepsakes.left_by("MARTA_OVEN")).is_empty()


func test_a_quiet_night_keeps_loud_shells_in_the_box() -> void:
	var story: Campaign = Campaign.new()
	for step: int in 900:
		if story.phase == Campaign.Phase.SHOW_PLAN and story.show_id() == "QUIETER":
			break
		_play(story)
	assert_int(story.show_recipes().size()).is_greater(3)
	for recipe: Recipe in story.show_recipes():
		assert_float(recipe.traits().loudness).is_less_equal(Shows.loudest("QUIETER"))


func test_the_slate_says_how_colours_get_on() -> void:
	var yellow: int = Shells.kind(StarFamilies.Id.PEONY, StarColours.Id.LEMON)
	var violet: int = Shells.kind(StarFamilies.Id.PEONY, StarColours.Id.VIOLET)
	var design: ShellDesign = ShellDesign.ball(Casings.Id.THREE, yellow, 40)
	assert_str(ShellPalette.word(design)).is_equal(ShellPalette.WORDS[0])
	assert_str(ShellPalette.word(ShellDesign.new())).is_empty()
	for index: int in 20:
		design.lower_kinds[index * 2] = violet
	assert_str(ShellPalette.word(design)).is_equal(ShellPalette.WORDS[2])
	assert_float(ShellPalette.of(design)[StarColours.Id.VIOLET]).is_equal_approx(0.5, 0.01)
