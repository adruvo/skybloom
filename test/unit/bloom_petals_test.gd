extends GdUnitTestSuite
## A rosette has as many arms as somebody counts at the rail.

const ON_AN_ARM: int = 6


func _flower(arms: int, without: int = 0) -> PackedVector3Array:
	var result: PackedVector3Array = PackedVector3Array()
	for arm: int in arms - without:
		var way: Vector2 = Vector2.from_angle(TAU * float(arm) / float(arms))
		for star: int in ON_AN_ARM:
			var at: Vector2 = way * (0.4 + 0.1 * float(star))
			result.append(Vector3(at.x, 0.0, at.y))
	return result


func test_a_perfect_flower_has_its_number_of_arms_and_no_other() -> void:
	for arms: int in [5, 6, 7, 9]:
		assert_float(BloomPetals.fit(_flower(arms), arms)).is_greater(0.95)
		assert_float(BloomPetals.fit(_flower(arms), arms + 1)).is_less(0.3)


func test_a_flower_that_lacks_an_arm_is_none() -> void:
	assert_float(BloomPetals.fit(_flower(7, 1), 7)).is_equal(0.0)


func test_a_ring_and_nothing_at_all_are_no_flower() -> void:
	assert_float(BloomPetals.fit(_flower(60), 7)).is_less(0.1)
	assert_float(BloomPetals.fit(PackedVector3Array(), 7)).is_equal(0.0)
