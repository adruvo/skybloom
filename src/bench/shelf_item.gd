class_name ShelfItem
extends RefCounted
## One thing on the bench that the hand can take: where it lies, what it is called and what
## happens when it is taken.

const LIFT: float = 0.016

## Middle of the thing on the bench top.
var at: Vector3
var reach: float
var piece: Node3D
## Text for the tag beside the hand.
var title: Callable
var take: Callable


func _init(where: Vector3, radius: float, node: Node3D, name_of: Callable, act: Callable) -> void:
	at = where
	reach = radius
	piece = node
	title = name_of
	take = act


## Things rise a little toward the hand.
func follow(is_near: bool, delta: float) -> void:
	var goal: float = LIFT if is_near else 0.0
	piece.position.y = lerpf(piece.position.y, at.y + goal, 1.0 - exp(-delta * 16.0))
