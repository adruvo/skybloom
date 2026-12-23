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


## What the card writes down is what counts, and one step over the line is over the line.
func test_the_edge_of_a_wish_is_hard() -> void:
	var size: WishTrait = _wish().traits[0]
	assert_int(size.grade(_traits(59.8, 0.0))).is_equal(WishTrait.Grade.HIT)
	assert_int(size.grade(_traits(59.5, 0.0))).is_equal(WishTrait.Grade.TOO_LITTLE)
	assert_float(size.score(_traits(59.5, 0.0))).is_less(0.8)


func test_an_exact_wish_knows_a_nearly() -> void:
	var door: WishTrait = WishTrait.ranged(WishTrait.Kind.LOUDNESS, 0.5, 0.56)
	assert_array(door.possible_grades()).contains([WishTrait.Grade.NEARLY])
	assert_int(door.grade(_traits(0.0, 0.53))).is_equal(WishTrait.Grade.HIT)
	assert_int(door.grade(_traits(0.0, 0.45))).is_equal(WishTrait.Grade.NEARLY)
	assert_int(door.grade(_traits(0.0, 0.6))).is_equal(WishTrait.Grade.NEARLY)
	assert_int(door.grade(_traits(0.0, 0.4))).is_equal(WishTrait.Grade.TOO_LITTLE)
	assert_int(door.grade(_traits(0.0, 0.7))).is_equal(WishTrait.Grade.TOO_MUCH)
	assert_array(_wish().traits[1].possible_grades()).not_contains([WishTrait.Grade.NEARLY])


## Nine lights are nine. Of ninety-nine somebody may lose one.
func test_only_large_numbers_are_nearly_right() -> void:
	assert_bool(WishTrait.ranged(WishTrait.Kind.COUNT, 9.0, 9.0).knows_nearly()).is_false()
	assert_bool(WishTrait.ranged(WishTrait.Kind.COUNT, 99.0, 99.0).knows_nearly()).is_true()


func test_nobody_is_moved_by_a_shell_that_missed_a_part() -> void:
	var verdict: Verdict = WishJudge.judge(_wish(), _traits(59.0, 0.2))
	assert_int(verdict.hits()).is_equal(1)
	assert_int(verdict.mood()).is_equal(Verdict.Mood.HAPPY)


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
