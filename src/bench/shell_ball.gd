class_name ShellBall
extends Node3D
## The closed shell with its strips of paper.


func _init(view: BenchView) -> void:
	position = view.centre()
	var ball: MeshInstance3D = view.workshop.copy_of("Ball")
	ball.scale = Vector3.ONE * view.bowl()
	add_child(ball)
	for index: int in view.state.design.wraps:
		add_child(strip(view, index))


## The strip with a number, glued on at its own angle around the middle.
static func strip(view: BenchView, index: int) -> MeshInstance3D:
	var turn: Basis = Basis(Vector3.UP, float(index) * 1.94)
	turn = turn * Basis(Vector3.RIGHT, float(index) * 1.31)
	var piece: MeshInstance3D = view.workshop.copy_of("Strip")
	piece.basis = turn.scaled(Vector3.ONE * view.bowl() * (1.014 + 0.003 * float(index)))
	return piece
