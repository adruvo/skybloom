extends GdUnitTestSuite
## What the card after a test writes about every part of a wish: name, value and limit.


func after_test() -> void:
	TranslationServer.set_locale("en")


func _traits() -> BloomTraits:
	return Shells.traits(Shells.plan(Catalogue.FREE_KINDS[0]))


func test_every_part_of_every_wish_has_a_name_a_value_and_a_limit() -> void:
	var traits: BloomTraits = _traits()
	for language: String in GameConfig.SUPPORTED_LOCALES:
		TranslationServer.set_locale(language)
		for id: String in Wishes.ids() + Themes.ids():
			var wish: Wish = Wishes.find(id) if Wishes.ids().has(id) else Themes.find(id)
			for asked: WishTrait in wish.traits:
				var lines: Array[TraitReading] = asked.readings(traits)
				assert_array(lines).is_not_empty()
				for line: TraitReading in lines:
					var said: String = ReadingWords.sentence(line)
					assert_bool(line.has_limits()).is_true()
					assert_str(said).not_contains("READING_").not_contains("LIMIT_")
					assert_str(said).not_contains("%s").not_contains("inf")


func test_a_specification_is_answered_with_its_numbers() -> void:
	var traits: BloomTraits = _traits()
	var size: TraitReading = Wishes.find("LENE_SPEC").traits[1].readings(traits)[0]
	assert_str(ReadingWords.value(size)).is_equal("%d m" % roundi(traits.size * 2.0))
	assert_str(ReadingWords.limit(size)).is_equal("100 to 108 m")
	var lights: TraitReading = Wishes.find("LENE_SPEC").traits[0].readings(traits)[0]
	assert_str(ReadingWords.limit(lights)).is_equal("exactly 60")


func test_decimals_are_written_as_the_language_writes_them() -> void:
	assert_str(ReadingWords.decimal(3.44)).is_equal("3.4")
	TranslationServer.set_locale("sk")
	assert_str(ReadingWords.decimal(3.44)).is_equal("3,4")


func test_a_gauge_reads_what_nobody_asked_for() -> void:
	var line: TraitReading = TraitReading.plain(WishTrait.Kind.HEIGHT, _traits())
	assert_bool(line.has_limits()).is_false()
	assert_str(ReadingWords.limit(line)).is_empty()
	assert_str(ReadingWords.sentence(line)).contains(" m")


func test_the_table_has_a_row_for_every_line() -> void:
	var table: ReadingTable = auto_free(ReadingTable.new())
	table.show_wish(Wishes.find("LENE_SPEC"), _traits(), [WishTrait.Kind.DURATION])
	assert_int(table.get_child_count()).is_equal(4)


func test_a_copy_says_what_differs_most() -> void:
	var model: BloomTraits = _traits()
	var copy: WishTrait = WishTrait.like(model)
	var other: BloomTraits = Shells.traits(
		Shells.plan(Shells.kind(StarFamilies.Id.PEONY, StarColours.Id.BLUE))
	)
	assert_bool(copy.is_met(model)).is_true()
	assert_int(copy.least_alike(other)).is_equal(WishTrait.Kind.COLOURS)
	assert_str(ReadingWords.furthest(WishTrait.Kind.COLOURS)).contains(tr("READING_COLOURS"))
