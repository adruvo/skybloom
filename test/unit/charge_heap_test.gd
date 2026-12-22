extends GdUnitTestSuite
## The charge decides how loud and how wide a shell gets, so it has to be seen from above.


func test_the_heap_shows_its_face_to_the_player() -> void:
	var parts: Array = ChargeStep.heap().surface_get_arrays(0)
	var places: PackedVector3Array = parts[Mesh.ARRAY_VERTEX]
	var corners: PackedInt32Array = parts[Mesh.ARRAY_INDEX]
	var seen: int = 0
	for index: int in range(0, corners.size(), 3):
		var one: Vector3 = places[corners[index]]
		var two: Vector3 = places[corners[index + 1]]
		var three: Vector3 = places[corners[index + 2]]
		# Godot shows a triangle from the side on which its corners go round clockwise.
		var face: Vector3 = (three - one).cross(two - one)
		# The middle ring is a point: its triangles stand upright and are never seen.
		if absf(face.y) > 0.0000001:
			seen += 1
			assert_float(face.y).is_greater(0.0)
	assert_int(seen).is_greater(1000)


func test_the_words_follow_the_marks() -> void:
	assert_str(ChargeStep.word(0.0)).is_equal("CHARGE_0")
	assert_str(ChargeStep.word(0.1)).is_equal("CHARGE_1")
	assert_str(ChargeStep.word(0.26)).is_equal("CHARGE_2")
	assert_str(ChargeStep.word(0.4)).is_equal("CHARGE_3")
	assert_str(ChargeStep.word(0.5)).is_equal("CHARGE_4")
	assert_str(ChargeStep.word(0.9)).is_equal("CHARGE_7")
	assert_str(ChargeStep.word(1.0)).is_equal("CHARGE_8")
