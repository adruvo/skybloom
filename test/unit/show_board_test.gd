extends GdUnitTestSuite
## What lies around the programme: the photographs, their swatches, and the music that listens.


func _recipes() -> Array[Recipe]:
	var result: Array[Recipe] = []
	for colour: int in [StarColours.Id.RED, StarColours.Id.GREEN, StarColours.Id.WHITE]:
		for number: int in 5:
			var kind: int = StarKind.pack(StarFamilies.Id.PEONY, colour)
			var ball: ShellDesign = ShellDesign.ball(Casings.Id.THREE, kind, 10 + number)
			result.append(Recipe.new("BALL", ball, 0.0))
	return result


func test_a_swatch_leaves_only_shells_with_its_colour() -> void:
	var recipes: Array[Recipe] = _recipes()
	var red: PackedInt32Array = PackedInt32Array([StarColours.Id.RED, StarColours.Id.CRIMSON])
	assert_bool(ShellSieve.has_colour(recipes[0], red)).is_true()
	assert_bool(ShellSieve.has_colour(recipes[5], red)).is_false()
	assert_bool(ShellSieve.has_colour(recipes[5], PackedInt32Array())).is_true()


func test_there_is_a_swatch_only_for_colours_that_are_there() -> void:
	var filter: ShellFilter = auto_free(ShellFilter.new(_recipes()))
	assert_int(filter.swatches()).is_equal(4)


func test_a_colour_that_changes_counts_with_both() -> void:
	var kind: int = StarKind.pack(
		StarFamilies.Id.CHANGING, StarColours.Id.VIOLET, StarColours.Id.LEMON
	)
	var recipe: Recipe = Recipe.new("BALL", ShellDesign.ball(Casings.Id.THREE, kind, 12), 0.0)
	for colour: int in [StarColours.Id.VIOLET, StarColours.Id.LEMON]:
		assert_bool(ShellSieve.has_colour(recipe, PackedInt32Array([colour]))).is_true()


func test_many_photographs_lie_on_several_boards() -> void:
	var cards: PlanCards = auto_free(PlanCards.new(_recipes()))
	cards.size = Vector2(320.0, 220.0)
	assert_int(cards.pages()).is_equal(3)
	cards.chosen = 14
	assert_int(cards.page()).is_equal(2)
	cards.turn_page(-9)
	assert_int(cards.page()).is_equal(0)


func test_the_filter_moves_the_hand_to_a_shell_it_can_see() -> void:
	var cards: PlanCards = auto_free(PlanCards.new(_recipes()))
	cards.size = Vector2(320.0, 220.0)
	var picked: Array[int] = []
	cards.picked.connect(func(index: int) -> void: picked.append(index))
	var sieve: ShellSieve = ShellSieve.new()
	sieve.colours = PackedInt32Array([StarColours.Id.GREEN])
	cards.filter(sieve)
	assert_array(picked).is_equal([5])
	cards.chosen = 9
	cards.walk(1)
	assert_int(picked[-1]).is_equal(5)
	sieve.casing = Casings.Id.TWELVE
	cards.filter(sieve)
	cards.walk(1)
	assert_int(cards.pages()).is_equal(1)
	assert_int(picked.size()).is_equal(2)


func test_a_sieve_asks_for_sound_length_size_and_figure() -> void:
	var loud: Recipe = Recipe.new(
		"BALL", Shells.design(Shells.plan(Shells.kind(StarFamilies.Id.CRACKLE))), 0.0
	)
	var ring: Recipe = Recipe.new(
		"BALL",
		Shells.design(Shells.plan(Shells.kind(StarFamilies.Id.WILLOW), Catalogue.Tool.RING, 0.2)),
		0.0
	)
	for recipe: Recipe in [loud, ring]:
		var traits: BloomTraits = recipe.traits()
		var other: Recipe = ring if recipe == loud else loud
		var sieve: ShellSieve = ShellSieve.new()
		assert_bool(sieve.is_measuring()).is_false()
		sieve.shape = traits.shape
		assert_bool(sieve.passes(recipe)).is_true()
		assert_bool(sieve.passes(other)).is_false()
		sieve.loudness = TraitWords.step_of("LOUDNESS", traits.loudness)
		sieve.duration = TraitWords.step_of("DURATION", traits.duration)
		sieve.casing = recipe.design.casing
		assert_bool(sieve.passes(recipe)).is_true()
		sieve.casing = Casings.Id.TWELVE
		assert_bool(sieve.passes(recipe)).is_false()


func test_slips_go_through_their_words() -> void:
	var filter: ShellFilter = ShellFilter.new(_recipes())
	auto_free(filter)
	add_child(filter)
	var sieves: Array[ShellSieve] = []
	filter.filtered.connect(func(sieve: ShellSieve) -> void: sieves.append(sieve))
	filter._shape.pressed.emit()
	assert_int(sieves[-1].shape).is_not_equal(ShellSieve.ANY)
	filter._casing.pressed.emit()
	assert_int(sieves[-1].casing).is_equal(Casings.Id.THREE)
	filter._casing.pressed.emit()
	assert_int(sieves[-1].casing).is_equal(ShellSieve.ANY)


func test_the_music_starts_so_that_a_bar_ends_with_the_close() -> void:
	for closes_at: float in [41.0, 77.3, 112.9]:
		var from: float = ShowMusic.start_in_piece(closes_at, 0.0)
		assert_float(from).is_between(0.0, ShowMusic.BAR_SECONDS)
		var bars: float = (from + closes_at) / ShowMusic.BAR_SECONDS
		assert_float(absf(bars - roundf(bars))).is_less(0.001)


func test_layers_open_one_after_the_other() -> void:
	for feeling: float in [0.0, 0.3, 0.6, 1.0]:
		for layer: int in range(1, ShowMusic.LAYERS.size()):
			var lower: float = ShowMusic.openness(layer - 1, feeling)
			assert_float(ShowMusic.openness(layer, feeling)).is_less_equal(lower)
	assert_float(ShowMusic.openness(0, 0.0)).is_equal(1.0)
	assert_float(ShowMusic.openness(3, 0.5)).is_equal(0.0)
	assert_float(ShowMusic.openness(3, 1.0)).is_equal(1.0)


func test_the_music_follows_the_crowd_and_closes_with_the_last_break() -> void:
	var music: ShowMusic = ShowMusic.new(30.0, 0.0)
	for step: int in 40:
		music.follow(1.0, 1.0, 0.1)
	assert_float(music.levels()[3]).is_greater(0.95)
	music.follow(0.0, 2.0, 0.5)
	assert_float(music.levels()[3]).is_between(0.4, 0.95)
	assert_bool(music.is_closing()).is_false()
	music.follow(0.0, 30.0 - ShowMusic.CHORD_AT, 0.1)
	assert_bool(music.is_closing()).is_true()
	Audio.play_music(&"")
