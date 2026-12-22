class_name FreeCamera
extends RefCounted
## An eye that flies over the bay: move, look, come closer. It stays above the water and in
## front of the hills.

const FROM: Vector3 = Vector3(-190.0, 1.3, -300.0)
const TO: Vector3 = Vector3(190.0, 170.0, 16.0)
## Metres and degrees in a second, and how soon a move is at full speed.
const SPEED: float = 26.0
const TURN: float = 70.0
const SOFT: float = 5.0
const STEEPEST: float = 88.0
const NARROWEST: float = 9.0
const WIDEST: float = 80.0
## Degrees for one pixel of the mouse, at a view of 60 degrees.
const DRAG: float = 0.09
const ZOOM_STEP: float = 0.9

var place: Vector3
## Degrees: to the left, and up.
var turn: float
var tilt: float
var view: float

var _pace: Vector3 = Vector3.ZERO
var _spin: Vector2 = Vector2.ZERO


func _init(start: Transform3D, field_of_view: float) -> void:
	place = start.origin.clamp(FROM, TO)
	var angles: Vector3 = start.basis.get_euler()
	turn = rad_to_deg(angles.y)
	tilt = rad_to_deg(angles.x)
	view = field_of_view


## walk: right, up, back. look: right and up. Each from -1 to 1.
func fly(walk: Vector3, look: Vector2, delta: float) -> void:
	var ease_in: float = 1.0 - exp(-SOFT * delta)
	_pace = _pace.lerp(walk.limit_length(1.0) * SPEED, ease_in)
	_spin = _spin.lerp(look * TURN * _zoomed(), ease_in)
	_aim(_spin * delta)
	var level: Basis = Basis(Vector3.UP, deg_to_rad(turn))
	place = (place + level * _pace * delta).clamp(FROM, TO)


## Turns with the mouse as if the sky were held between two fingers.
func drag(pixels: Vector2) -> void:
	_aim(Vector2(-pixels.x, pixels.y) * DRAG * _zoomed())


## Above 0 comes closer.
func zoom(steps: float) -> void:
	view = clampf(view * pow(ZOOM_STEP, steps), NARROWEST, WIDEST)


func pose() -> Transform3D:
	var eyes: Basis = Basis(Vector3.UP, deg_to_rad(turn))
	return Transform3D(eyes * Basis(Vector3.RIGHT, deg_to_rad(tilt)), place)


## Far away things move slower under the hand.
func _zoomed() -> float:
	return view / 60.0


func _aim(degrees: Vector2) -> void:
	turn = wrapf(turn - degrees.x, -180.0, 180.0)
	tilt = clampf(tilt + degrees.y, -STEEPEST, STEEPEST)
