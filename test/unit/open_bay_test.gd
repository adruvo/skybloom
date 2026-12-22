extends GdUnitTestSuite
## The bay after the story: nothing runs out, nothing is owed, and nothing gets lost.

const WEEK: int = 2970


func test_everything_is_there_and_stays() -> void:
	var bay: OpenBay = _bay()
	assert_array(bay.bench_kinds()).is_equal(Catalogue.kinds(Calendar.size() - 1))
	_make(bay, 40)
	bay.make_shell()
	for kind: int in bay.bench_kinds():
		assert_int(bay.stock.stars[kind]).is_equal(OpenBay.PLENTY)


func test_a_finished_shell_goes_into_the_box() -> void:
	var bay: OpenBay = _bay()
	var first: Recipe = _make(bay, 40)
	var second: Recipe = _make(bay, 60)
	assert_int(bay.phase).is_equal(Campaign.Phase.BAY)
	assert_array(bay.box()).contains_exactly([second, first])
	assert_int(first.title).is_not_equal(second.title)
	assert_bool(TranslationServer.translate(first.name_key()) != first.name_key()).is_true()


func test_leaving_the_bench_makes_no_shell() -> void:
	var bay: OpenBay = _bay()
	bay.make_shell()
	assert_bool(bay.put_back()).is_true()
	assert_array(bay.box()).is_empty()
	assert_object(bay.last_verdict).is_null()


func test_a_shell_can_be_taken_out_and_changed() -> void:
	var bay: OpenBay = _bay()
	var first: Recipe = _make(bay, 40)
	bay.make_shell(first.design)
	assert_int(bay.bench.design.fingerprint()).is_equal(first.design.fingerprint())
	assert_object(bay.deliver()).is_not_null()
	assert_int(bay.recipes.size()).is_equal(2)


func test_every_theme_can_be_met_and_has_its_texts() -> void:
	for id: String in Themes.ids():
		var wish: Wish = Themes.find(id)
		for part: String in ["SHELL", "ASK", "HINT"]:
			var key: String = wish.text_key(part)
			assert_str(TranslationServer.translate(key)).is_not_equal(key)
		var plan: ShellPlan = KnownPlans.of(id)
		assert_object(plan).override_failure_message("no plan for " + id).is_not_null()
		var bay: OpenBay = OpenBay.new(Themes.DEMO.has(id))
		var says: String = "%s: %.2f" % [id, SolverBot.steady(plan, wish, bay)]
		assert_bool(SolverBot.is_sure(plan, wish, bay)).override_failure_message(says).is_true()


func test_the_theme_changes_on_monday() -> void:
	var sunday: int = Time.get_unix_time_from_datetime_string("2026-12-27T23:59:59")
	var week: int = Themes.week_of(sunday)
	assert_int(Themes.week_of(sunday + 1)).is_equal(week + 1)
	assert_int(Themes.week_of(sunday - 6 * 86400)).is_equal(week)
	assert_str(Themes.of_week(week)).is_not_equal(Themes.of_week(week + 1))


func test_a_met_theme_is_remembered() -> void:
	var bay: OpenBay = _bay()
	var plan: ShellPlan = KnownPlans.of(bay.wish().id)
	bay.make_shell()
	bay.bench.load_design(PlanPacker.pack(plan).design)
	assert_int(bay.deliver().mood()).is_equal(Verdict.Mood.MOVED)
	assert_bool(bay.met.has(bay.week)).is_true()
	bay.week = WEEK + 1
	assert_bool(bay.met.has(bay.week)).is_false()


func test_the_board_keeps_its_shells_when_the_box_changes() -> void:
	var bay: OpenBay = _bay()
	var first: Recipe = _make(bay, 40)
	var second: Recipe = _make(bay, 60)
	bay.plan_show()
	bay.programme.add(bay.show_recipes().find(first), 5.0, 0, 1)
	bay.programme.add(bay.show_recipes().find(second), 8.0, 1, 3)
	bay.skip_show()
	_make(bay, 30)
	bay.plan_show()
	assert_array(_flown(bay)).contains_exactly([first, second])
	bay.skip_show()
	bay.throw_away(first)
	bay.plan_show()
	assert_array(_flown(bay)).contains_exactly([second])


func test_a_shorter_night_drops_what_does_not_fit() -> void:
	var bay: OpenBay = _bay()
	var shell: int = bay.show_recipes().find(_make(bay, 40))
	bay.change_night(Shows.Place.HILL, 3, 7, 1)
	bay.plan_show()
	bay.programme.add(shell, 20.0, 6, 1)
	bay.programme.add(shell, 100.0, 2, 1)
	bay.change_night(Shows.Place.PIER, 0, 3, 0)
	assert_int(bay.programme.cues.size()).is_equal(1)
	assert_int(bay.programme.cues[0].mortar).is_equal(2)
	assert_int(bay.show_place()).is_equal(Shows.Place.PIER)


