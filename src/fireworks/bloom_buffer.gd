class_name BloomBuffer
extends RefCounted
## Packs a Bloom into the instance buffer star.gdshader reads. One upload per shell.

## 12 matrix numbers and 4 colour numbers per star.
const STRIDE: int = 16


static func pack(bloom: Bloom) -> PackedFloat32Array:
	var data: PackedFloat32Array = PackedFloat32Array()
	data.resize(bloom.size() * STRIDE)
	var at: int = 0
	for index: int in bloom.size():
		var velocity: Vector3 = bloom.velocities[index]
		var origin: Vector3 = bloom.origins[index]
		var kind: int = bloom.kinds[index]
		# Row by row, as MultiMesh stores a 3x4 matrix.
		data[at] = velocity.x
		data[at + 1] = origin.x
		data[at + 2] = bloom.births[index]
		data[at + 3] = bloom.seeds[index]
		data[at + 4] = velocity.y
		data[at + 5] = origin.y
		data[at + 6] = bloom.ends[index]
		data[at + 7] = bloom.ignites[index]
		data[at + 8] = velocity.z
		data[at + 9] = origin.z
		data[at + 10] = bloom.drags[index]
		data[at + 11] = bloom.strengths[index]
		data[at + 12] = float(StarKind.family(kind))
		data[at + 13] = float(StarKind.colour(kind))
		data[at + 14] = float(StarKind.second(kind))
		data[at + 15] = float(StarKind.third(kind))
		at += STRIDE
	return data


## Trail ribbon with the given number of segments plus the head quad. VERTEX.x is the side,
## y the place along the trail, z 1 for the head.
static func star_mesh(segments: int) -> ArrayMesh:
	var vertices: PackedVector3Array = PackedVector3Array()
	var indices: PackedInt32Array = PackedInt32Array()
	for step: int in segments + 1:
		var along: float = float(step) / float(segments)
		vertices.append(Vector3(-1.0, along, 0.0))
		vertices.append(Vector3(1.0, along, 0.0))
		if step < segments:
			var first: int = step * 2
			indices.append_array([first, first + 1, first + 2, first + 1, first + 3, first + 2])
	var head: int = vertices.size()
	for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		vertices.append(Vector3(corner.x, corner.y, 1.0))
	indices.append_array([head, head + 1, head + 2, head + 1, head + 3, head + 2])
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh: ArrayMesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh
