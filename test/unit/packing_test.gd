extends GdUnitTestSuite
## What finds a place in an open half, shells inside shells, and figures drawn by hand.


func _open(casing: int) -> ShellDesign:
	var result: ShellDesign = ShellDesign.new()
	result.casing = casing
	return result


func test_stars_keep_their_distance_and_the_mirror_costs_double() -> void:
	var design: ShellDesign = _open(Casings.Id.FOUR)
	var half: OpenHalf = OpenHalf.new(design, false)
	var deep: Vector3 = Vector3(0.5, -0.5, 0.0)
	assert_int(half.lay(deep, BenchGeometry.Layer.OUTER, 0, 4, 100)).is_equal(4)
	assert_int(half.lay(deep, BenchGeometry.Layer.OUTER, 0, 4, 100)).is_equal(0)
	assert_int(half.lay(Vector3(0.1, -0.8, 0.1), BenchGeometry.Layer.OUTER, 0, 1, 1)).is_equal(0)
	assert_int(half.room_left()).is_equal(design.half_capacity() - 4)
	assert_int(half.take(design.lower[0], 0.05, 0)).is_equal(1)
	assert_int(half.take(design.lower[0], 0.05, 1)).is_equal(0)


func test_a_smaller_casing_drops_what_has_no_place() -> void:
	var design: ShellDesign = ShellDesign.ball(Casings.Id.SIX, 0, 150)
	design.casing = Casings.Id.THREE
	var half: OpenHalf = OpenHalf.new(design, false)
	half.fit()
	assert_int(half.points().size()).is_equal(design.half_capacity())
	assert_int(half.kinds().size()).is_equal(half.points().size())


func test_every_casing_holds_as_many_small_shells_as_it_says() -> void:
	for casing: int in Casings.COUNT:
		var design: ShellDesign = _open(casing)
		var half: OpenHalf = OpenHalf.new(design, false)
		var most: int = InnerShells.MOST[casing]
		for place: Vector2 in PlanPacker.ball_places(most, casing) if most > 0 else []:
			assert_bool(half.lay_shell(Vector3(place.x, 0.0, place.y))).is_true()
		assert_int(design.inner_at.size()).is_equal(most)
		assert_bool(half.lay_shell(Vector3(0.0, 0.0, 0.05))).is_false()


func test_small_shells_open_later_and_longer_fuses_later_still() -> void:
	var inner: ShellDesign = ShellDesign.ball(Casings.Id.THREE, 0, 20)
	inner.fuse = 0.0
	var soon: float = InnerShells.delay(inner)
	inner.fuse = 1.0
	assert_float(InnerShells.delay(inner)).is_greater(soon + 1.0)
	var design: ShellDesign = ShellDesign.ball(Casings.Id.EIGHT, 0, 60)
	design.inner = inner
	assert_bool(OpenHalf.new(design, false).lay_shell(Vector3.ZERO)).is_true()
	var bloom: Bloom = BloomBuilder.build(design)
	assert_int(bloom.openings.size()).is_equal(2)
	assert_float(bloom.openings[1] - bloom.openings[0]).is_equal_approx(InnerShells.LATEST, 0.01)
	assert_bool(InnerShells.covers(design, Vector3(0.1, 0.0, 0.0))).is_true()
	assert_bool(InnerShells.covers(design, Vector3(0.9, 0.0, 0.0))).is_false()


func test_a_shell_in_a_shell_survives_the_save_file() -> void:
	var design: ShellDesign = ShellDesign.ball(Casings.Id.EIGHT, 0, 30)
	design.inner = ShellDesign.ball(Casings.Id.THREE, 1, 20)
	design.inner_at = PackedVector3Array([Vector3.ZERO])
	var stored: Dictionary = JSON.parse_string(JSON.stringify(design.to_dict()))
	var back: ShellDesign = ShellDesign.from_dict(stored)
	assert_int(back.inner_at.size()).is_equal(1)
	assert_int(back.inner.star_count()).is_equal(design.inner.star_count())


## A figure that a careful hand follows has to be taken for what it is.
func test_every_drawn_figure_is_recognised() -> void:
	for figure: int in Figures.STROKES:
		var plan: ShellPlan = Shells.plan(0, Catalogue.Tool.HAND, 0.5, Casings.Id.SIX)
		plan.figure = figure as BloomShape.Id
		plan.layer = BenchGeometry.Layer.PLATE
		var shape: int = Shells.traits(plan).shape
		assert_str(BloomShape.KEYS[shape]).is_equal(BloomShape.KEYS[figure])
