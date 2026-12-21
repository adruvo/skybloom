extends GdUnitTestSuite

const MIN_FONT_SIZE: int = 24


func _csv_rows() -> Array[PackedStringArray]:
	var rows: Array[PackedStringArray] = []
	for path: String in ["res://locale/strings.csv", "res://locale/story.csv"]:
		var file: FileAccess = FileAccess.open(path, FileAccess.READ)
		assert_array(Array(file.get_csv_line())).is_equal(["keys", "en", "sk"])
		while not file.eof_reached():
			var row: PackedStringArray = file.get_csv_line()
			if row.size() > 1:
				rows.append(row)
	return rows


func _source_text(dir_path: String) -> String:
	var text: String = ""
	for file: String in DirAccess.get_files_at(dir_path):
		if file.ends_with(".gd") or file.ends_with(".tscn"):
			text += FileAccess.get_file_as_string(dir_path.path_join(file))
	for dir: String in DirAccess.get_directories_at(dir_path):
		text += _source_text(dir_path.path_join(dir))
	return text


func test_text_colors_have_enough_contrast() -> void:
	assert_float(_contrast(Palette.TEXT, Palette.SURFACE)).is_greater(7.0)
	assert_float(_contrast(Palette.TEXT_DIM, Palette.SURFACE)).is_greater(4.5)
	assert_float(_contrast(Palette.ACCENT_TEXT, Palette.ACCENT)).is_greater(7.0)
	assert_float(_contrast(Palette.ACCENT, Palette.NIGHT)).is_greater(4.5)


func _contrast(a: Color, b: Color) -> float:
	var light: float = maxf(_luminance(a), _luminance(b))
	var dark: float = minf(_luminance(a), _luminance(b))
	return (light + 0.05) / (dark + 0.05)


## Relative luminance as WCAG defines it.
func _luminance(color: Color) -> float:
	var linear: Color = color.srgb_to_linear()
	return 0.2126 * linear.r + 0.7152 * linear.g + 0.0722 * linear.b


func test_theme_builder_defines_every_used_variation() -> void:
	var theme: Theme = ThemeBuilder.build()
	assert_object(theme.default_font).is_not_null()
	assert_int(theme.default_font_size).is_greater_equal(MIN_FONT_SIZE)
	var source: String = _source_text("res://src")
	var regex: RegEx = RegEx.create_from_string('theme_type_variation = &"(\\w+)"')
	var used: Dictionary[String, bool] = {}
	for found: RegExMatch in regex.search_all(source):
		used[found.get_string(1)] = true
	assert_int(used.size()).is_greater(5)
	for variation: String in used:
		assert_str(String(theme.get_type_variation_base(variation))).is_not_empty()


func test_theme_fonts_are_readable_on_steam_deck() -> void:
	# 1280x800 shows the 1920x1080 base at 2/3 size, so 24 px is 16 px on screen.
	var theme: Theme = ThemeBuilder.build()
	for type: String in theme.get_font_size_type_list():
		for item: String in theme.get_font_size_list(type):
			assert_int(theme.get_font_size(item, type)).is_greater_equal(MIN_FONT_SIZE)


func test_theme_has_visible_focus_states() -> void:
	var theme: Theme = ThemeBuilder.build()
	for type: String in ["Button", "PrimaryButton", "SmallButton", "CheckButton"]:
		var focus: StyleBoxFlat = theme.get_stylebox("focus", type)
		assert_int(focus.border_width_left).is_greater_equal(3)
		assert_bool(focus.draw_center).is_false()
	assert_object(theme.get_icon("grabber_highlight", "HSlider")).is_not_null()


func test_saved_theme_resource_matches_builder() -> void:
	var saved: Theme = load("res://src/ui/theme/main_theme.tres")
	var built: Theme = ThemeBuilder.build()
	assert_int(saved.default_font_size).is_equal(built.default_font_size)
	assert_array(Array(saved.get_type_list())).contains_exactly_in_any_order(
		Array(built.get_type_list())
	)
	var saved_button: StyleBoxFlat = saved.get_stylebox("normal", "Button")
	var built_button: StyleBoxFlat = built.get_stylebox("normal", "Button")
	assert_object(saved_button.bg_color).is_equal(built_button.bg_color)
	assert_str(str(ProjectSettings.get_setting("gui/theme/custom"))).is_equal(
		"res://src/ui/theme/main_theme.tres"
	)


