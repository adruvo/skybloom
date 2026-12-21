class_name Pointer
extends RefCounted
## The hand on the bench: a point on the screen that a mouse places and a stick or the
## keys push. All steps of the craft use it, so every device can do everything.

const SPEED: float = 620.0
## Seconds until a held direction reaches full speed, for small careful moves.
const RAMP: float = 0.35

var position: Vector2 = Vector2.ZERO

var _pushed_for: float = 0.0


func place(at: Vector2) -> void:
	position = at


## Moves by the held direction (length up to 1) inside the screen.
func push(direction: Vector2, delta: float, screen: Vector2) -> void:
	if direction.is_zero_approx():
		_pushed_for = 0.0
		return
	_pushed_for += delta
	var pace: float = lerpf(0.3, 1.0, clampf(_pushed_for / RAMP, 0.0, 1.0))
	var step: Vector2 = direction.limit_length() * SPEED * pace * delta * screen.y / 1080.0
	position = (position + step).clamp(Vector2.ZERO, screen)
