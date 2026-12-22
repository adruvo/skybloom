extends GdUnitTestSuite
## Composing, judging and running a show.

const PEONY: int = 0
const WILLOW: int = 1
const CRACKLE: int = 2

var _recipes: Array[Recipe] = []


func before() -> void:
	_recipes = Shells.recipes(4)


func _programme(rows: Array[Array]) -> ShowProgramme:
	var programme: ShowProgramme = ShowProgramme.new(60.0, 3, 60, 120)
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
	var back: ShowProgramme = ShowProgramme.new(60.0, 3, 60, 120)
	back.read(stored, _recipes.size())
	assert_int(back.cues.size()).is_equal(2)
	var short: ShowProgramme = ShowProgramme.new(60.0, 3, 60, 120)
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
	var programme: ShowProgramme = ShowProgramme.new(60.0, 7, 60, 120)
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


func test_volleys_share_one_store_of_shells() -> void:
	var programme: ShowProgramme = ShowProgramme.new(60.0, 3, 10, 9)
	var five: ShowProgramme.Cue = programme.add(PEONY, 10.0, 0, 5)
	assert_int(programme.shells()).is_equal(5)
	assert_object(programme.add(PEONY, 20.0, 0, 5)).is_null()
	assert_object(programme.add(PEONY, 20.0, 0, 4)).is_null()
	var three: ShowProgramme.Cue = programme.add(WILLOW, 20.0, 0, 3)
	assert_int(programme.shells_between(15.0, 60.0)).is_equal(3)
	assert_bool(programme.set_volley(three, 5)).is_false()
	assert_bool(programme.set_volley(five, 1)).is_true()
	assert_bool(programme.set_volley(three, 5)).is_true()
	assert_int(ShowProgramme.next_volley(5, 1)).is_equal(1)
	assert_int(ShowProgramme.next_volley(1, -1)).is_equal(5)


func test_a_sky_full_of_shells_at_the_end_is_worth_composing() -> void:
	var rows: Array[Array] = [[5.0, PEONY], [12.0, WILLOW], [20.0, CRACKLE], [30.0, PEONY]]
	var thin: ShowProgramme = _programme(rows)
	var dense: ShowProgramme = _programme(rows)
	for turn: int in 6:
		thin.add(turn % 3, 50.5 + 1.5 * float(turn), turn % 3)
		for mortar: int in 3:
			dense.add((turn + mortar) % 3, 50.5 + 1.5 * float(turn), mortar, 3)
	var small: Excitement = Excitement.of(thin, _recipes)
	var full: Excitement = Excitement.of(dense, _recipes)
	assert_int(small.count(Excitement.Rule.FULL_SKY)).is_equal(0)
	assert_int(full.count(Excitement.Rule.FULL_SKY)).is_equal(1)
	assert_int(full.score).is_greater(small.score)


func test_the_town_adds_small_shells_to_every_show() -> void:
	var story: Campaign = Campaign.new()
	story.recipes = Shells.recipes(2)
	var all: Array[Recipe] = story.show_recipes()
	assert_int(all.size()).is_equal(2 + TownStock.TABLE.size())
	assert_int(story.recipes.size()).is_equal(2)
	for index: int in range(2, all.size()):
		assert_str(tr(all[index].name_key())).is_not_equal(all[index].name_key())
		assert_int(all[index].bloom().size()).is_between(40, 80)
		(
			assert_bool(
				all[index].design.positions().size() <= Casings.capacity(all[index].design.casing)
			)
			. is_true()
		)


func test_a_rehearsal_includes_the_shell_it_starts_at() -> void:
	var programme: ShowProgramme = _programme([[8.0, PEONY], [20.0, WILLOW], [20.5, PEONY]])
	var run: ShowRun = ShowRun.new(programme, _recipes, false)
	run.start_at(20.0)
	assert_float(run.time).is_less(20.0)
	var fired: Array[ShowRun.Shot] = []
	while not run.is_over():
		fired.append_array(run.step(0.05))
	assert_int(fired.size()).is_equal(2)
	for shot: ShowRun.Shot in fired:
		assert_float(shot.fired_at).is_equal_approx(shot.due, 0.06)


## Nights with a rule of their own are looked at in show_rules_test.gd.
func test_the_composer_keeps_the_limits_and_makes_a_good_show() -> void:
	for id: String in Shows.TABLE:
		if id in ["TWELVE_STROKES", "REGATTA", "OLD_PROGRAMME"]:
			continue
		var programme: ShowProgramme = Shows.programme(id)
		ShowComposer.compose(programme, _recipes)
		assert_int(programme.shells()).is_less_equal(programme.most_shells)
		(
			assert_int(programme.shells_between(programme.seconds - 10.0, programme.seconds))
			. is_greater(Excitement.FULL_SKY - 1)
		)
		assert_int(Excitement.of(programme, _recipes).score).is_greater(60)
