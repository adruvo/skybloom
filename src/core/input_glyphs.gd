class_name InputGlyphs
extends RefCounted
## Which input to show for an action, chosen by the device the player used last. GlyphIcon
## draws it; the texts here are its letters and what a screen without pictures says.

enum Device { KEYBOARD, GAMEPAD, MOUSE }
## Whose letters and signs are on the pad.
enum Pad { XBOX, PLAYSTATION, DECK, GENERIC }

## Parts of the names under which pads report themselves.
const PLAYSTATION_NAMES: PackedStringArray = ["ps3", "ps4", "ps5", "dualshock", "dualsense", "sony"]
const DECK_NAMES: PackedStringArray = ["steam deck", "steam controller"]
const XBOX_NAMES: PackedStringArray = ["xbox", "xinput", "x-box", "steam virtual"]
## A nudge of the table does not count as using the mouse.
const MOUSE_MOVED: float = 6.0

const STICK_DEADZONE: float = 0.5
const PAD_BUTTONS: Dictionary[int, String] = {
	JOY_BUTTON_A: "A",
	JOY_BUTTON_B: "B",
	JOY_BUTTON_X: "X",
	JOY_BUTTON_Y: "Y",
	JOY_BUTTON_BACK: "Back",
	JOY_BUTTON_START: "Start",
	JOY_BUTTON_LEFT_SHOULDER: "LB",
	JOY_BUTTON_RIGHT_SHOULDER: "RB",
	JOY_BUTTON_LEFT_STICK: "LS",
	JOY_BUTTON_RIGHT_STICK: "RS",
	JOY_BUTTON_DPAD_UP: "D-Up",
	JOY_BUTTON_DPAD_DOWN: "D-Down",
	JOY_BUTTON_DPAD_LEFT: "D-Left",
	JOY_BUTTON_DPAD_RIGHT: "D-Right",
}
## What PlayStation and Deck write on the same buttons.
const PLAYSTATION_BUTTONS: Dictionary[int, String] = {
	JOY_BUTTON_A: "Cross",
	JOY_BUTTON_B: "Circle",
	JOY_BUTTON_X: "Square",
	JOY_BUTTON_Y: "Triangle",
	JOY_BUTTON_BACK: "Create",
	JOY_BUTTON_START: "Options",
	JOY_BUTTON_LEFT_SHOULDER: "L1",
	JOY_BUTTON_RIGHT_SHOULDER: "R1",
	JOY_BUTTON_LEFT_STICK: "L3",
	JOY_BUTTON_RIGHT_STICK: "R3",
}
const DECK_BUTTONS: Dictionary[int, String] = {
	JOY_BUTTON_LEFT_SHOULDER: "L1",
	JOY_BUTTON_RIGHT_SHOULDER: "R1",
	JOY_BUTTON_LEFT_STICK: "L3",
	JOY_BUTTON_RIGHT_STICK: "R3",
	JOY_BUTTON_BACK: "View",
	JOY_BUTTON_START: "Menu",
}


static func pad_of(joy_name: String) -> Pad:
	var name: String = joy_name.to_lower()
	for pair: Array in [
		[PLAYSTATION_NAMES, Pad.PLAYSTATION], [DECK_NAMES, Pad.DECK], [XBOX_NAMES, Pad.XBOX]
	]:
		var parts: PackedStringArray = pair[0]
		var pad: Pad = pair[1]
		for part: String in parts:
			if name.contains(part):
				return pad
	return Pad.GENERIC


## Device an event belongs to, or -1 when the event should not switch hints (a trembling
## mouse, stick noise).
static func device_for_event(event: InputEvent) -> int:
	if event is InputEventKey:
		return Device.KEYBOARD
	if event is InputEventJoypadButton:
		return Device.GAMEPAD
	if event is InputEventJoypadMotion:
		var motion: InputEventJoypadMotion = event
		return Device.GAMEPAD if absf(motion.axis_value) >= STICK_DEADZONE else -1
	if event is InputEventMouseMotion:
		var moved: InputEventMouseMotion = event
		return Device.MOUSE if moved.relative.length() >= MOUSE_MOVED else -1
	if event is InputEventMouseButton:
		return Device.MOUSE
	return -1


## Short label for one event, for example "Space", "A" or "LS Left".
static func event_text(event: InputEvent, pad: Pad = Pad.XBOX) -> String:
	if event is InputEventKey:
		var key: InputEventKey = event
		return _key_name(key)
	if event is InputEventJoypadButton:
		var button: InputEventJoypadButton = event
		var fallback: String = "Btn %d" % button.button_index
		fallback = PAD_BUTTONS.get(button.button_index, fallback)
		if pad == Pad.PLAYSTATION:
			return PLAYSTATION_BUTTONS.get(button.button_index, fallback)
		return DECK_BUTTONS.get(button.button_index, fallback) if pad == Pad.DECK else fallback
	if event is InputEventJoypadMotion:
		var motion: InputEventJoypadMotion = event
		var stick: String = "LS" if motion.axis <= JOY_AXIS_LEFT_Y else "RS"
		if motion.axis == JOY_AXIS_TRIGGER_LEFT:
			return "LT" if pad in [Pad.XBOX, Pad.GENERIC] else "L2"
		if motion.axis == JOY_AXIS_TRIGGER_RIGHT:
			return "RT" if pad in [Pad.XBOX, Pad.GENERIC] else "R2"
		var horizontal: bool = motion.axis == JOY_AXIS_LEFT_X or motion.axis == JOY_AXIS_RIGHT_X
		if horizontal:
			return stick + (" Left" if motion.axis_value < 0.0 else " Right")
		return stick + (" Up" if motion.axis_value < 0.0 else " Down")
	if event is InputEventMouseButton:
		var mouse: InputEventMouseButton = event
		return "Mouse %d" % mouse.button_index
	return ""


## What is printed on the key: the letter of this keyboard, and long names in the language of the
## player.
static func _key_name(event: InputEventKey) -> String:
	var code: Key = event.keycode
	if event.physical_keycode != KEY_NONE:
		code = event.physical_keycode
		if DisplayServer.get_name() != "headless":
			var label: Key = DisplayServer.keyboard_get_label_from_physical(code)
			code = label if label != KEY_NONE else code
	var name: String = OS.get_keycode_string(code)
	var key: String = "KEY_" + name.to_upper()
	var known: String = TranslationServer.translate(key)
	return name if known == key else known


## Text of the first binding of an action that matches the device. Empty when nothing is bound.
static func action_text(action: StringName, device: int, pad: Pad = Pad.XBOX) -> String:
	var event: InputEvent = action_event(action, device)
	return "" if event == null else event_text(event, pad)


## The first binding of an action that matches the device, or null. Whoever uses the mouse has a
## keyboard as well, so an action without a mouse button shows its key.
static func action_event(action: StringName, device: int) -> InputEvent:
	if not InputMap.has_action(action):
		return null
	var key: InputEvent = null
	for event: InputEvent in InputMap.action_get_events(action):
		var is_pad: bool = event is InputEventJoypadButton or event is InputEventJoypadMotion
		if device == Device.GAMEPAD and is_pad:
			return event
		if device == Device.MOUSE and event is InputEventMouseButton:
			return event
		if device != Device.GAMEPAD and event is InputEventKey and key == null:
			key = event
	return key
