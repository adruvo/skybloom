extends GdUnitTestSuite
## The analyser judges the sky: other stars, other words.

## Share of a half that the first bowl leaves to the one inside it.
const ROOM_INSIDE: float = 0.1


func test_it_recognises_the_figures_of_the_moulds() -> void:
	var star: int = Shells.kind(StarFamilies.Id.PEONY)
	var expected: Dictionary[int, int] = {
		Catalogue.Tool.POUR: BloomShape.Id.BALL,
		Catalogue.Tool.RING: BloomShape.Id.RING,
		Catalogue.Tool.HEART: BloomShape.Id.HEART,
		Catalogue.Tool.STAR: BloomShape.Id.STAR,
	}
	for tool: int in expected:
		var traits: BloomTraits = Shells.traits(Shells.plan(star, tool as Catalogue.Tool))
		assert_int(traits.shape).override_failure_message(Catalogue.TOOL_KEYS[tool]).is_equal(
			expected[tool]
		)


func test_a_handful_of_stars_is_no_shape() -> void:
	var points: PackedVector3Array = [Vector3.UP, Vector3.LEFT]
	assert_int(BloomShape.best(BloomShape.fits(points, points))).is_equal(BloomShape.Id.FREE)


## Whoever pours the outer bowl first has room for only a few stars inside, and they count.
func test_a_ball_in_a_ball_reads_as_one_whatever_was_laid_first() -> void:
	var inside: Array[BenchGeometry.Layer] = [BenchGeometry.Layer.MIDDLE, BenchGeometry.Layer.CORE]
	for casing: int in Casings.Id.EIGHT + 1:
		for small: BenchGeometry.Layer in inside:
			for order: Array in [
				[BenchGeometry.Layer.OUTER, small], [small, BenchGeometry.Layer.OUTER]
			]:
				for charge: float in [0.3, 0.45, 0.6, 0.8]:
					var design: ShellDesign = _poured(casing, order)
					design.charge = charge
					var traits: BloomTraits = BloomAnalyser.measure(BloomBuilder.build(design))
					var label: String = (
						"casing %d, layers %s, charge %.2f" % [casing, order, charge]
					)
					assert_int(traits.shape).override_failure_message(label).is_equal(
						BloomShape.Id.DOUBLE
					)
					(
						assert_float(WishTrait.in_shape(BloomShape.Id.DOUBLE).score(traits))
						. override_failure_message(label)
						. is_equal(1.0)
					)
					assert_float(WishTrait.in_shape(BloomShape.Id.BALL).score(traits)).is_equal(1.0)


## Whoever starts at the rim runs out of room before the bottom of the bowl. From the shore the
## inner bloom shines exactly there.
func test_an_outer_bowl_that_is_open_at_the_bottom_still_surrounds_the_inner_one() -> void:
	for casing: int in Casings.Id.EIGHT + 1:
		var design: ShellDesign = _poured(casing, [BenchGeometry.Layer.MIDDLE])
		var outside: PackedVector3Array = BenchGeometry.slots(
			Catalogue.Tool.POUR, casing, BenchGeometry.Layer.OUTER, 0.0
		)
		for slot: Vector3 in outside:
			if slot.y > -0.5 and design.lower.size() < design.half_capacity():
				design.lower.append(slot)
				design.lower_kinds.append(Shells.kind(StarFamilies.Id.PEONY))
		var traits: BloomTraits = BloomAnalyser.measure(BloomBuilder.build(design))
		assert_int(traits.shape).is_equal(BloomShape.Id.DOUBLE)


func test_half_a_bowl_outside_does_not_surround_anything() -> void:
	var design: ShellDesign = _poured(Casings.Id.FOUR, [BenchGeometry.Layer.CORE])
	var outside: PackedVector3Array = BenchGeometry.slots(
		Catalogue.Tool.POUR, Casings.Id.FOUR, BenchGeometry.Layer.OUTER, 0.0
	)
	for slot: Vector3 in outside:
		if slot.x > 0.3:
			design.lower.append(slot)
			design.lower_kinds.append(Shells.kind(StarFamilies.Id.PEONY))
	var traits: BloomTraits = BloomAnalyser.measure(BloomBuilder.build(design))
	assert_int(traits.shape).is_not_equal(BloomShape.Id.DOUBLE)


func test_one_bowl_is_only_a_ball() -> void:
	for casing: int in Casings.Id.EIGHT + 1:
		var design: ShellDesign = _poured(casing, [BenchGeometry.Layer.OUTER])
		var traits: BloomTraits = BloomAnalyser.measure(BloomBuilder.build(design))
		assert_int(traits.shape).is_equal(BloomShape.Id.BALL)
		assert_float(WishTrait.in_shape(BloomShape.Id.DOUBLE).score(traits)).is_less(0.6)


