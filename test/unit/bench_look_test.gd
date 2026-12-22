extends GdUnitTestSuite
## The things on the bench tell apart what has to be told apart.


func test_every_family_has_a_form_and_a_size() -> void:
	assert_int(Pellets.FORMS.size()).is_equal(StarFamilies.PLAYABLE)
	assert_int(Pellets.SIZES.size()).is_equal(StarFamilies.PLAYABLE)
	assert_int(Pellets.GLINTS.size()).is_equal(StarFamilies.PLAYABLE)
	assert_int(Pellets.PARTS.size()).is_equal(Pellets.COUNT)


## Within the first week the shape alone says which family a star is of.
func test_the_families_of_the_first_week_differ_in_form() -> void:
	var seen: Dictionary[int, int] = {}
	for kind: int in Catalogue.kinds(1):
		var form: int = Pellets.form(kind)
		assert_int(seen.get(form, StarKind.family(kind))).is_equal(StarKind.family(kind))
		seen[form] = StarKind.family(kind)
	assert_int(seen.size()).is_greater(3)


func test_a_star_falls_bounces_once_and_lies_still() -> void:
	var jump: float = BenchStars.BOUNCE
	assert_float(BenchStars.height_at(0.0, jump)).is_equal(BenchStars.FALL)
	assert_float(BenchStars.height_at(BenchStars.FALL_SECONDS, jump)).is_equal_approx(0.0, 0.001)
	assert_float(BenchStars.height_at(BenchStars.FALL_SECONDS + 0.05, jump)).is_greater(0.001)
	assert_float(BenchStars.height_at(BenchStars.SETTLE_SECONDS, jump)).is_equal_approx(0.0, 0.0001)
	# A neighbour is only nudged.
	assert_float(BenchStars.height_at(0.0, BenchStars.NUDGE)).is_equal_approx(0.0, 0.0001)


func test_the_room_gets_tidier() -> void:
	assert_array(Array(Leftovers.on(0))).contains_exactly(Array(Leftovers.all()))
	var before: int = Leftovers.all().size()
	for evening: int in Calendar.size():
		var now: int = Leftovers.on(evening).size()
		assert_int(now).is_less_equal(before)
		before = now
	assert_int(before).is_equal(0)


func test_every_mark_can_be_drawn_on_a_canvas() -> void:
	var canvas: Control = auto_free(Control.new())
	canvas.draw.connect(
		func() -> void:
			for mark: int in StarColours.Mark.size():
				MarkPen.draw(canvas, mark as StarColours.Mark, Vector2.ONE, 6.0, Color.WHITE)
	)
	add_child(canvas)
	await get_tree().process_frame
	assert_bool(canvas.is_inside_tree()).is_true()
