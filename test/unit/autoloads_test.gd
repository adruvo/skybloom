extends GdUnitTestSuite
## The autoloads are thin, these tests prove they push values into the engine.

var _dir: String
var _device_changes: Array[int] = []
var _toasts: Array[String] = []


func before() -> void:
	_dir = create_temp_dir("autoloads")


func before_test() -> void:
	_device_changes = []
	_toasts = []
	var settings_path: String = _dir.path_join("settings.cfg")
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(settings_path)
	Settings.use_path(settings_path)
	SaveStore.new(_dir.path_join("save.json")).delete_all()
	Save.use_path(_dir.path_join("save.json"))


func after() -> void:
	Settings.use_path(_dir.path_join("unused.cfg"))
	Settings.set_language("en")
	InputHints.set_device(InputGlyphs.Device.KEYBOARD)


func _on_device(device: int) -> void:
	_device_changes.append(device)


func _on_toast(text: String) -> void:
	_toasts.append(text)


func _bus_db(bus: StringName) -> float:
	return AudioServer.get_bus_volume_db(AudioServer.get_bus_index(bus))


func test_audio_bus_layout() -> void:
	for bus: StringName in [&"Master", &"Music", &"SFX", &"UI"]:
		assert_int(AudioServer.get_bus_index(bus)).is_greater_equal(0)
	assert_str(String(AudioServer.get_bus_send(AudioServer.get_bus_index(&"UI")))).is_equal(
		"Master"
	)


func test_volume_settings_reach_the_buses() -> void:
	Settings.set_master_volume(0.5)
	Settings.set_music_volume(0.25)
	Settings.set_sfx_volume(0.0)
	assert_float(_bus_db(&"Master")).is_equal_approx(linear_to_db(0.5), 0.01)
	assert_float(_bus_db(&"Music")).is_equal_approx(linear_to_db(0.25), 0.01)
	assert_bool(AudioServer.is_bus_mute(AudioServer.get_bus_index(&"SFX"))).is_true()
	assert_bool(AudioServer.is_bus_mute(AudioServer.get_bus_index(&"UI"))).is_true()
	Settings.set_sfx_volume(1.0)
	assert_bool(AudioServer.is_bus_mute(AudioServer.get_bus_index(&"SFX"))).is_false()
	Settings.set_master_volume(9.0)
	assert_float(Settings.data.master_volume).is_equal(1.0)


func test_simple_settings_apply() -> void:
	Settings.set_ui_scale(1.25)
	assert_float(get_tree().root.content_scale_factor).is_equal_approx(1.25, 0.001)
	Settings.set_ui_scale(1.0)
	Settings.set_reduced_motion(true)
	assert_bool(Juice.reduced_motion).is_true()
	Settings.set_reduced_motion(false)
	Settings.set_photosensitive(true)
	assert_bool(Settings.data.photosensitive).is_true()
	Settings.set_photosensitive(false)
	Settings.set_star_marks(true)
	assert_bool(Settings.data.star_marks).is_true()
	Settings.set_toggle_holds(true)
	assert_bool(Settings.data.toggle_holds).is_true()
	Settings.set_quality(7)
	assert_int(Settings.data.quality).is_equal(SettingsData.QUALITY_MAX)
	Settings.set_vsync(false)
	assert_bool(Settings.data.vsync).is_false()
	Settings.set_window_mode(SettingsData.WindowMode.WINDOWED)
	assert_int(Settings.data.window_mode).is_equal(SettingsData.WindowMode.WINDOWED)


func test_language_setting_changes_locale() -> void:
	Settings.set_language("sk")
	assert_str(TranslationServer.get_locale()).is_equal("sk")
	assert_str(Settings.current_language()).is_equal("sk")
	Settings.set_language("en")
	assert_str(tr("MENU_QUIT")).is_equal("Quit")


func test_settings_persist_and_are_applied_on_load() -> void:
	Settings.set_master_volume(0.4)
	Settings.set_language("sk")
	assert_int(Settings.save()).is_equal(OK)
	Settings.use_path(_dir.path_join("other.cfg"))
	assert_float(Settings.data.master_volume).is_equal(1.0)
	Settings.use_path(_dir.path_join("settings.cfg"))
	assert_float(Settings.data.master_volume).is_equal_approx(0.4, 0.001)
	assert_float(_bus_db(&"Master")).is_equal_approx(linear_to_db(0.4), 0.01)
	assert_str(TranslationServer.get_locale()).is_equal("sk")


func test_rebind_replaces_only_the_same_device_kind() -> void:
	var key: InputEventKey = InputEventKey.new()
	key.physical_keycode = KEY_K
	Settings.rebind(&"use", key)
	assert_str(InputGlyphs.action_text(&"use", InputGlyphs.Device.KEYBOARD)).is_equal("K")
	assert_str(InputGlyphs.action_text(&"use", InputGlyphs.Device.GAMEPAD)).is_equal("A")
	var pad: InputEventJoypadButton = InputEventJoypadButton.new()
	pad.button_index = JOY_BUTTON_Y
	Settings.rebind(&"use", pad)
	assert_str(InputGlyphs.action_text(&"use", InputGlyphs.Device.GAMEPAD)).is_equal("Y")
	assert_str(InputGlyphs.action_text(&"use", InputGlyphs.Device.KEYBOARD)).is_equal("K")
	Settings.rebind(&"no_such_action", key)