## Layers poured one after the other, as at the bench. The first leaves room for the second.
func _poured(casing: int, layers: Array) -> ShellDesign:
	var design: ShellDesign = ShellDesign.new()
	design.casing = casing
	design.charge = 0.45
	design.wraps = ShellDesign.MAX_WRAPS
	var kept: int = ceili(float(design.half_capacity()) * ROOM_INSIDE)
	for index: int in layers.size():
		var room: int = design.half_capacity() - kept * (layers.size() - 1 - index)
		var layer: BenchGeometry.Layer = layers[index]
		var places: PackedVector3Array = BenchGeometry.slots(
			Catalogue.Tool.POUR, casing, layer, 0.0
		)
		for slot: Vector3 in places:
			if design.lower.size() < room:
				design.lower.append(slot)
				design.lower_kinds.append(Shells.kind(StarFamilies.Id.PEONY))
	return design


func test_crackle_is_louder_and_willow_softer_and_longer_than_peony() -> void:
	var peony: BloomTraits = Shells.traits(Shells.plan(Shells.kind(StarFamilies.Id.PEONY)))
	var crackle: BloomTraits = Shells.traits(Shells.plan(Shells.kind(StarFamilies.Id.CRACKLE)))
	var willow: BloomTraits = Shells.traits(Shells.plan(Shells.kind(StarFamilies.Id.WILLOW)))
	assert_float(crackle.loudness).is_greater(peony.loudness)
	assert_float(willow.softness).is_greater(peony.softness)
	assert_float(willow.duration).is_greater(peony.duration)


## Every star burns a little longer or shorter than the next. Two shells that only a scale could
## tell apart have to last equally long for the crowd.
func test_a_hair_of_charge_does_not_change_how_long_a_shell_stays() -> void:
	for family: int in [StarFamilies.Id.WILLOW, StarFamilies.Id.STROBE, StarFamilies.Id.RAIN]:
		var shortest: float = INF
		var longest: float = 0.0
		for step: int in 8:
			var plan: ShellPlan = Shells.plan(Shells.kind(family))
			plan.charge = 0.42 + 0.003 * float(step)
			var lasts: float = Shells.traits(plan).duration
			shortest = minf(shortest, lasts)
			longest = maxf(longest, lasts)
		assert_float(longest - shortest).is_less(0.21)


func test_colour_and_warmth_come_from_the_light() -> void:
	var red: BloomTraits = Shells.traits(
		Shells.plan(Shells.kind(StarFamilies.Id.PEONY, StarColours.Id.RED))
	)
	var blue: BloomTraits = Shells.traits(
		Shells.plan(Shells.kind(StarFamilies.Id.PEONY, StarColours.Id.BLUE))
	)
	assert_int(red.main_colour()).is_equal(StarColours.Id.RED)
	assert_int(blue.main_colour()).is_equal(StarColours.Id.BLUE)
	assert_float(red.warmth).is_greater(0.5)
	assert_float(blue.warmth).is_less(0.0)


func test_a_changing_star_is_a_surprise_with_contrast() -> void:
	var changing: int = StarKind.pack(
		StarFamilies.Id.CHANGING, StarColours.Id.VIOLET, StarColours.Id.LEMON
	)
	var traits: BloomTraits = Shells.traits(Shells.plan(changing))
	var plain: BloomTraits = Shells.traits(Shells.plan(Shells.kind(StarFamilies.Id.PEONY)))
	assert_float(traits.surprise).is_greater(plain.surprise + 0.3)
	assert_float(traits.contrast).is_greater(plain.contrast)


func test_plain_words_follow_the_numbers() -> void:
	var traits: BloomTraits = BloomTraits.new()
	traits.palette.resize(StarColours.COUNT)
	traits.palette[StarColours.Id.GREEN] = 1.0
	traits.shape = BloomShape.Id.RING
	traits.size = 90.0
	var words: PackedStringArray = TraitWords.words(traits)
	assert_int(words.size()).is_equal(6)
	assert_str(words[0]).is_equal(tr("COLOUR_GREEN"))
	assert_str(words[2]).is_equal(tr("WORD_SIZE_2"))
	assert_str(TraitWords.sentence(traits)).contains(tr("SHAPE_RING"))


## From the shore the two rings of a mirrored bowl lie one behind the other.
func test_a_ring_laid_in_the_bowl_is_a_ring_and_no_ball() -> void:
	for away: float in [0.55, 0.7, 0.88]:
		var design: ShellDesign = ShellDesign.new()
		design.wraps = ShellDesign.MAX_WRAPS
		for index: int in 14:
			var place: Vector2 = Vector2.from_angle(TAU * float(index) / 14.0) * away
			design.lower.append(BenchGeometry.on_layer(BenchGeometry.Layer.OUTER, place))
			design.lower_kinds.append(Shells.kind(StarFamilies.Id.PEONY))
		var traits: BloomTraits = BloomAnalyser.measure(BloomBuilder.build(design))
		assert_int(traits.shape).is_equal(BloomShape.Id.RING)
		assert_float(traits.shape_fits[BloomShape.Id.BALL]).is_less(0.2)
