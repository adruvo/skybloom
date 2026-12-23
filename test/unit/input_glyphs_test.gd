extends GdUnitTestSuite


func before_test() -> void:
	TranslationServer.set_locale("en")


func _key(code: Key) -> InputEventKey:
	var event: InputEventKey = InputEventKey.new()
	event.physical_keycode = code
	return event


func _button(index: JoyButton) -> InputEventJoypadButton:
	var event: InputEventJoypadButton = InputEventJoypadButton.new()
	event.button_index = index
	return event


func _axis(axis: JoyAxis, value: float) -> InputEventJoypadMotion:
	var event: InputEventJoypadMotion = InputEventJoypadMotion.new()
	event.axis = axis
	event.axis_value = value
	return event


func test_device_for_event() -> void:
	assert_int(InputGlyphs.device_for_event(_key(KEY_A))).is_equal(InputGlyphs.Device.KEYBOARD)
	assert_int(InputGlyphs.device_for_event(_button(JOY_BUTTON_A))).is_equal(
		InputGlyphs.Device.GAMEPAD
	)
	assert_int(InputGlyphs.device_for_event(_axis(JOY_AXIS_LEFT_X, 0.9))).is_equal(
		InputGlyphs.Device.GAMEPAD
	)
	assert_int(InputGlyphs.device_for_event(InputEventMouseButton.new())).is_equal(
		InputGlyphs.Device.MOUSE
	)
	var sweep: InputEventMouseMotion = InputEventMouseMotion.new()
	sweep.relative = Vector2(20.0, 3.0)
	assert_int(InputGlyphs.device_for_event(sweep)).is_equal(InputGlyphs.Device.MOUSE)


func test_noise_does_not_switch_device() -> void:
	assert_int(InputGlyphs.device_for_event(_axis(JOY_AXIS_LEFT_X, 0.1))).is_equal(-1)
	assert_int(InputGlyphs.device_for_event(InputEventMouseMotion.new())).is_equal(-1)


func test_event_text() -> void:
	assert_str(InputGlyphs.event_text(_key(KEY_SPACE))).is_equal("Space")
	assert_str(InputGlyphs.event_text(_key(KEY_W))).is_equal("W")
	assert_str(InputGlyphs.event_text(_button(JOY_BUTTON_A))).is_equal("A")
	assert_str(InputGlyphs.event_text(_button(JOY_BUTTON_START))).is_equal("Start")
	assert_str(InputGlyphs.event_text(_button(JOY_BUTTON_PADDLE1))).is_equal(
		"Btn %d" % JOY_BUTTON_PADDLE1
	)
	assert_str(InputGlyphs.event_text(_axis(JOY_AXIS_LEFT_X, -1.0))).is_equal("LS Left")
	assert_str(InputGlyphs.event_text(_axis(JOY_AXIS_RIGHT_Y, 1.0))).is_equal("RS Down")
	assert_str(InputGlyphs.event_text(_axis(JOY_AXIS_TRIGGER_RIGHT, 1.0))).is_equal("RT")
	assert_str(InputGlyphs.event_text(InputEventMouseMotion.new())).is_equal("")


func test_keycode_fallback_when_no_physical_key() -> void:
	var event: InputEventKey = InputEventKey.new()
	event.keycode = KEY_ENTER
	assert_str(InputGlyphs.event_text(event)).is_equal("Enter")


func test_action_text_by_device() -> void:
	assert_str(InputGlyphs.action_text(&"ui_accept", InputGlyphs.Device.KEYBOARD)).is_equal("Enter")
	assert_str(InputGlyphs.action_text(&"ui_accept", InputGlyphs.Device.GAMEPAD)).is_equal("A")
	assert_str(InputGlyphs.action_text(&"ui_cancel", InputGlyphs.Device.GAMEPAD)).is_equal("B")
	assert_str(InputGlyphs.action_text(&"pause", InputGlyphs.Device.GAMEPAD)).is_equal("Start")
	assert_str(InputGlyphs.action_text(&"no_such_action", InputGlyphs.Device.KEYBOARD)).is_equal("")


func test_every_gameplay_action_has_keyboard_and_gamepad_binding() -> void:
	for action: StringName in Settings.REMAPPABLE_ACTIONS + Settings.REPLAY_ACTIONS:
		assert_str(InputGlyphs.action_text(action, InputGlyphs.Device.KEYBOARD)).is_not_empty()
		assert_str(InputGlyphs.action_text(action, InputGlyphs.Device.GAMEPAD)).is_not_empty()


func test_pads_are_known_by_name() -> void:
	var names: Dictionary[String, InputGlyphs.Pad] = {
		"Xbox Series X Controller": InputGlyphs.Pad.XBOX,
		"XInput Gamepad": InputGlyphs.Pad.XBOX,
		"PS5 Controller": InputGlyphs.Pad.PLAYSTATION,
		"Sony DualSense": InputGlyphs.Pad.PLAYSTATION,
		"Steam Deck Controller": InputGlyphs.Pad.DECK,
		"Nintendo Switch Pro Controller": InputGlyphs.Pad.GENERIC,
		"": InputGlyphs.Pad.GENERIC,
	}
	for name: String in names:
		assert_int(InputGlyphs.pad_of(name)).is_equal(names[name])


func test_every_pad_has_its_own_words() -> void:
	var south: InputEvent = _button(JOY_BUTTON_A)
	assert_str(InputGlyphs.event_text(south, InputGlyphs.Pad.PLAYSTATION)).is_equal("Cross")
	assert_str(InputGlyphs.event_text(south, InputGlyphs.Pad.DECK)).is_equal("A")
	var trigger: InputEvent = _axis(JOY_AXIS_TRIGGER_LEFT, 1.0)
	assert_str(InputGlyphs.event_text(trigger, InputGlyphs.Pad.PLAYSTATION)).is_equal("L2")
	assert_str(InputGlyphs.event_text(trigger, InputGlyphs.Pad.XBOX)).is_equal("LT")


## Whoever holds the mouse sees its buttons, and keys for what it has no button for.
func test_the_mouse_has_its_own_signs() -> void:
	var use: InputEvent = InputGlyphs.action_event(&"use", InputGlyphs.Device.MOUSE)
	assert_object(use).is_instanceof(InputEventMouseButton)
	var undo: InputEvent = InputGlyphs.action_event(&"undo", InputGlyphs.Device.MOUSE)
	assert_object(undo).is_instanceof(InputEventKey)
	assert_object(InputGlyphs.action_event(&"nothing", InputGlyphs.Device.MOUSE)).is_null()


func test_every_binding_can_be_drawn() -> void:
	var drawn: int = 0
	for action: StringName in Settings.REMAPPABLE_ACTIONS + Settings.REPLAY_ACTIONS:
		for event: InputEvent in InputMap.action_get_events(action):
			for pad: int in InputGlyphs.Pad.size():
				var icon: GlyphIcon = GlyphIcon.new(event, pad as InputGlyphs.Pad)
				add_child(icon)
				assert_float(icon.custom_minimum_size.x).is_greater_equal(GlyphIcon.TALL)
				auto_free(icon)
				drawn += 1
	await get_tree().process_frame
	assert_int(drawn).is_greater(60)


func test_the_deck_is_known_by_its_board() -> void:
	assert_bool(Machine.is_deck_board("Jupiter\n")).is_true()
	assert_bool(Machine.is_deck_board("Galileo")).is_true()
	assert_bool(Machine.is_deck_board("B550 GAMING")).is_false()
	assert_int(Machine.first_quality()).is_between(1, 2)
