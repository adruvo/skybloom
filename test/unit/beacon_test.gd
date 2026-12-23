extends GdUnitTestSuite
## "The lighthouse goes out at the first shell and on again at the first bang."


func test_on_every_other_night_the_lamp_stays_lit() -> void:
	var beacon: Beacon = Beacon.new(Beacon.Rule.LIT)
	beacon.note(1.0, 4.0, 1.0)
	for time: float in [0.0, 2.0, 5.0]:
		assert_float(beacon.light_at(time)).is_equal(1.0)


func test_it_goes_out_at_the_first_shell_and_on_again_at_the_first_bang() -> void:
	var beacon: Beacon = Beacon.new(Beacon.Rule.SILENT)
	beacon.note(61.0, 64.0, 0.9)
	beacon.note(12.0, 15.0, ShowProgramme.SILENT)
	beacon.note(2.0, 5.0, 0.1)
	assert_float(beacon.light_at(2.0)).is_equal(1.0)
	assert_float(beacon.light_at(2.0 + Beacon.SECONDS_TO_GO_OUT * 0.5)).is_equal_approx(0.5, 0.001)
	assert_float(beacon.light_at(2.0 + Beacon.SECONDS_TO_GO_OUT)).is_equal_approx(0.0, 0.001)
	assert_float(beacon.light_at(63.9)).is_equal(0.0)
	assert_float(beacon.light_at(64.0 + Beacon.SECONDS_TO_LIGHT)).is_equal(1.0)
	assert_float(beacon.light_at(118.0)).is_equal(1.0)


func test_nothing_happens_to_the_lamp_before_a_shell_has_flown() -> void:
	assert_float(Beacon.new(Beacon.Rule.SILENT).light_at(30.0)).is_equal(1.0)


func test_a_show_that_never_bangs_stays_dark() -> void:
	var beacon: Beacon = Beacon.new(Beacon.Rule.SILENT)
	beacon.note(0.0, 3.0, 0.0)
	assert_float(beacon.light_at(119.0)).is_equal(0.0)


func test_the_night_on_which_the_lens_is_cleaned_has_no_lighthouse() -> void:
	assert_int(Shows.beacon("LAMP_NIGHT")).is_equal(Beacon.Rule.CLEANED)
	assert_float(Beacon.new(Beacon.Rule.CLEANED).light_at(3.0)).is_equal(0.0)
	var story: Campaign = Campaign.new()
	story.evening = _evening_of("LAMP_NIGHT")
	story.phase = Campaign.Phase.SHOW_PLAN
	assert_float(Beacon.tonight(story)).is_equal(0.0)
	for lit: Campaign.Phase in [Campaign.Phase.SHOW_RESULT, Campaign.Phase.VISIT]:
		story.phase = lit
		assert_float(Beacon.tonight(story)).is_equal(1.0)
	story.evening = Beacon.DARK_EVENINGS - 1
	assert_float(Beacon.tonight(story)).is_equal(0.0)
	assert_str(Calendar.show_of(Beacon.DARK_EVENINGS)).is_equal("FIRST_LIGHT")
	story.evening = Beacon.DARK_EVENINGS
	assert_float(Beacon.tonight(story)).is_equal(1.0)
	story.evening = _evening_of("MIDSUMMER")
	story.phase = Campaign.Phase.SHOW_PLAN
	assert_float(Beacon.tonight(story)).is_equal(1.0)


## The show, its replay and the bench ask the same tape. The first bang is later than the minute
## without a sound, and no loud shell opens before it.
func test_the_tape_of_midsummer_knows_when_the_lamp_burns() -> void:
	var recipes: Array[Recipe] = LastShow.story().show_recipes()
	var programme: ShowProgramme = Shows.programme("MIDSUMMER")
	for recipe: Recipe in recipes:
		programme.loudness.append(recipe.traits().loudness)
	ShowComposer.compose(programme, recipes)
	var tape: ShowTape = ShowTape.of_programme(programme, recipes, Shows.Place.PIER)
	assert_float(tape.beacon.light_at(tape.starts_at())).is_equal(1.0)
	assert_float(tape.beacon.light_at(30.0)).is_equal(0.0)
	assert_float(tape.beacon.light_at(programme.quiet_until - 0.1)).is_equal(0.0)
	assert_float(tape.beacon.light_at(programme.quiet_until + 15.0)).is_equal(1.0)
	var first: ShowTape = ShowTape.of_programme(
		Shows.programme("FIRST_LIGHT"), recipes, Shows.Place.PIER
	)
	assert_float(first.beacon.light_at(30.0)).is_equal(1.0)


func _evening_of(show: String) -> int:
	for evening: int in Calendar.size():
		if Calendar.show_of(evening) == show:
			return evening
	return -1
