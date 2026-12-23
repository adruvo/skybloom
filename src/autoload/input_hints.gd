extends Node
## Tracks which input device the player used last so hints can show the right glyphs. Until somebody
## touches anything it is the pad when there is one, else the mouse that every desk has: an action
## without a mouse button shows its key anyway.

var device: int = InputGlyphs.Device.MOUSE
var pad: InputGlyphs.Pad = InputGlyphs.Pad.XBOX


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var pads: Array[int] = Input.get_connected_joypads()
	if Machine.is_steam_deck() or not pads.is_empty():
		device = InputGlyphs.Device.GAMEPAD
		pad = InputGlyphs.Pad.DECK if pads.is_empty() else _pad_in_hand(pads[0])


func _input(event: InputEvent) -> void:
	var seen: int = InputGlyphs.device_for_event(event)
	if seen == InputGlyphs.Device.GAMEPAD:
		var held: InputGlyphs.Pad = _pad_in_hand(event.device)
		if held != pad:
			pad = held
			device = -1
	if seen >= 0:
		set_device(seen)


func set_device(new_device: int) -> void:
	if new_device == device:
		return
	device = new_device
	Events.input_device_changed.emit(device)


## Glyph text for an action on the current device, for example "Enter" or "A".
func glyph(action: StringName) -> String:
	return InputGlyphs.action_text(action, device, pad)


## The binding that a picture is drawn of, or null.
func event_of(action: StringName) -> InputEvent:
	return InputGlyphs.action_event(action, device)


## On a Steam Deck its own buttons report as a plain Xbox pad.
func _pad_in_hand(id: int) -> InputGlyphs.Pad:
	var named: InputGlyphs.Pad = InputGlyphs.pad_of(Input.get_joy_name(id))
	var is_own: bool = named == InputGlyphs.Pad.XBOX and Machine.is_steam_deck()
	return InputGlyphs.Pad.DECK if is_own else named
