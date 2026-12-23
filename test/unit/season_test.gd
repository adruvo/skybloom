extends GdUnitTestSuite
## The weather follows the story.


func _verdict(total: float) -> Verdict:
	var result: Verdict = Verdict.new()
	result.total = total
	result.grades = [WishTrait.Grade.HIT if total == 1.0 else WishTrait.Grade.TOO_LITTLE]
	return result


func test_autumn_has_neither_snow_nor_ice() -> void:
	var story: Campaign = Campaign.new()
	for evening: int in Season.SNOW_LIES:
		story.evening = evening
		assert_float(Season.snow(story)).is_equal(0.0)
		assert_float(Season.ice(story)).is_equal(0.0)


func test_it_begins_to_snow_when_the_twins_have_seen_their_shell() -> void:
	var story: Campaign = Campaign.new()
	assert_array(Calendar.visits(Season.SNOW_LIES - 1)).contains([Season.ASKED_FOR_SNOW])
	story.evening = Season.SNOW_LIES - 1
	story.verdicts[Season.ASKED_FOR_SNOW] = _verdict(0.3)
	assert_float(Season.snow(story)).is_equal(0.0)
	story.verdicts[Season.ASKED_FOR_SNOW] = _verdict(1.0)
	assert_float(Season.snow(story)).is_equal(Season.FIRST_FLAKES)


func test_snow_lies_from_the_winter_fair_on_and_ice_from_the_week_the_ferry_stops() -> void:
	var story: Campaign = Campaign.new()
	story.evening = Season.SNOW_LIES
	assert_str(Calendar.show_of(story.evening)).is_equal("WINTER_FAIR")
	assert_float(Season.snow(story)).is_equal(Season.FRESH_SNOW)
	assert_float(Season.ice(story)).is_equal(0.0)
	story.evening = Season.ICE_LIES
	assert_array(Calendar.visits(story.evening)).contains(["INES_ICE"])
	assert_float(Season.snow(story)).is_equal(1.0)
	assert_float(Season.ice(story)).is_equal(1.0)


## Hills under a cold break must never look like snow in June.
func test_the_hills_turn_green_in_spring_and_are_greenest_at_midsummer() -> void:
	var story: Campaign = Campaign.new()
	var before: float = 0.0
	for evening: int in Calendar.size():
		story.evening = evening
		var green: float = Season.green(story)
		assert_float(green).is_greater_equal(before)
		assert_bool(green > 0.0).is_equal(evening >= Season.THAW)
		before = green
	assert_str(Calendar.show_of(story.evening)).is_equal("MIDSUMMER")
	assert_float(before).is_equal(1.0)


func test_the_town_brings_a_few_chairs_to_a_show_and_a_hundred_at_midsummer() -> void:
	var story: Campaign = Campaign.new()
	assert_int(Season.chairs(story)).is_equal(0)
	story.evening = Beacon.DARK_EVENINGS
	story.phase = Campaign.Phase.SHOW_PLAN
	assert_int(Season.chairs(story)).is_equal(Season.FEW_CHAIRS)
	story.evening = Calendar.size() - 1
	assert_int(Season.chairs(story)).is_equal(100)
	story.phase = Campaign.Phase.ENDING
	assert_int(Season.chairs(story)).is_equal(100)
