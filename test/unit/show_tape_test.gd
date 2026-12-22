extends GdUnitTestSuite
## A tape repeats a night as it was, with everything the hand did early or late.


func test_the_board_and_its_tape_agree() -> void:
	var recipes: Array[Recipe] = Shells.recipes(2)
	var programme: ShowProgramme = _programme()
	var tape: ShowTape = ShowTape.of_programme(programme, recipes, Shows.Place.HILL)
	assert_int(tape.place).is_equal(Shows.Place.HILL)
	assert_int(tape.mortars).is_equal(programme.mortars)
	assert_int(tape.shots.size()).is_equal(2)
	for index: int in 2:
		assert_float(tape.shots[index].bursts_at()).is_equal_approx(programme.cues[index].at, 0.001)
	assert_float(tape.ends_at()).is_greater(programme.cues[1].at)


func test_the_hand_is_on_the_tape() -> void:
	var recipes: Array[Recipe] = Shells.recipes(2)
	var programme: ShowProgramme = _programme()
	var run: ShowRun = ShowRun.new(programme, recipes, true)
	var due: float = run.next().due
	run.step(due + 0.2 - run.time)
	run.fire()
	while run.next() != null:
		run.step(0.1)
	var tape: ShowTape = ShowTape.of_run(run, programme, recipes, Shows.Place.PIER)
	assert_float(tape.shots[0].at).is_equal_approx(due + 0.2, 0.001)
	assert_float(tape.shots[1].at).is_greater(run.shots[1].due)


func test_a_kept_night_can_be_watched() -> void:
	var night: OpenNight = OpenNight.new()
	night.take(_programme(), Shells.recipes(2))
	var tape: ShowTape = ShowTape.of_night(night)
	assert_int(tape.shots.size()).is_equal(2)
	assert_int(tape.shots[1].volley).is_equal(3)
	assert_float(tape.starts_at()).is_less_equal(0.0)


func _programme() -> ShowProgramme:
	var programme: ShowProgramme = OpenNight.new().programme()
	programme.add(0, 8.0, 0, 1)
	programme.add(1, 14.0, 2, 3)
	return programme
