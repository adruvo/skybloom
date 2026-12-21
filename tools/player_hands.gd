class_name PlayerHands
extends Node
## Hands for a scripted player: everything goes through real input events, the way a mouse,
## a keyboard or a gamepad would send it.

const TICK: float = 0.03


func wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, false, true).timeout


func key(keycode: Key) -> void:
	for pressed: bool in [true, false]:
		var event: InputEventKey = InputEventKey.new()
		event.keycode = keycode
		event.physical_keycode = keycode
		event.pressed = pressed
		Input.parse_input_event(event)
		await wait(TICK * 2.0)
	await wait(TICK * 2.0)


func hold_key(keycode: Key, seconds: float) -> void:
	for pressed: bool in [true, false]:
		var event: InputEventKey = InputEventKey.new()
		event.keycode = keycode
		event.physical_keycode = keycode
		event.pressed = pressed
		Input.parse_input_event(event)
		await wait(seconds if pressed else TICK)


func pad(button: JoyButton, seconds: float = TICK * 2.0) -> void:
	for pressed: bool in [true, false]:
		var event: InputEventJoypadButton = InputEventJoypadButton.new()
		event.button_index = button
		event.pressed = pressed
		Input.parse_input_event(event)
		await wait(seconds if pressed else TICK * 2.0)


func stick(way: Vector2) -> void:
	for axis: int in 2:
		var event: InputEventJoypadMotion = InputEventJoypadMotion.new()
		event.axis = (JOY_AXIS_LEFT_X if axis == 0 else JOY_AXIS_LEFT_Y) as JoyAxis
		event.axis_value = way[axis]
		Input.parse_input_event(event)


## at is in window pixels.
func move_to(at: Vector2, held: bool = false) -> void:
	var event: InputEventMouseMotion = InputEventMouseMotion.new()
	event.position = at
	event.global_position = at
	event.button_mask = MOUSE_BUTTON_MASK_LEFT if held else 0 as MouseButtonMask
	Input.parse_input_event(event)
	await wait(TICK)


func mouse(at: Vector2, pressed: bool, button: MouseButton = MOUSE_BUTTON_LEFT) -> void:
	var event: InputEventMouseButton = InputEventMouseButton.new()
	event.button_index = button
	event.position = at
	event.global_position = at
	event.pressed = pressed
	Input.parse_input_event(event)
	await wait(TICK * 1.5)


func click(at: Vector2) -> void:
	await move_to(at)
	await mouse(at, true)
	await mouse(at, false)


## Clicks the visible button with this text key.
func click_button(root: Node, text: String) -> bool:
	for node: Node in root.find_children("*", "Button", true, false):
		var button: Button = node
		if button.text == text and button.is_visible_in_tree() and not button.disabled:
			await click(middle_of(button))
			return true
	return false


## Middle of a control in window pixels.
func middle_of(control: Control) -> Vector2:
	var screen: Transform2D = control.get_viewport().get_screen_transform()
	return screen * control.get_global_transform_with_canvas() * (control.size * 0.5)
