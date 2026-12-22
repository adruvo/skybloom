class_name PlayerHands
extends Node
## Hands for a scripted player: everything goes through real input events, the way a mouse,
## a keyboard or a gamepad would send it.

const TICK: float = 0.03


## On a slow machine the time may pass within one frame, so at least one is drawn.
func wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, false, true).timeout
	await get_tree().process_frame


## Waits until check() is true. Returns whether it became true in time.
func until(check: Callable, longest: float) -> bool:
	var from: int = Time.get_ticks_msec()
	while not check.call():
		if Time.get_ticks_msec() - from > int(longest * 1000.0):
			return false
		await wait(TICK)
	return true


func key(keycode: Key) -> void:
	for pressed: bool in [true, false]:
		var event: InputEventKey = InputEventKey.new()
		event.keycode = keycode
		event.physical_keycode = keycode
		event.pressed = pressed
		Input.parse_input_event(event)
		await wait(TICK * 2.0)
	await wait(TICK * 2.0)


## Holds a key until check() is true, as a player does who watches the lid close.
func hold_key(keycode: Key, check: Callable, longest: float) -> void:
	var event: InputEventKey = InputEventKey.new()
	event.keycode = keycode
	event.physical_keycode = keycode
	event.pressed = true
	Input.parse_input_event(event)
	await until(func() -> bool: return check.call() or _press_again(event), longest)
	event = event.duplicate()
	event.pressed = false
	Input.parse_input_event(event)
	await wait(TICK)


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
	if held:
		_press_again(_click_event(at, true, MOUSE_BUTTON_LEFT))
	Input.parse_input_event(event)
	await wait(TICK)


func mouse(at: Vector2, pressed: bool, button: MouseButton = MOUSE_BUTTON_LEFT) -> void:
	Input.parse_input_event(_click_event(at, pressed, button))
	await wait(TICK * 1.5)


func _click_event(at: Vector2, pressed: bool, button: MouseButton) -> InputEventMouseButton:
	var event: InputEventMouseButton = InputEventMouseButton.new()
	event.button_index = button
	event.position = at
	event.global_position = at
	event.pressed = pressed
	return event


## The system takes every held button away when another window comes to the front. A person
## sees that and presses again. Always false, so it can stand in a check.
func _press_again(event: InputEvent) -> bool:
	Input.flush_buffered_events()
	if not Input.is_action_pressed(&"use"):
		print("HANDS were let go by the system, press again")
		Input.parse_input_event(event)
	return false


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
