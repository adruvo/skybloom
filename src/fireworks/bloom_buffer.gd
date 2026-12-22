class_name BloomBuffer
extends RefCounted
## Packs a Bloom into the instance numbers star.gdshader reads. Place and time of the launch are
## already in them, so the shells of a whole show share one buffer.
##
## A star laid by hand is a lump that breaks into several points of light, as in a real
## shell. They stay within half the way to its neighbours, so the figure is still exactly the
## one that was packed; the analyser measures the path in their middle.

## 12 matrix numbers and 4 colour numbers per point.
const STRIDE: int = 16
## Share of the way to the next star the points spread over.
const SPREAD: float = 0.5
## How much a point may be faster or slower than its star.
const DEPTH: float = 0.07


## share: 1 for all points, less for slow machines and crowded skies.
static func pack(
	bloom: Bloom, share: float = 1.0, mortar: Vector3 = Vector3.ZERO, launched: float = 0.0
) -> PackedFloat32Array:
	var data: PackedFloat32Array = PackedFloat32Array()
	var rng: SimRng = SimRng.new(bloom.size() + int(bloom.radius * 1000.0))
	for index: int in bloom.size():
		_write(data, bloom, index, bloom.velocities[index], bloom.strengths[index], 1.0)
		var points: float = StarFamilies.number(StarKind.family(bloom.kinds[index]), "points")
		for point: int in roundi((points - 1.0) * share):
			var way: Vector3 = _inside_ball(rng)
			if index < bloom.packed_count:
				way *= bloom.rooms[index] * bloom.drags[index] * SPREAD
			else:
				way *= bloom.velocities[index].length() * 0.12
			var pace: float = 1.0 + rng.range_float(-DEPTH, DEPTH)
			var bright: float = 0.12 + 0.7 * pow(rng.next_float(), 2.6)
			_write(
				data,
				bloom,
				index,
				bloom.velocities[index] * pace + way,
				bloom.strengths[index] * bright,
				rng.range_float(0.72, 1.12)
			)
			data[-13] = rng.next_float()
	for start: int in range(0, data.size(), STRIDE):
		data[start + 1] += mortar.x
		data[start + 2] += launched
		data[start + 5] += mortar.y
		data[start + 9] += mortar.z
	return data


## Points of light of a bloom that is drawn in full.
static func count(bloom: Bloom) -> int:
	var total: float = 0.0
	for kind: int in bloom.kinds:
		total += StarFamilies.number(StarKind.family(kind), "points")
	return roundi(total)


static func _write(
	data: PackedFloat32Array,
	bloom: Bloom,
	index: int,
	velocity: Vector3,
	strength: float,
	lasting: float
) -> void:
	var origin: Vector3 = bloom.origins[index]
	var kind: int = bloom.kinds[index]
	# Row by row, as MultiMesh stores a 3x4 matrix.
	data.append_array([velocity.x, origin.x, bloom.births[index], bloom.seeds[index]])
	data.append_array([velocity.y, origin.y, bloom.ends[index] * lasting, bloom.ignites[index]])
	data.append_array([velocity.z, origin.z, bloom.drags[index], strength])
	data.append_array(
		[StarKind.family(kind), StarKind.colour(kind), StarKind.second(kind), StarKind.third(kind)]
	)


static func _inside_ball(rng: SimRng) -> Vector3:
	var up: float = rng.range_float(-1.0, 1.0)
	var turn: float = rng.range_float(0.0, TAU)
	var flat: float = sqrt(1.0 - up * up)
	return Vector3(cos(turn) * flat, up, sin(turn) * flat) * pow(rng.next_float(), 0.4)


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
