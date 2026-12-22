extends GdUnitTestSuite
## One hint at a time, and none that the player does not need any more.

const HAND: Catalogue.Tool = Catalogue.Tool.HAND


func _at_stars() -> BenchState:
	var stock: Stock = Stock.new()
	stock.refill()
	var bench: BenchState = BenchState.new(stock)
	bench.advance()
	return bench


func test_the_first_shell_is_taught_step_by_step() -> void:
	var coach: BenchCoach = BenchCoach.new()
	var stock: Stock = Stock.new()
	stock.refill()
	assert_int(coach.lesson(BenchState.new(stock), HAND, 2, 3, 0)).is_equal(
		BenchCoach.Lesson.CASING
	)
	var bench: BenchState = _at_stars()
	assert_int(coach.lesson(bench, HAND, 2, 3, 0)).is_equal(BenchCoach.Lesson.LAY)
	coach.used_tool(HAND)
	coach.used_tool(HAND)
	assert_int(coach.lesson(bench, HAND, 2, 3, 0)).is_equal(BenchCoach.Lesson.STAR)
	coach.did(BenchCoach.Lesson.STAR)
	assert_int(coach.lesson(bench, HAND, 2, 3, 0)).is_equal(BenchCoach.Lesson.TOOL)
	coach.did(BenchCoach.Lesson.TOOL)
	assert_int(coach.lesson(bench, HAND, 2, 3, 0)).is_equal(BenchCoach.NONE)


func test_a_new_tool_explains_itself_once() -> void:
	var coach: BenchCoach = BenchCoach.from_dict(BenchCoach.knowing_all())
	var bench: BenchState = _at_stars()
	assert_int(coach.lesson(bench, HAND, 9, 9, 9)).is_equal(BenchCoach.NONE)
	coach = BenchCoach.new()
	for lesson: int in BenchCoach.Lesson.size():
		for turn: int in 3:
			coach.did(lesson as BenchCoach.Lesson)
	var heart: Catalogue.Tool = Catalogue.Tool.HEART
	assert_int(coach.lesson(bench, heart, 9, 9, 9)).is_equal(BenchCoach.Lesson.LAY)
	coach.used_tool(heart)
	assert_int(coach.lesson(bench, heart, 9, 9, 9)).is_equal(BenchCoach.NONE)


func test_nothing_is_offered_that_cannot_be_done() -> void:
	var coach: BenchCoach = BenchCoach.new()
	var bench: BenchState = _at_stars()
	coach.used_tool(HAND)
	coach.used_tool(HAND)
	assert_int(coach.lesson(bench, HAND, 1, 1, 0)).is_equal(BenchCoach.NONE)
	coach.did(BenchCoach.Lesson.WHEEL)
	# Nothing lies in the bowl, so there is nothing to take out.
	assert_int(coach.lesson(bench, HAND, 1, 1, 1)).is_equal(BenchCoach.NONE)
	var kind: int = Catalogue.FREE_KINDS[0]
	bench.lay(HAND, BenchGeometry.Layer.OUTER, Vector2.ZERO, kind)
	assert_int(coach.lesson(bench, HAND, 1, 1, 1)).is_equal(BenchCoach.Lesson.ERASE)


func test_a_tip_nobody_takes_makes_way_for_the_next() -> void:
	var coach: BenchCoach = BenchCoach.new()
	var bench: BenchState = _at_stars()
	bench.lay(HAND, BenchGeometry.Layer.OUTER, Vector2.ZERO, Catalogue.FREE_KINDS[0])
	coach.used_tool(HAND)
	coach.used_tool(HAND)
	assert_int(coach.lesson(bench, HAND, 1, 1, 3)).is_equal(BenchCoach.Lesson.WHEEL)
	assert_int(coach.lesson(bench, HAND, 1, 1, 4)).is_equal(BenchCoach.Lesson.ERASE)
	assert_int(coach.lesson(bench, HAND, 1, 1, 6)).is_equal(BenchCoach.Lesson.LAYER)
	assert_int(coach.lesson(bench, HAND, 9, 9, 8)).is_equal(BenchCoach.NONE)


func test_what_was_learned_is_saved_and_nonsense_is_not() -> void:
	var coach: BenchCoach = BenchCoach.new()
	coach.did(BenchCoach.Lesson.ERASE)
	var stored: Dictionary = coach.to_dict()
	stored["x"] = 4
	stored[7] = "many"
	var read: BenchCoach = BenchCoach.from_dict(stored)
	assert_bool(read.knows(BenchCoach.Lesson.ERASE)).is_true()
	assert_dict(read.to_dict()).is_equal(coach.to_dict())
