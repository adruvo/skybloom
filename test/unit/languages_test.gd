extends GdUnitTestSuite
## Every language says everything, keeps the places for numbers and can be written with our fonts.
## Whether it fits is looked at by the two suites of ScreenFit. English and Slovak share two files,
## every other language has one of its own: locale/de.csv.

const HOME: Array[String] = ["en", "sk"]
const PLACES: String = "%[+.\\d]*[sdf]|%%|\\{\\w+\\}"
## We write none of these, and thin blanks are missing in our fonts.
const UNWANTED: String = "\u2014\u2013\u2015\u202f\u2009"
## The two notes in which a word is spelled wrong, and by which the writer is found.
const NOTES: Array[String] = ["SHOW_LONGEST_NIGHT_AFTER_TEXT", "PAGE_30_TEXT"]


## All texts by key and language.
static func _texts() -> Dictionary[String, Dictionary]:
	var result: Dictionary[String, Dictionary] = {}
	for locale: String in GameConfig.SUPPORTED_LOCALES:
		result[locale] = {}
	var paths: PackedStringArray = ["res://locale/strings.csv", "res://locale/story.csv"]
	for locale: String in GameConfig.SUPPORTED_LOCALES:
		if not HOME.has(locale):
			paths.append("res://locale/%s.csv" % locale)
	for path: String in paths:
		var file: FileAccess = FileAccess.open(path, FileAccess.READ)
		var head: PackedStringArray = file.get_csv_line()
		while not file.eof_reached():
			var row: PackedStringArray = file.get_csv_line()
			for column: int in range(1, row.size()):
				result[head[column]][row[0]] = row[column]
	return result


func test_every_language_says_everything_and_nothing_else() -> void:
	var texts: Dictionary[String, Dictionary] = _texts()
	var places: RegEx = RegEx.create_from_string(PLACES)
	for locale: String in texts:
		var faults: PackedStringArray = PackedStringArray()
		for key: String in texts["en"]:
			var says: String = texts[locale].get(key, "")
			var english: String = texts["en"][key]
			if says.strip_edges().is_empty():
				faults.append("nothing for " + key)
			elif _found(places, says) != _found(places, english):
				faults.append("other places for numbers in " + key)
			for sign: String in UNWANTED:
				if says.contains(sign):
					faults.append("U+%04X in %s" % [sign.unicode_at(0), key])
		for key: String in texts[locale]:
			if not texts["en"].has(key):
				faults.append("unknown " + key)
		(
			assert_array(Array(faults))
			. override_failure_message("%s: %s" % [locale, "\n".join(faults)])
			. is_empty()
		)


func test_every_sign_can_be_written() -> void:
	var texts: Dictionary[String, Dictionary] = _texts()
	var names: String = "".join(GameConfig.LOCALE_NAMES.values())
	for locale: String in texts:
		var signs: Dictionary[String, bool] = {}
		for text: String in texts[locale].values():
			for sign: String in text.replace("\n", ""):
				signs[sign] = true
		for easy: bool in [false, true]:
			var theme: Theme = ThemeBuilder.build()
			ThemeBuilder.use_fonts(theme, easy, locale)
			for font: Font in ThemeBuilder.fonts_of(theme):
				var missing: String = ""
				var wanted: String = "".join(signs.keys())
				if font == ThemeBuilder.names_font(theme):
					wanted += names
				for sign: String in wanted:
					if not font.has_char(sign.unicode_at(0)):
						missing += sign
				(
					assert_str(missing)
					. override_failure_message("%s lacks %s" % [locale, missing])
					. is_empty()
				)


func test_every_language_has_a_name_and_a_lexicon() -> void:
	assert_array(GameConfig.LOCALE_NAMES.keys()).is_equal(Array(GameConfig.SUPPORTED_LOCALES))
	for locale: String in GameConfig.SUPPORTED_LOCALES:
		if not HOME.has(locale):
			assert_bool(FileAccess.file_exists("res://docs/languages/%s.md" % locale)).is_true()


## The slip of the tongue has to be the same in both notes, or nobody can find the writer.
func test_both_notes_share_a_word_that_is_nowhere_else() -> void:
	var texts: Dictionary[String, Dictionary] = _texts()
	for locale: String in texts:
		if ThemeBuilder.FAR_SCRIPTS.has(locale) or locale == "en":
			continue
		var shared: PackedStringArray = PackedStringArray()
		var others: PackedStringArray = PackedStringArray()
		for key: String in texts[locale]:
			if not NOTES.has(key):
				others.append_array(_words(str(texts[locale][key])))
		var second: PackedStringArray = _words(str(texts[locale][NOTES[1]]))
		for word: String in _words(str(texts[locale][NOTES[0]])):
			if second.has(word) and not others.has(word):
				shared.append(word)
		assert_array(Array(shared)).override_failure_message(locale + " has no slip").is_not_empty()


static func _found(what: RegEx, text: String) -> PackedStringArray:
	var result: PackedStringArray = PackedStringArray()
	for found: RegExMatch in what.search_all(text):
		result.append(found.get_string())
	return result


static func _words(text: String) -> PackedStringArray:
	var word: RegEx = RegEx.create_from_string("\\p{L}+")
	return _found(word, text.to_lower())
