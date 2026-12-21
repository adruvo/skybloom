extends GdUnitTestSuite
## The analyser judges the sky: other stars, other words.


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
	assert_int(BloomShape.best(BloomShape.fits(points))).is_equal(BloomShape.Id.FREE)


func test_crackle_is_louder_and_willow_softer_and_longer_than_peony() -> void:
	var peony: BloomTraits = Shells.traits(Shells.plan(Shells.kind(StarFamilies.Id.PEONY)))
	var crackle: BloomTraits = Shells.traits(Shells.plan(Shells.kind(StarFamilies.Id.CRACKLE)))
	var willow: BloomTraits = Shells.traits(Shells.plan(Shells.kind(StarFamilies.Id.WILLOW)))
	assert_float(crackle.loudness).is_greater(peony.loudness)
	assert_float(willow.softness).is_greater(peony.softness)
	assert_float(willow.duration).is_greater(peony.duration)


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
