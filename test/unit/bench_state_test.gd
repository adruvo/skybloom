extends GdUnitTestSuite
## The craft step by step, with undo and with stock that runs out.

const AMBER: int = StarColours.Id.AMBER

var _bench: BenchState


func before_test() -> void:
	var shelf: Stock = Stock.new()
	shelf.refill()
	shelf.add_casings(Casings.Id.FOUR, 1)
	_bench = BenchState.new(shelf)


func _star() -> int:
	return Shells.kind(StarFamilies.Id.PEONY)


func _lay(at: Vector2, folds: int = 1) -> int:
	return _bench.lay(Catalogue.Tool.HAND, BenchGeometry.Layer.OUTER, at, _star(), folds)


func test_steps_follow_the_craft() -> void:
	assert_bool(_bench.advance()).is_true()
	assert_bool(_bench.advance()).override_failure_message("an empty bowl went on").is_false()
	_lay(Vector2(0.4, 0.0))
	for step: int in [BenchState.Step.CHARGE, BenchState.Step.CLOSE]:
		assert_bool(_bench.advance()).is_true()
		assert_int(_bench.step).is_equal(step)
	assert_bool(_bench.close()).is_true()
	assert_bool(_bench.wrap()).is_true()
	_bench.advance()
	_bench.cut_fuse(0.7)
	_bench.advance()
	assert_int(_bench.step).is_equal(BenchState.Step.READY)
	assert_float(_bench.design.fuse).is_equal_approx(0.7, 0.001)
	assert_int(_bench.design.wraps).is_equal(1)


func test_symmetry_repeats_the_hand_around_the_bowl() -> void:
	_bench.advance()
	assert_int(_lay(Vector2(0.6, 0.0), 6)).is_equal(6)
	for point: Vector3 in _bench.points():
		assert_float(Vector2(point.x, point.z).length()).is_equal_approx(0.6, 0.01)


func test_a_place_takes_only_one_star() -> void:
	_bench.advance()
	assert_int(_lay(Vector2(0.3, 0.3))).is_equal(1)
	assert_int(_lay(Vector2(0.3, 0.3))).is_equal(0)


func test_undo_and_redo_go_over_whole_strokes_and_steps() -> void:
	_bench.advance()
	_bench.begin_stroke()
	for step: int in 5:
		_lay(Vector2(-0.6 + 0.3 * float(step), 0.0))
	_bench.end_stroke()
	assert_int(_bench.points().size()).is_equal(5)
	assert_bool(_bench.undo()).is_true()
	assert_int(_bench.points().size()).is_equal(0)
	assert_bool(_bench.redo()).is_true()
	assert_int(_bench.points().size()).is_equal(5)
	_bench.undo()
	_bench.undo()
	assert_int(_bench.step).is_equal(BenchState.Step.CASING)
	assert_bool(_bench.history.can_undo()).is_false()


func test_stars_can_be_taken_out_again() -> void:
	_bench.advance()
	_lay(Vector2(0.5, 0.0), 4)
	assert_int(_bench.pick_up(BenchGeometry.Layer.OUTER, Vector2(0.5, 0.0), 1)).is_equal(1)
	assert_int(_bench.pick_up(BenchGeometry.Layer.OUTER, Vector2(0.5, 0.0), 4)).is_equal(3)
	_lay(Vector2(0.5, 0.0))
	_bench.clear_half()
	assert_array(Array(_bench.points())).is_empty()


func test_the_shelf_limits_the_bowl() -> void:
	var shelf: Stock = Stock.new()
	shelf.add_casings(Casings.Id.THREE, 1)
	shelf.add_stars(_star(), 6)
	var bench: BenchState = BenchState.new(shelf)
	bench.advance()
	# A mirrored half uses every star twice.
	var laid: int = bench.lay(
		Catalogue.Tool.HAND, BenchGeometry.Layer.OUTER, Vector2(0.6, 0.0), _star(), 8
	)
	assert_int(laid).is_equal(3)
	assert_int(bench.left_of(_star())).is_equal(0)


func test_a_casing_takes_no_more_than_it_holds() -> void:
	_bench.advance()
	for circle: int in 10:
		for step: int in 40:
			var at: Vector2 = Vector2.from_angle(TAU * float(step) / 40.0) * float(circle) * 0.1
			_bench.lay(Catalogue.Tool.POUR, BenchGeometry.Layer.OUTER, at, _star())
	assert_int(_bench.points().size()).is_less_equal(_bench.design.half_capacity())
	assert_int(_bench.room_left()).is_greater_equal(0)


func test_two_different_halves() -> void:
	_bench.advance()
	_lay(Vector2(0.4, 0.0))
	_bench.advance()
	_bench.advance()
	assert_bool(_bench.open_other_half()).is_true()
	assert_int(_bench.points().size()).is_equal(0)
	_lay(Vector2(0.0, 0.4), 2)
	_bench.advance()
	assert_int(_bench.step).is_equal(BenchState.Step.CLOSE)
	assert_int(_bench.design.positions().size()).is_equal(3)
	_bench.use_mirror()
	assert_int(_bench.design.positions().size()).is_equal(2)


func test_the_bench_comes_back_from_the_save_file_at_every_step() -> void:
	_bench.advance()
	_lay(Vector2(0.4, 0.2), 3)
	while true:
		var stored: Dictionary = JSON.parse_string(JSON.stringify(_bench.to_dict()))
		var back: BenchState = BenchState.new(_bench.stock)
		back.read(stored)
		assert_int(back.step).is_equal(_bench.step)
		assert_int(back.design.fingerprint()).is_equal(_bench.design.fingerprint())
		if _bench.step == BenchState.Step.READY:
			break
		if not _bench.close():
			_bench.advance()


