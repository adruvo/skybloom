extends GdUnitTestSuite
## Wishes, grades and what a customer makes of them.


func _wish() -> Wish:
	var wanted: Array[WishTrait] = [
		WishTrait.ranged(WishTrait.Kind.SIZE, 60.0),
		WishTrait.ranged(WishTrait.Kind.LOUDNESS, -INF, 0.4),
	]
	return Wish.new("TEST", "marta", wanted, 50)


func _traits(size: float, loudness: float) -> BloomTraits:
	var traits: BloomTraits = BloomTraits.new()
	traits.palette.resize(StarColours.COUNT)
	traits.size = size
	traits.loudness = loudness
	return traits


func test_a_met_wish_moves_and_pays_more_than_it_promised() -> void:
	var verdict: Verdict = WishJudge.judge(_wish(), _traits(70.0, 0.2))
	assert_int(verdict.mood()).is_equal(Verdict.Mood.MOVED)
	assert_int(verdict.hits()).is_equal(2)
	assert_int(verdict.money).is_greater(50)


func test_a_miss_is_paid_less_but_never_nothing() -> void:
	var verdict: Verdict = WishJudge.judge(_wish(), _traits(0.0, 1.0))
	assert_int(verdict.mood()).is_equal(Verdict.Mood.PUZZLED)
	assert_int(verdict.money).is_greater(0)
	assert_int(verdict.reputation).is_equal(-Verdict.LOST_NAME)
	assert_array(verdict.grades).is_equal([WishTrait.Grade.TOO_LITTLE, WishTrait.Grade.TOO_MUCH])


func test_a_near_miss_scores_between() -> void:
	var size: WishTrait = _wish().traits[0]
	assert_float(size.score(_traits(60.0, 0.0))).is_equal(1.0)
	assert_float(size.score(_traits(55.0, 0.0))).is_between(0.1, 0.99)
	assert_float(size.score(_traits(5.0, 0.0))).is_equal(0.0)


func test_colour_wishes_count_the_share_of_light() -> void:
	var wanted: WishTrait = WishTrait.in_colours([StarColours.Id.GREEN], 0.5)
	var traits: BloomTraits = _traits(0.0, 0.0)
	traits.palette[StarColours.Id.GREEN] = 0.7
	assert_float(wanted.score(traits)).is_equal(1.0)
	traits.palette[StarColours.Id.GREEN] = 0.0
	assert_int(wanted.grade(traits)).is_equal(WishTrait.Grade.TOO_LITTLE)


func test_a_verdict_survives_the_save_file() -> void:
	var verdict: Verdict = WishJudge.judge(_wish(), _traits(70.0, 0.6))
	var stored: Dictionary = JSON.parse_string(JSON.stringify(verdict.to_dict()))
	var back: Verdict = Verdict.from_dict(stored)
	assert_float(back.total).is_equal_approx(verdict.total, 0.001)
	assert_array(back.grades).is_equal(verdict.grades)
	assert_int(back.money).is_equal(verdict.money)


func test_every_customer_is_a_person_in_the_model() -> void:
	for id: String in Wishes.ids():
		var wish: Wish = Wishes.find(id)
		assert_str(wish.id).is_equal(id)
		assert_array(Array(Person.IDS)).contains([wish.person])
