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
## Height of the piece at rest, in the space of its parent.
var base: float
var is_near: bool = false


func _init(where: Vector3, radius: float, node: Node3D, name_of: Callable, act: Callable) -> void:
	at = where
	reach = radius
	piece = node
	title = name_of
	take = act
	base = where.y


## Things rise a little toward the hand.
func follow(near: bool, delta: float) -> void:
	is_near = near
	var goal: float = base + (LIFT if near else 0.0)
	piece.position.y = lerpf(piece.position.y, goal, 1.0 - exp(-delta * 16.0))
