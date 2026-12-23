class_name HandLamp
extends OmniLight3D
## The lamp over the bench has gone out, and the customer holds another one where the hand is. It
## comes after the hand a little late, as an arm does.

const HEIGHT: float = 0.25
## The arm reaches in from the hatch.
const FROM_THE_HATCH: float = -0.1
const ENERGY: float = 0.95
const REACH: float = 0.8
## Share of the way it makes in a second is 1 - exp(-this).
const HASTE: float = 5.0
## As far as an arm goes from the middle of the bench.
const FARTHEST: Vector2 = Vector2(0.62, 0.3)

var _view: BenchView


func _init(view: BenchView) -> void:
	_view = view
	light_color = Workshop.LAMP_COLOUR
	light_energy = ENERGY
	omni_range = REACH
	light_specular = 0.6
	position = _target()


func _ready() -> void:
	_view.workshop.set_dark(true)


func _exit_tree() -> void:
	_view.workshop.set_dark(false)


func _process(delta: float) -> void:
	position = position.lerp(_target(), 1.0 - exp(-HASTE * delta))


func _target() -> Vector3:
	var hand: Vector3 = _view.on_plane(0.0) if _view.is_inside_tree() else Vector3.ZERO
	return Vector3(
		clampf(hand.x, -FARTHEST.x, FARTHEST.x),
		HEIGHT,
		clampf(hand.z, -FARTHEST.y, FARTHEST.y) + FROM_THE_HATCH
	)
