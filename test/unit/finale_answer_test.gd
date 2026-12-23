extends GdUnitTestSuite
## The harbour answers a finale that was fired well, and only that.

const MORTARS: int = 5
## Moments of the show. The last four are its finale.
const TIMES: Array[float] = [10.0, 20.0, 40.0, 42.0, 44.0, 46.0]


## Fires the show by hand, except for the entries that are missed.
func _run(missed: Array[int], by_hand: bool = true, times: Array[float] = TIMES) -> ShowRun:
	var board: ShowProgramme = ShowProgramme.new(60.0, MORTARS, 20, 60)
	var recipes: Array[Recipe] = Shells.recipes(2)
	for index: int in times.size():
		board.add(index % 2, times[index], 1 + index % 3)
	var run: ShowRun = ShowRun.new(board, recipes, by_hand)
	while run.next() != null:
		run.step(0.02)
		var next: ShowRun.Shot = run.next()
		if by_hand and next != null and next.due <= run.time:
			if not missed.has(run.shots.find(next)):
				run.fire()
	return run


func test_nobody_answers_the_board() -> void:
	assert_int(FinaleAnswer.kind_of(_run([], false))).is_equal(FinaleAnswer.Kind.NONE)


func test_only_the_finale_counts() -> void:
	assert_int(FinaleAnswer.kind_of(_run([0, 1]))).is_equal(FinaleAnswer.Kind.THREE)
	assert_int(FinaleAnswer.kind_of(_run([3]))).is_equal(FinaleAnswer.Kind.ONE)
	assert_int(FinaleAnswer.kind_of(_run([2, 3]))).is_equal(FinaleAnswer.Kind.NONE)


func test_the_last_shells_are_the_finale_of_a_slow_show() -> void:
	var slow: Array[float] = [5.0, 20.0, 35.0, 50.0]
	assert_int(FinaleAnswer.kind_of(_run([0], true, slow))).is_equal(FinaleAnswer.Kind.THREE)
	assert_int(FinaleAnswer.kind_of(_run([3], true, slow))).is_equal(FinaleAnswer.Kind.NONE)
	var two: Array[float] = [5.0, 20.0]
	assert_int(FinaleAnswer.kind_of(_run([], true, two))).is_equal(FinaleAnswer.Kind.NONE)


func test_it_waits_for_the_dark_and_stays_in_the_picture() -> void:
	var run: ShowRun = _run([])
	var answer: FinaleAnswer = FinaleAnswer.of(run, MORTARS)
	assert_int(answer.shots.size()).is_equal(3)
	for shot: ShowTape.Shot in answer.shots:
		assert_float(shot.bursts_at()).is_greater(run.dark_at())
		assert_int(shot.mortar).is_between(1, 3)
	assert_int(answer.between(-INF, INF).size()).is_equal(3)
	assert_int(answer.between(answer.shots[0].at, INF).size()).is_equal(2)
	assert_float(answer.ends_at()).is_greater(answer.last_burst())
	assert_float(FinaleAnswer.of(_run([2, 3]), MORTARS).ends_at()).is_equal(-INF)


## It must not wake anybody on a night that ends without a sound.
func test_the_answer_is_quiet() -> void:
	var traits: BloomTraits = BloomAnalyser.measure(FinaleAnswer.bloom())
	assert_float(traits.loudness).is_less_equal(ShowProgramme.SILENT)


func test_the_tape_remembers_the_answer() -> void:
	var story: Campaign = Campaign.new()
	story.recipes = Shells.recipes(3)
	story.evening = Calendar.evening_of("FIRST_LIGHT")
	story.go_on()
	for index: int in TIMES.size():
		story.programme.add(index % 3, TIMES[index], index % 3)
	story.by_hand = true
	story.go_on()
	var run: ShowRun = ShowRun.new(story.programme, story.show_recipes(), true)
	while run.next() != null:
		run.step(0.0137)
		run.fire()
	story.finish_show(run)
	assert_int(story.tape.answer).is_equal(FinaleAnswer.kind_of(run))
	var data: Dictionary = JSON.parse_string(JSON.stringify(story.to_dict()))
	var again: ShowTape = Campaign.from_dict(data).kept["FIRST_LIGHT"].tape()
	assert_int(again.answer).is_equal(story.tape.answer)
	assert_int(again.shots.size()).is_equal(story.tape.shots.size())