func test_theme_icons() -> void:
	var knob: ImageTexture = ThemeIcons.knob(32, Color.WHITE, Color.BLACK)
	assert_object(knob.get_size()).is_equal(Vector2(32.0, 32.0))
	var knob_image: Image = knob.get_image()
	assert_float(knob_image.get_pixel(0, 0).a).is_equal(0.0)
	assert_float(knob_image.get_pixel(16, 16).a).is_equal(1.0)
	var on: Image = ThemeIcons.switch(true, Color.RED, Color.WHITE).get_image()
	var off: Image = ThemeIcons.switch(false, Color.RED, Color.WHITE).get_image()
	assert_object(on.get_size()).is_equal(ThemeIcons.SWITCH_SIZE)
	var right: Vector2i = Vector2i(ThemeIcons.SWITCH_SIZE.x - 22, 22)
	assert_object(on.get_pixelv(right)).is_equal(Color.WHITE)
	assert_object(off.get_pixelv(right)).is_equal(Color.RED)
	assert_float(off.get_pixel(0, 0).a).is_equal(0.0)


func test_every_font_ships_with_its_licence() -> void:
	var licences: int = 0
	for file: String in DirAccess.get_files_at("res://assets/fonts"):
		if file.ends_with("-OFL.txt"):
			licences += 1
	assert_int(licences).is_greater_equal(4)
	for theme_easy: bool in [true, false]:
		var theme: Theme = ThemeBuilder.build()
		ThemeBuilder.use_easy_font(theme, theme_easy)
		assert_object(theme.default_font).is_not_null()


func test_csv_has_en_and_sk_for_every_key() -> void:
	var rows: Array[PackedStringArray] = _csv_rows()
	var seen: Dictionary[String, bool] = {}
	for row: PackedStringArray in rows:
		assert_int(row.size()).is_equal(3)
		assert_str(row[1]).override_failure_message("missing en for " + row[0]).is_not_empty()
		assert_str(row[2]).override_failure_message("missing sk for " + row[0]).is_not_empty()
		assert_bool(seen.has(row[0])).override_failure_message("duplicate " + row[0]).is_false()
		seen[row[0]] = true
	assert_int(seen.size()).is_greater(50)


func test_every_key_used_in_code_is_translated() -> void:
	var keys: Dictionary[String, bool] = {}
	for row: PackedStringArray in _csv_rows():
		keys[row[0]] = true
	var prefixes: String = (
		"MENU|COMMON|QUIT|HINT|SETTINGS|ACTION|PAUSE|GAME|TOAST|BENCH|READY|SHOP|BOOK|PLAN"
		+ "|RULE|RESULT|LAYER|TOOL|CASING|COLOUR|SHAPE|STEP|HELP|STATUS|WEEK_END|REACTION"
	)
	var regex: RegEx = RegEx.create_from_string('"((?:%s)_[A-Z0-9_]+)"' % prefixes)
	var found_keys: int = 0
	for found: RegExMatch in regex.search_all(_source_text("res://src")):
		var key: String = found.get_string(1)
		if key.ends_with("_"):
			continue
		found_keys += 1
		assert_bool(keys.has(key)).override_failure_message("not in strings.csv: " + key).is_true()
	assert_int(found_keys).is_greater(40)
	for action: StringName in Settings.REMAPPABLE_ACTIONS:
		assert_bool(keys.has("ACTION_" + String(action).to_upper())).is_true()


func test_translations_are_loaded_for_both_languages() -> void:
	var before: String = TranslationServer.get_locale()
	TranslationServer.set_locale("en")
	assert_str(tr("MENU_QUIT")).is_equal("Quit")
	TranslationServer.set_locale("sk")
	assert_str(tr("MENU_QUIT")).is_equal("Ukončiť")
	TranslationServer.set_locale(before)


func test_every_family_casing_and_word_has_a_name() -> void:
	var keys: PackedStringArray = PackedStringArray()
	for family: int in StarFamilies.PLAYABLE:
		keys.append(StarFamilies.name_key(family))
		keys.append(StarFamilies.name_key(family) + "_TEXT")
	for casing: int in Casings.COUNT:
		keys.append(Casings.name_key(casing))
	for measure: String in TraitWords.STEPS:
		for step: int in 3:
			keys.append("WORD_%s_%d" % [measure, step])
	for step: String in BenchState.STEP_KEYS:
		keys.append("HINT_" + step)
	for rule: String in Excitement.RULE_KEYS:
		keys.append(rule + "_TEXT")
	for stars: int in 4:
		keys.append("RESULT_TOWN_%d" % stars)
	var known: Dictionary[String, bool] = {}
	for row: PackedStringArray in _csv_rows():
		known[row[0]] = true
	for key: String in keys:
		assert_bool(known.has(key)).override_failure_message("no text for " + key).is_true()


func test_no_text_uses_a_long_dash() -> void:
	for file: String in ["res://locale/strings.csv", "res://locale/story.csv"]:
		var text: String = FileAccess.get_file_as_string(file)
		assert_bool(text.contains(char(0x2014)) or text.contains(char(0x2013))).is_false()
