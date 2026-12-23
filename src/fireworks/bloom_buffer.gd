class_name BloomBuffer
extends RefCounted
## Packs a Bloom into the instance numbers star.gdshader reads. Place and time of the launch are
## not in them, so every shell of the same design shares one buffer (see StarStock).
##
## A star laid by hand is a lump that breaks into several points of light, as in a real
## shell. They stay within half the way to its neighbours, so the figure is still exactly the
## one that was packed; the analyser measures the path in their middle.

## 12 matrix numbers and 4 colour numbers per point.
const STRIDE: int = 16
const COLOUR_NUMBERS: int = 4
## Where the seed of the last point stands, counted from the end.
const SEED_FROM_END: int = 15
## Share of the way to the next star the points spread over.
const SPREAD: float = 0.5
## How much a point may be faster or slower than its star.
const DEPTH: float = 0.07


## Every point of every star. Behind the point of the family number stands which of the added
## points it is, from 0 to 1: the shader leaves out those above the share it was told.
static func pack(bloom: Bloom) -> PackedFloat32Array:
	var data: PackedFloat32Array = PackedFloat32Array()
	var rng: SimRng = SimRng.new(bloom.size() + int(bloom.radius * 1000.0))
	for index: int in bloom.size():
		_write(data, bloom, index, bloom.velocities[index], bloom.strengths[index], 1.0)
		var points: int = _company_of(bloom.kinds[index])
		for point: int in points:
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
			data[-SEED_FROM_END] = rng.next_float()
			data[-COLOUR_NUMBERS] += (float(point) + 0.5) / float(points)
	return data


## How many stars have so many added points. Enough to count lights without going through the
## stars again.
static func companies(bloom: Bloom) -> Dictionary[int, int]:
	var result: Dictionary[int, int] = {}
	for kind: int in bloom.kinds:
		var points: int = _company_of(kind)
		result[points] = result.get(points, 0) + 1
	return result


## Added points that are drawn at a share of them. The shader counts the same way.
static func added(companies_of_bloom: Dictionary[int, int], share: float) -> int:
	var total: int = 0
	for points: int in companies_of_bloom:
		total += companies_of_bloom[points] * roundi(float(points) * share)
	return total


static func _company_of(kind: int) -> int:
	return roundi(StarFamilies.number(StarKind.family(kind), "points") - 1.0)


## Points of light of a bloom that is drawn in full.
static func count(bloom: Bloom) -> int:
	return bloom.size() + added(companies(bloom), 1.0)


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
	data.append_array([velocity.x, bloom.seeds[index], bloom.births[index], origin.x])
	data.append_array([velocity.y, bloom.ignites[index], bloom.ends[index] * lasting, origin.y])
	data.append_array([velocity.z, strength, bloom.drags[index], origin.z])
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