func test_bindings_survive_save_and_reset_restores_defaults() -> void:
	var key: InputEventKey = InputEventKey.new()
	key.physical_keycode = KEY_P
	Settings.rebind(&"pause", key)
	Settings.save()
	Settings.use_path(_dir.path_join("other.cfg"))
	Settings.set_language("en")
	assert_str(InputGlyphs.action_text(&"pause", InputGlyphs.Device.KEYBOARD)).is_equal("Escape")
	Settings.use_path(_dir.path_join("settings.cfg"))
	Settings.set_language("en")
	assert_str(InputGlyphs.action_text(&"pause", InputGlyphs.Device.KEYBOARD)).is_equal("P")
	Settings.reset_bindings()
	assert_str(InputGlyphs.action_text(&"pause", InputGlyphs.Device.KEYBOARD)).is_equal("Escape")
	assert_str(InputGlyphs.action_text(&"pause", InputGlyphs.Device.GAMEPAD)).is_equal("Start")


func test_reset_to_defaults() -> void:
	Settings.set_master_volume(0.1)
	Settings.set_reduced_motion(true)
	Settings.reset_to_defaults()
	assert_float(Settings.data.master_volume).is_equal(1.0)
	assert_bool(Juice.reduced_motion).is_false()
	assert_float(_bus_db(&"Master")).is_equal_approx(0.0, 0.01)


func test_save_autoload_round_trip() -> void:
	assert_dict(Fields.table(Save.data, "story")).is_empty()
	Save.data["story"] = {"money": 33}
	assert_int(Save.save_game()).is_equal(OK)
	Save.data = {}
	Save.load_game()
	assert_int(Fields.whole(Fields.table(Save.data, "story"), "money")).is_equal(33)


func test_save_autoload_reports_recovery_with_a_toast() -> void:
	Events.toast_requested.connect(_on_toast)
	DirAccess.copy_absolute("res://test/fixtures/saves/corrupt.json", _dir.path_join("save.json"))
	Save.load_game()
	await get_tree().process_frame
	await get_tree().process_frame
	Events.toast_requested.disconnect(_on_toast)
	assert_array(_toasts).contains(["TOAST_SAVE_RESET"])
	assert_dict(Fields.table(Save.data, "story")).is_empty()


func test_audio_finds_its_files_by_name() -> void:
	for sound: StringName in [&"ui_hover", &"star_lay_4", &"break_0", &"whistle_2", &"bay"]:
		assert_bool(Audio.has_sound(sound)).override_failure_message(sound).is_true()
	assert_bool(Audio.has_sound(&"no_such_sound")).is_false()
	Audio.play_ui(&"ui_click")
	Audio.play_sfx(&"star_lay_0", 0.1)


func test_every_sound_named_in_code_exists() -> void:
	var calls: RegEx = RegEx.create_from_string('(?:play_sfx|play_ui|start_loop)\\(&"([a-z_]+)"')
	var count: int = 0
	for path: String in _scripts("res://src"):
		for found: RegExMatch in calls.search_all(FileAccess.get_file_as_string(path)):
			count += 1
			var sound: String = found.get_string(1)
			(
				assert_bool(Audio.has_sound(StringName(sound)))
				. override_failure_message(sound)
				. is_true()
			)
	assert_int(count).is_greater(30)
	for kind: int in FireworkSound.NAMES:
		for variation: int in FireworkSound.VARIATIONS:
			var bang: String = "%s_%d" % [FireworkSound.NAMES[kind], variation]
			assert_bool(Audio.has_sound(StringName(bang))).is_true()


func test_music_changes_only_for_another_piece() -> void:
	Audio.play_music(&"music_menu")
	Audio.play_music(&"music_workshop")
	assert_str(Audio.music_name()).is_equal("music_workshop")
	Audio.start_loop(&"pour")
	Audio.stop_loop(&"pour")


func test_buttons_get_ui_sounds_automatically() -> void:
	var button: Button = auto_free(Button.new())
	add_child(button)
	assert_bool(button.pressed.is_connected(Audio.play_ui)).is_true()


func test_input_hints_follow_last_device() -> void:
	InputHints.set_device(InputGlyphs.Device.KEYBOARD)
	Events.input_device_changed.connect(_on_device)
	InputHints.set_device(InputGlyphs.Device.GAMEPAD)
	InputHints.set_device(InputGlyphs.Device.GAMEPAD)
	assert_str(InputHints.glyph(&"ui_accept")).is_equal("A")
	InputHints.set_device(InputGlyphs.Device.KEYBOARD)
	assert_str(InputHints.glyph(&"ui_accept")).is_equal("Enter")
	Events.input_device_changed.disconnect(_on_device)
	assert_array(_device_changes).is_equal(
		[InputGlyphs.Device.GAMEPAD, InputGlyphs.Device.KEYBOARD]
	)


func test_scene_router_knows_existing_scenes() -> void:
	assert_bool(ResourceLoader.exists(SceneRouter.MAIN_MENU)).is_true()
	assert_bool(ResourceLoader.exists(SceneRouter.GAME)).is_true()
	assert_bool(SceneRouter.is_transitioning).is_false()
	assert_str(str(ProjectSettings.get_setting("application/run/main_scene"))).is_equal(
		SceneRouter.MAIN_MENU
	)


func test_toast_shows_message_from_event_bus() -> void:
	Events.toast_requested.emit("TOAST_SETTINGS_RESET")
	assert_str(SceneRouter.toast_text()).is_equal("TOAST_SETTINGS_RESET")


func _scripts(folder: String) -> PackedStringArray:
	var result: PackedStringArray = PackedStringArray()
	for file: String in DirAccess.get_files_at(folder):
		if file.ends_with(".gd"):
			result.append(folder.path_join(file))
	for child: String in DirAccess.get_directories_at(folder):
		result.append_array(_scripts(folder.path_join(child)))
	return result
