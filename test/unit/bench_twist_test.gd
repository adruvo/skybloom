extends GdUnitTestSuite
## What is different at the bench for some commissions, and what the bought machines do.

const HAND: Catalogue.Tool = Catalogue.Tool.HAND
const PLATE: BenchGeometry.Layer = BenchGeometry.Layer.PLATE
const OUTER: BenchGeometry.Layer = BenchGeometry.Layer.OUTER


func _amber() -> int:
	return Catalogue.FREE_KINDS[0]


func _bench(twist: BenchTwist, old: ShellDesign = null) -> BenchState:
	var shelf: Stock = Stock.new()
	shelf.refill()
	shelf.add_casings(Casings.Id.FOUR, 1)
	for kind: int in twist.stones:
		shelf.add_stars(kind, twist.stones[kind])
	var bench: BenchState = BenchState.new(shelf)
	bench.twist = twist
	bench.open(old)
	if bench.step == BenchState.Step.CASING:
		bench.advance()
	return bench


func _stroke(bench: BenchState, points: PackedVector2Array) -> void:
	bench.begin_stroke()
	for point: Vector2 in points:
		bench.lay(HAND, PLATE, point, _amber())
	bench.end_stroke()


## Goes on to a later step with a few stars in the bowl.
func _at(bench: BenchState, step: BenchState.Step) -> void:
	bench.lay(HAND, OUTER, Vector2(0.3, 0.3), _amber(), 5)
	while bench.step < step:
		if bench.step == BenchState.Step.CLOSE:
			bench.close()
		else:
			bench.advance()


func test_every_commission_the_reviewer_missed_a_twist_in_has_one() -> void:
	for id: String in [
		"HOLM_WALL",
		"TWINS_SNOW",
		"SIGNE_LEAD",
		"SIGNE_LITTER",
		"ANSELM_LISTS",
		"RASMUS_NAME",
		"EDVIN_SALT",
		"BIRGIT_CROWN",
		"EDVIN_COMPASS",
		"TORVALD_SUN",
		"MARTA_ALL"
	]:
		assert_bool(Wishes.find(id).twist.is_plain()).override_failure_message(id).is_false()
	assert_bool(Wishes.find("ANSELM_MINUTE").twist.wants_all_paper).is_true()
	assert_bool(Wishes.find("BIRGIT_QUESTION").twist.is_upside_down).is_true()
	assert_bool(Wishes.find("ANSELM_K").twist.is_dark).is_true()
	assert_bool(Wishes.find("MARTA_OVEN").twist.is_plain()).is_true()


func test_pim_throws_one_in_and_one_undo_takes_both_back() -> void:
	var bench: BenchState = _bench(BenchTwist.with_helper(BenchTwist.Helper.PIM))
	_stroke(bench, [Vector2(0.4, 0.0)])
	assert_int(bench.points().size()).is_equal(2)
	bench.undo()
	assert_int(bench.points().size()).is_equal(0)
	assert_int(bench.helped).is_equal(0)


func test_the_kitten_takes_one_star_once() -> void:
	var bench: BenchState = _bench(BenchTwist.with_helper(BenchTwist.Helper.KITTEN))
	_stroke(bench, PlanPacker.circle_places(7, bench.design.casing))
	assert_int(bench.design.star_count()).is_equal(6)
	assert_str(TwistNote.now(bench, HAND)).is_equal("TWIST_KITTEN")
	var data: Dictionary = bench.to_dict()
	bench.read(data)
	_stroke(bench, PlanPacker.circle_places(7, bench.design.casing))
	assert_int(bench.design.star_count()).is_equal(7)
	assert_str(TwistNote.now(bench, HAND)).is_empty()


func test_ines_adds_one_spoonful() -> void:
	var bench: BenchState = _bench(BenchTwist.with_helper(BenchTwist.Helper.INES))
	_at(bench, BenchState.Step.CHARGE)
	for again: int in 2:
		bench.begin_stroke()
		bench.pour_charge(0.3)
		bench.end_stroke()
	assert_float(bench.design.charge).is_equal_approx(0.6 + BenchHelper.INES_SCOOP, 0.001)


func test_marta_takes_from_the_biggest_heap() -> void:
	var bench: BenchState = BenchState.new(OldShells.bakery_drawer())
	bench.twist = BenchTwist.with_helper(BenchTwist.Helper.MARTA)
	bench.open()
	PlanPacker.sweep(bench, Catalogue.Tool.POUR, OUTER, _amber())
	PlanPacker.sweep(bench, Catalogue.Tool.POUR, BenchGeometry.Layer.MIDDLE, _amber())
	assert_int(bench.design.star_count()).is_equal(208)
	for kind: int in bench.stock.stars:
		assert_int(bench.left_of(kind)).is_equal(0)


func test_the_dogs_hear_how_loud_a_shell_will_be() -> void:
	var ears: DogEars = DogEars.new()
	var shell: ShellDesign = ShellDesign.ball(Casings.Id.SIX, _amber(), 80)
	var says: PackedStringArray = PackedStringArray()
	for charge: float in [0.0, 0.3, 0.42, 1.0]:
		shell.charge = charge
		var loudness: float = BloomAnalyser.loudness(BloomBuilder.build(shell))
		var quiet: bool = loudness <= Wishes.find("SIGNE_LEAD").traits[0].high
		assert_bool(ears.says(shell) != "DOGS_HIDE").is_equal(quiet)
		says.append(ears.says(shell))
	assert_str(says[0]).is_equal("DOGS_SLEEP")
	assert_str(says[3]).is_equal("DOGS_HIDE")


