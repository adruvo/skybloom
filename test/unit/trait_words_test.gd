extends GdUnitTestSuite
## What the gauge and the test flight say in numbers.


func _traits() -> BloomTraits:
	return Shells.traits(Shells.plan(Catalogue.FREE_KINDS[0]))


func test_a_wish_in_numbers_is_answered_in_numbers() -> void:
	var said: PackedStringArray = TraitWords.numbers(Wishes.find("LENE_SPEC"), _traits(), false)
	assert_int(said.size()).is_equal(3)
	assert_str(" ".join(said)).contains(str(_traits().lights))


func test_a_wish_in_words_keeps_its_numbers_to_itself() -> void:
	(
		assert_array(Array(TraitWords.numbers(Wishes.find("EDVIN_HARBOUR"), _traits(), false)))
		. is_empty()
	)


func test_the_gauge_reads_everything_in_both_languages() -> void:
	var wish: Wish = Wishes.find("MARTA_OVEN")
	for language: String in ["en", "sk"]:
		TranslationServer.set_locale(language)
		var said: PackedStringArray = TraitWords.numbers(wish, _traits(), true)
		assert_int(said.size()).is_greater(3)
		assert_str(" ".join(said)).not_contains("NUMBER_").not_contains("%")
	TranslationServer.set_locale("en")