func test_moulds_lie_on_the_plate() -> void:
	var layer: BenchGeometry.Layer = BenchGeometry.layer_for(
		Catalogue.Tool.HEART, BenchGeometry.Layer.CORE
	)
	assert_int(layer).is_equal(BenchGeometry.Layer.PLATE)
	for slot: Vector3 in BenchGeometry.slots(Catalogue.Tool.HEART, Casings.Id.FOUR, layer, 0.0):
		assert_float(slot.y).is_equal(0.0)
		assert_float(slot.length()).is_less_equal(1.0)


func test_stock_counts_covers_and_refills() -> void:
	var shelf: Stock = Stock.new()
	shelf.refill()
	assert_int(shelf.star_count(Catalogue.FREE_KINDS[0])).is_equal(Catalogue.FREE_STARS)
	var design: ShellDesign = Shells.design(Shells.plan(_star()))
	assert_bool(shelf.covers(design)).is_false()
	shelf.add_casings(design.casing, 1)
	shelf.add_stars(_star(), 500)
	assert_bool(shelf.covers(design)).is_true()
	var before: int = shelf.star_count(_star())
	shelf.take(design)
	assert_int(shelf.star_count(_star())).is_equal(before - design.used()[_star()])
	var stored: Dictionary = JSON.parse_string(JSON.stringify(shelf.to_dict()))
	assert_dict(Stock.from_dict(stored).stars).is_equal(shelf.stars)


func test_a_mould_can_be_filled_without_gaps() -> void:
	for tool: Catalogue.Tool in [Catalogue.Tool.HEART, Catalogue.Tool.STAR]:
		for casing: int in [Casings.Id.THREE, Casings.Id.FOUR, Casings.Id.SIX]:
			var slots: PackedVector3Array = BenchGeometry.slots(
				tool, casing, BenchGeometry.Layer.PLATE, 0.0
			)
			var bench: BenchState = BenchState.new(_bench.stock)
			_bench.stock.add_casings(casing, 1)
			_bench.stock.add_stars(_star(), 400)
			bench.choose_casing(casing)
			bench.advance()
			for slot: Vector3 in slots:
				var at: Vector2 = Vector2(slot.x, slot.z)
				bench.lay(tool, BenchGeometry.Layer.PLATE, at, _star())
			assert_int(bench.points().size()).is_equal(slots.size())


func _finished() -> void:
	_bench.advance()
	_lay(Vector2(0.4, 0.0), 3)
	_bench.advance()
	_bench.pour_charge(0.4)
	_bench.advance()
	_bench.close()
	_bench.advance()
	_bench.advance()


func test_every_step_opens_again_and_leads_straight_back() -> void:
	_finished()
	assert_int(_bench.step).is_equal(BenchState.Step.READY)
	assert_bool(_bench.go_to(BenchState.Step.CHARGE)).is_true()
	_bench.pour_charge(0.2)
	assert_bool(_bench.go_to(BenchState.Step.READY)).is_true()
	assert_float(_bench.design.charge).is_equal_approx(0.6, 0.001)
	assert_int(_bench.points().size()).is_equal(3)
	_bench.go_to(BenchState.Step.STARS)
	_bench.clear_half()
	assert_bool(_bench.can_go_to(BenchState.Step.READY)).is_false()
	assert_bool(_bench.can_go_to(BenchState.Step.CASING)).is_true()
	_bench.reset()
	assert_bool(_bench.can_go_to(BenchState.Step.STARS)).is_false()


## The names of the steps are the only way to the first half once there are two.
func test_two_halves_take_turns() -> void:
	_bench.advance()
	_lay(Vector2(0.4, 0.0))
	_bench.advance()
	_bench.advance()
	_bench.open_other_half()
	_lay(Vector2(0.0, 0.4), 2)
	_bench.advance()
	assert_int(_bench.step).is_equal(BenchState.Step.CLOSE)
	_bench.go_to(BenchState.Step.STARS)
	assert_int(_bench.points().size()).is_equal(2)
	_bench.go_to(BenchState.Step.STARS)
	assert_int(_bench.points().size()).is_equal(1)


func test_one_size_of_casing_is_no_question() -> void:
	_bench.open()
	assert_int(_bench.step).is_equal(BenchState.Step.CASING)
	var shelf: Stock = Stock.new()
	shelf.refill()
	var bench: BenchState = BenchState.new(shelf)
	bench.open()
	assert_int(bench.step).is_equal(BenchState.Step.STARS)
	assert_int(bench.design.casing).is_equal(Casings.Id.THREE)
	assert_bool(bench.go_to((bench.step - 1) as BenchState.Step)).is_false()


func test_a_refused_star_says_why() -> void:
	_bench.advance()
	_lay(Vector2(0.3, 0.3))
	assert_int(_bench.refused).is_equal(BenchState.Refusal.NONE)
	_lay(Vector2(0.3, 0.3))
	assert_int(_bench.refused).is_equal(BenchState.Refusal.TOO_CLOSE)
	_bench.lay(Catalogue.Tool.HAND, BenchGeometry.Layer.OUTER, Vector2(0.0, -0.6), 9999)
	assert_int(_bench.refused).is_equal(BenchState.Refusal.NO_STOCK)
	var beside: Vector2 = Vector2(0.9, 0.9)
	_bench.lay(Catalogue.Tool.HEART, BenchGeometry.Layer.PLATE, beside, Catalogue.FREE_KINDS[0])
	assert_int(_bench.refused).is_equal(BenchState.Refusal.BESIDE)