func test_a_cut_fuse_and_a_little_powder_stay_as_they_are() -> void:
	var cut: BenchState = _bench(BenchTwist.with_fuse(0.1))
	_at(cut, BenchState.Step.READY)
	assert_float(cut.design.fuse).is_equal_approx(0.1, 0.001)
	assert_bool(cut.go_to(BenchState.Step.FUSE)).is_false()
	cut.load_design(ShellDesign.ball(Casings.Id.FOUR, _amber(), 40))
	assert_float(cut.design.fuse).is_equal_approx(0.1, 0.001)
	var poor: BenchState = _bench(BenchTwist.with_powder(0.3))
	_at(poor, BenchState.Step.CHARGE)
	poor.pour_charge(0.9)
	assert_float(poor.design.charge).is_equal_approx(0.3, 0.001)


func test_all_ten_lists_are_wrapped_one_by_one() -> void:
	var bench: BenchState = _bench(BenchTwist.with_own_paper())
	bench.has_belt = true
	_at(bench, BenchState.Step.WRAP)
	for sheet: int in ShellDesign.MAX_WRAPS:
		assert_bool(bench.advance()).is_false()
		bench.wrap()
		var line: String = tr("WRAP_LIST_%d" % bench.design.wraps)
		assert_str(line).is_not_equal("WRAP_LIST_%d" % bench.design.wraps)
	assert_bool(bench.advance()).is_true()


func test_a_broken_mould_leaves_the_leg_to_the_hand() -> void:
	var mould: Catalogue.Tool = Catalogue.Tool.LETTER_R
	var bench: BenchState = _bench(BenchTwist.with_broken(mould))
	PlanPacker.sweep(bench, mould, PLATE, _amber())
	assert_int(_read(bench.design)).is_not_equal(BloomShape.Id.LETTER_R)
	for at: Vector2 in PlanPacker.mended_places(mould):
		bench.lay(HAND, PLATE, at, _amber())
	assert_int(_read(bench.design)).is_equal(BloomShape.Id.LETTER_R)


func _read(shell: ShellDesign) -> BloomShape.Id:
	var whole: ShellDesign = shell.copy()
	whole.charge = 0.5
	whole.wraps = ShellDesign.MAX_WRAPS
	return BloomAnalyser.measure(BloomBuilder.build(whole)).shape


func test_stones_have_to_go_in_before_the_work_goes_on() -> void:
	var stones: Dictionary[int, int] = OldShells.stones_of_the_chain()
	var bench: BenchState = _bench(BenchTwist.with_stones(stones))
	bench.lay(HAND, OUTER, Vector2.ZERO, _amber())
	assert_bool(bench.advance()).is_false()
	for kind: int in stones:
		bench.lay(HAND, PLATE, Vector2(0.0, 0.8), kind, 5)
	assert_bool(bench.advance()).is_true()
	assert_bool(bench.twist.is_kept_by(ShellDesign.new())).is_false()


func test_only_the_hand_and_a_wheel_without_its_four() -> void:
	var story: Campaign = Campaign.new()
	story.evening = 30
	story.bench.twist = BenchTwist.by_hand()
	assert_array(BenchSetup.tools(story)).is_equal([HAND])
	story.bench.twist = BenchTwist.without_fold(4)
	assert_bool(story.folds().has(4)).is_false()
	assert_bool(story.folds().has(2)).is_true()
	var bench: BenchState = _bench(BenchTwist.by_hand())
	bench.lay(Catalogue.Tool.POUR, OUTER, Vector2.ZERO, _amber())
	assert_int(bench.points().size()).is_equal(0)


func test_the_half_the_mice_had_lies_open_and_the_whole_one_is_no_model_for_it() -> void:
	var bench: BenchState = _bench(BenchTwist.new(), OldShells.last_willow())
	assert_bool(bench.on_upper).is_true()
	assert_int(bench.points().size()).is_equal(0)
	bench.lay(HAND, OUTER, Vector2.ZERO, _amber())
	bench.advance()
	bench.use_mirror()
	assert_bool(bench.design.mirrored).is_false()


func test_belt_and_clock_leave_out_two_steps_that_can_still_be_opened() -> void:
	var bench: BenchState = _bench(BenchTwist.new())
	bench.has_belt = true
	bench.has_clock = true
	_at(bench, BenchState.Step.CLOSE)
	bench.close()
	assert_int(bench.step).is_equal(BenchState.Step.READY)
	assert_int(bench.design.wraps).is_equal(ShellDesign.MAX_WRAPS)
	assert_bool(bench.go_to(BenchState.Step.FUSE)).is_true()
	bench.cut_fuse(0.2)
	assert_float(bench.design.fuse).is_equal_approx(0.2, 0.001)


func test_the_double_cup_lays_two_kinds_turn_about() -> void:
	var bench: BenchState = _bench(BenchTwist.new())
	bench.other_kind = Catalogue.FREE_KINDS[1]
	PlanPacker.sweep(bench, Catalogue.Tool.PAIR, OUTER, _amber())
	var used: Dictionary[int, int] = bench.design.used()
	assert_int(used.size()).is_equal(2)
	assert_int(absi(used[_amber()] - used[bench.other_kind])).is_less_equal(2)
