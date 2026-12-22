class_name MeshCrowd
extends RefCounted
## Turns many nodes with the same mesh (a forest, a row of houses) into a few MultiMeshes.
## Fifteen hundred trees are otherwise fifteen hundred things to sort for every view.

## Fewer copies than this stay nodes.
const FEW: int = 6
## Copies are grouped by squares of this many metres, so what is out of view is still left out.
const SQUARE: float = 320.0

## The lamps of the bay throw shadows this far around the pier.
const SHADOWS: float = 170.0


## Replaces the repeated meshes below root. Returns how many nodes went away.
static func gather(root: Node3D) -> int:
	var copies: Dictionary[Mesh, Array] = {}
	for node: Node in root.find_children("*", "MeshInstance3D", true, false):
		var instance: MeshInstance3D = node
		if instance.get_child_count() == 0:
			var known: Array = copies.get_or_add(instance.mesh, [])
			known.append(instance)
	var gone: int = 0
	for mesh: Mesh in copies:
		if copies[mesh].size() < FEW:
			continue
		var squares: Dictionary[Vector2i, Array] = {}
		for instance: MeshInstance3D in copies[mesh]:
			var place: Transform3D = place_in(root, instance)
			var square: Vector2i = Vector2i(
				floori(place.origin.x / SQUARE), floori(place.origin.z / SQUARE)
			)
			var places: Array = squares.get_or_add(square, [])
			places.append(place)
			instance.free()
			gone += 1
		for square: Vector2i in squares:
			root.add_child(_crowd(mesh, squares[square]))
	return gone


static func _crowd(mesh: Mesh, places: Array) -> MultiMeshInstance3D:
	var node: MultiMeshInstance3D = MultiMeshInstance3D.new()
	node.multimesh = MultiMesh.new()
	node.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	node.multimesh.mesh = mesh
	node.multimesh.instance_count = places.size()
	var nearest: float = INF
	for index: int in places.size():
		var place: Transform3D = places[index]
		node.multimesh.set_instance_transform(index, place)
		nearest = minf(nearest, place.origin.length())
	if nearest > SHADOWS:
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node


## Where a node is, seen from root. Works before the nodes are in the tree.
static func place_in(root: Node3D, node: Node3D) -> Transform3D:
	var place: Transform3D = node.transform
	var parent: Node3D = node.get_parent() as Node3D
	while parent != null and parent != root:
		place = parent.transform * place
		parent = parent.get_parent() as Node3D
	return place
