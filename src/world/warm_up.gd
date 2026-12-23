class_name WarmUp
extends Node3D
## The first time the graphics card meets a surface it has to learn how to draw it, and the first
## skin costs it more than a second, because then it learns everything else once more. That happens
## in the menu, on small balls no camera sees, and not when somebody has pressed "Continue".

## The slow ones, for the moment when the still picture of the menu hides that nothing moves.
const SLOW: PackedStringArray = ["skin_fair", "iris_brown", "chosen", "hair_grey"]
## Behind every hill.
const PLACE: Vector3 = Vector3(0.0, 0.0, 5000.0)
const SIZE: float = 0.02

var _ball: SphereMesh = SphereMesh.new()


func _init() -> void:
	position = PLACE
	_ball.radius = SIZE
	_ball.height = SIZE
	for surface: String in SLOW:
		_show(surface)


## The pictures of the slow ones, for Depot.
static func files() -> PackedStringArray:
	return Materials.files(SLOW)


## All others, one in a picture. Needs what Depot reads for the game.
func go_on() -> void:
	for surface: String in Materials.TABLE:
		if not is_inside_tree():
			return
		if surface not in SLOW:
			_show(surface)
			await get_tree().process_frame


func _show(surface: String) -> void:
	var ball: MeshInstance3D = MeshInstance3D.new()
	ball.mesh = _ball
	ball.material_override = Materials.named(surface)
	add_child(ball)
