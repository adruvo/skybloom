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
## What the other button of the mouse does with it, if anything.
var back: Callable
## Tall things are pointed at where they are seen, not where they stand.
var is_tall: bool = false


func _init(where: Vector3, radius: float, node: Node3D, name_of: Callable, act: Callable) -> void:
	at = where
	reach = radius
	piece = node
	title = name_of
	take = act
	base = where.y


## How far the hand is off, or INF when it is not over the thing. point lies on the bench top,
## seen is the same hand on the screen.
func distance(point: Vector3, seen: Vector2, camera: Camera3D) -> float:
	if is_tall:
		return 0.0 if _outline(camera).has_point(seen) else INF
	var off: float = Vector2(point.x - at.x, point.z - at.z).length()
	return off if off < reach else INF


## The piece as a rectangle on the screen.
func _outline(camera: Camera3D) -> Rect2:
	var mesh: MeshInstance3D = piece as MeshInstance3D
	var box: AABB = mesh.get_aabb()
	var first: Vector3 = mesh.global_transform * box.get_endpoint(0)
	var result: Rect2 = Rect2(camera.unproject_position(first), Vector2.ZERO)
	for corner: int in range(1, 8):
		var end: Vector3 = mesh.global_transform * box.get_endpoint(corner)
		result = result.expand(camera.unproject_position(end))
	return result


## Things rise a little toward the hand.
func follow(near: bool, delta: float) -> void:
	is_near = near
	var goal: float = base + (LIFT if near else 0.0)
	piece.position.y = lerpf(piece.position.y, goal, 1.0 - exp(-delta * 16.0))
