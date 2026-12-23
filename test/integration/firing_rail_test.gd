extends GdUnitTestSuite
## Nothing lies over the water while no shell is on its way.


func test_the_thread_is_only_there_while_a_shell_is_on_its_way() -> void:
	var story: Campaign = Campaign.new()
	story.recipes.append(Shells.recipes(1)[0])
	var programme: ShowProgramme = ShowProgramme.new(60.0, 3, 60, 120)
	assert_object(programme.add(0, 30.0, 0)).is_not_null()
	story.by_hand = true
	var recipes: Array[Recipe] = story.show_recipes()
	var run: ShowRun = ShowRun.new(programme, recipes, true)
	var rail: FiringRail = auto_free(FiringRail.new(run, story, Excitement.of(programme, recipes)))
	add_child(rail)
	run.time = run.shots[0].due - FiringRail.AHEAD - 1.0
	assert_bool(rail.is_expecting()).is_false()
	rail._process(FiringRail.FADE_SECONDS)
	assert_float(rail.presence()).is_equal(0.0)
	run.time = run.shots[0].due - 2.0
	assert_bool(rail.is_expecting()).is_true()
	rail._process(FiringRail.FADE_SECONDS)
	assert_float(rail.presence()).is_equal_approx(1.0, 0.001)
	run.shots[0].fired_at = run.time
	rail._process(FiringRail.FADE_SECONDS)
	assert_float(rail.presence()).is_equal_approx(0.0, 0.001)