func test_a_show_from_somebody_brings_its_shells() -> void:
	var there: OpenBay = _bay()
	var shell: Recipe = _make(there, 40)
	there.plan_show()
	there.programme.add(there.show_recipes().find(shell), 5.0, 0, 5)
	assert_bool(there.keep_night()).is_true()
	var here: OpenBay = _bay()
	here.hang(ShareCode.read(ShareCode.of_show(there.book.nights[0])).show)
	here.plan_show()
	assert_int(here.phase).is_equal(Campaign.Phase.SHOW_PLAN)
	assert_int(here.recipes.size()).is_equal(1)
	assert_int(here.programme.shells()).is_equal(5)
	here.skip_show()
	here.hang(there.book.nights[0])
	assert_int(here.recipes.size()).is_equal(1)


func test_the_book_has_an_end_and_forgets() -> void:
	var book: NightBook = NightBook.new()
	var bay: OpenBay = _bay()
	bay.night.take(_one_shell_night(bay), bay.show_recipes())
	for number: int in NightBook.MOST:
		assert_bool(book.add(bay.night.copy())).is_true()
	assert_bool(book.add(bay.night.copy())).is_false()
	var title: int = book.nights[0].title
	var before: String = book.to_codes()[0]
	book.rename(book.nights[0])
	assert_int(book.nights[0].title).is_equal(title + 1)
	assert_str(book.to_codes()[0]).is_not_equal(before)
	book.forget(book.nights[0])
	var again: NightBook = NightBook.new()
	again.read(PackedStringArray(book.to_codes()))
	assert_int(again.nights.size()).is_equal(NightBook.MOST - 1)


func test_shells_of_the_story_are_guests() -> void:
	var story: Campaign = Campaign.new()
	story.recipes.append(Recipe.new(Wishes.ids()[0], _ball(20), 1.0))
	story.goods.append("SCALE")
	var bay: OpenBay = OpenBay.open(OpenBay.opened_by(story, {}), false)
	assert_int(bay.box().size()).is_equal(1)
	assert_str(bay.box()[0].wish_id).is_equal(Wishes.ids()[0])
	assert_bool(bay.recipes.has(bay.box()[0])).is_false()
	assert_array(Fields.list(bay.to_dict(), "shells")).is_empty()
	assert_array(Array(bay.goods)).contains_exactly(["SCALE"])
	var own: Recipe = _make(bay, 40)
	var again: OpenBay = OpenBay.open(OpenBay.opened_by(story, bay.to_dict()), false)
	assert_int(again.recipes[0].title).is_equal(own.title)


func test_everything_is_there_after_closing_the_game() -> void:
	var bay: OpenBay = _bay()
	var shell: Recipe = _make(bay, 40)
	shell.rename()
	bay.change_night(Shows.Place.CASTLE, 2, 6, 2)
	bay.plan_show()
	bay.programme.add(bay.show_recipes().find(shell), 5.0, 4, 3)
	bay.keep_night()
	bay.met.append(WEEK)
	var stored: Dictionary = JSON.parse_string(JSON.stringify(bay.to_dict()))
	var read: OpenBay = OpenBay.open(stored, false)
	assert_int(read.recipes[0].title).is_equal(shell.title)
	assert_int(read.book.nights.size()).is_equal(1)
	assert_int(read.show_place()).is_equal(Shows.Place.CASTLE)
	assert_array(read.met).contains_exactly([WEEK])
	read.plan_show()
	assert_int(read.programme.shells()).is_equal(3)


func test_a_damaged_box_opens_anyway() -> void:
	for data: Dictionary in [
		{},
		{"shells": 5, "nights": ["", 7, "SKY1P-abc"], "night": [], "met": {}},
		{"shells": [{}, null, {"design": "x"}], "phase": 99, "bench": 3},
	]:
		var bay: OpenBay = OpenBay.open(data, false)
		assert_int(bay.phase).is_equal(Campaign.Phase.BAY)
		assert_array(bay.box()).is_empty()


func test_the_demo_has_three_families() -> void:
	var bay: OpenBay = OpenBay.new(true)
	var families: Dictionary[int, bool] = {}
	for kind: int in bay.bench_kinds():
		families[StarKind.family(kind)] = true
	assert_array(families.keys()).contains_exactly_in_any_order(Array(OpenBay.DEMO_FAMILIES))


func _bay() -> OpenBay:
	var bay: OpenBay = OpenBay.new()
	bay.week = WEEK
	return bay


func _ball(stars: int) -> ShellDesign:
	return ShellDesign.ball(
		Casings.Id.SIX, StarKind.pack(StarFamilies.Id.PEONY, StarColours.Id.RED), stars
	)


func _make(bay: OpenBay, stars: int) -> Recipe:
	bay.make_shell()
	bay.bench.load_design(_ball(stars))
	assert_object(bay.deliver()).is_not_null()
	return bay.recipes[-1]


func _flown(bay: OpenBay) -> Array[Recipe]:
	var result: Array[Recipe] = []
	for cue: ShowProgramme.Cue in bay.programme.cues:
		result.append(bay.show_recipes()[cue.recipe])
	return result


func _one_shell_night(bay: OpenBay) -> ShowProgramme:
	var board: ShowProgramme = bay.new_programme()
	board.add(0, 6.0, 0, 1)
	return board
