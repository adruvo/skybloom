extends GdUnitTestSuite
## Composing, judging and running a show.

const PEONY: int = 0
const WILLOW: int = 1
const CRACKLE: int = 2

var _recipes: Array[Recipe] = []


func before() -> void:
	_recipes = Shells.recipes(4)


func _programme(rows: Array[Array]) -> ShowProgramme:
	var programme: ShowProgramme = ShowProgramme.new(60.0, 3, 24)
	for index: int in rows.size():
		var at: float = rows[index][0]
		var recipe: int = rows[index][1]
		assert_object(programme.add(recipe, at, index % 3)).is_not_null()
	return programme


func test_a_mortar_needs_time_to_reload() -> void:
	var programme: ShowProgramme = _programme([[10.0, PEONY]])
	assert_object(programme.add(WILLOW, 10.5, 0)).is_null()
	assert_object(programme.add(WILLOW, 10.5, 1)).is_not_null()
	assert_int(programme.cues.size()).is_equal(2)


func test_cues_move_snap_and_go() -> void:
	var programme: ShowProgramme = _programme([[10.0, PEONY], [20.0, WILLOW]])
	var cue: ShowProgramme.Cue = programme.nearest(10.4, 0, 1.0)
	assert_bool(programme.move(cue, 30.1, 0)).is_true()
	assert_float(cue.at).is_equal(30.0)
	assert_object(programme.cues[-1]).is_same(cue)
	programme.remove(cue)
	assert_int(programme.cues.size()).is_equal(1)
	assert_object(programme.nearest(30.0, 0, 1.0)).is_null()


func test_a_programme_survives_the_save_file() -> void:
	var programme: ShowProgramme = _programme([[10.0, PEONY], [20.0, WILLOW]])
	var stored: Dictionary = JSON.parse_string(JSON.stringify(programme.to_dict()))
	var back: ShowProgramme = ShowProgramme.new(60.0, 3, 24)
	back.read(stored, _recipes.size())
	assert_int(back.cues.size()).is_equal(2)
	var short: ShowProgramme = ShowProgramme.new(60.0, 3, 24)
	short.read(stored, 1)
	assert_int(short.cues.size()).is_equal(1)


func test_contrast_beats_repetition() -> void:
	var same: Excitement = Excitement.of(
		_programme([[10.0, PEONY], [13.0, PEONY], [16.0, PEONY], [19.0, PEONY]]), _recipes
	)
	var mixed: Excitement = Excitement.of(
		_programme([[10.0, PEONY], [13.0, WILLOW], [16.0, CRACKLE], [19.0, WILLOW]]), _recipes
	)
	assert_int(same.count(Excitement.Rule.REPETITION)).is_greater(0)
	assert_int(mixed.count(Excitement.Rule.CONTRAST)).is_greater(0)
	assert_int(mixed.score).is_greater(same.score)


func test_silence_before_a_break_counts() -> void:
	var waited: Excitement = Excitement.of(_programme([[10.0, PEONY], [22.0, CRACKLE]]), _recipes)
	assert_int(waited.count(Excitement.Rule.SILENCE)).is_greater(0)


func test_a_big_end_is_a_finale() -> void:
	var rows: Array[Array] = [[5.0, PEONY], [12.0, WILLOW], [20.0, CRACKLE], [30.0, PEONY]]
	var tired: Excitement = Excitement.of(_programme(rows), _recipes)
	rows.append_array(
		[
			[54.0, WILLOW],
			[55.0, CRACKLE],
			[56.0, WILLOW],
			[57.0, PEONY],
			[57.5, CRACKLE],
			[58.0, WILLOW]
		]
	)
	var grand: Excitement = Excitement.of(_programme(rows), _recipes)
	assert_int(grand.count(Excitement.Rule.FINALE)).is_equal(1)
	assert_int(tired.count(Excitement.Rule.FINALE)).is_equal(0)
	assert_int(grand.score).is_greater(tired.score)
	assert_int(grand.stars()).is_greater_equal(tired.stars())


func test_too_much_at_once_washes_out() -> void:
	var programme: ShowProgramme = ShowProgramme.new(60.0, 7, 60)
	for mortar: int in 7:
		for turn: int in 3:
			programme.add(CRACKLE, 20.0 + 1.5 * float(turn), mortar)
	assert_int(Excitement.of(programme, _recipes).count(Excitement.Rule.WASHED_OUT)).is_greater(0)


func test_a_watched_show_fires_everything_by_itself() -> void:
	var programme: ShowProgramme = _programme([[8.0, PEONY], [15.0, WILLOW]])
	var run: ShowRun = ShowRun.new(programme, _recipes, false)
	var fired: int = 0
	while not run.is_over():
		fired += run.step(0.1).size()
	assert_int(fired).is_equal(2)
	assert_float(run.bonus()).is_equal(0.0)
	assert_object(run.fire()).is_null()


func test_firing_on_the_beat_earns_a_bonus_and_missing_costs_nothing() -> void:
	var programme: ShowProgramme = _programme([[8.0, PEONY], [15.0, WILLOW]])
	var run: ShowRun = ShowRun.new(programme, _recipes, true)
	while run.time < run.next().due:
		run.step(0.02)
	assert_object(run.fire()).is_not_null()
	assert_object(run.fire()).is_null()
	while not run.is_over():
		run.step(0.1)
	assert_float(run.bonus()).is_equal_approx(ShowRun.MOST_BONUS * 0.5, 0.01)


func test_a_rehearsal_starts_in_the_middle() -> void:
	var programme: ShowProgramme = _programme([[8.0, PEONY], [40.0, WILLOW]])
	var run: ShowRun = ShowRun.new(programme, _recipes, false)
	run.start_at(20.0)
	var fired: int = 0
	while not run.is_over():
		fired += run.step(0.1).size()
	assert_int(fired).is_equal(1)
