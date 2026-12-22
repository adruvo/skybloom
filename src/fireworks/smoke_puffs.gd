class_name SmokePuffs
extends RefCounted
## Places the smoke of one shell: a cloud around the break and a small one at the mortar.

const STRIDE: int = 12
const LIFT_PUFFS: int = 3


static func pack(
	bloom: Bloom, count: int, mortar: Vector3 = Vector3.ZERO, launched: float = 0.0
) -> PackedFloat32Array:
	var data: PackedFloat32Array = PackedFloat32Array()
	var rng: SimRng = SimRng.new(int(bloom.radius * 1000.0) + bloom.size())
	for index: int in count:
		var way: Vector3 = _direction(rng)
		var reach: float = bloom.radius * rng.range_float(0.25, 0.95)
		var size: float = bloom.radius * rng.range_float(0.26, 0.55)
		var density: float = rng.range_float(0.14, 0.5)
		var life: float = rng.range_float(8.0, 13.0)
		var place: Vector3 = mortar + bloom.burst_point
		var birth: float = launched + bloom.burst_at + 0.02
		_puff(data, way * reach, place, birth, size, density, rng, life)
	for index: int in LIFT_PUFFS:
		var way: Vector3 = Vector3(rng.range_float(-3.0, 3.0), rng.range_float(2.0, 9.0), 0.0)
		var size: float = rng.range_float(3.0, 6.0)
		_puff(data, way, mortar + Vector3.UP, launched + 0.02, size, 0.4, rng, 6.0)
	return data


static func _direction(rng: SimRng) -> Vector3:
	var up: float = rng.range_float(-1.0, 1.0)
	var turn: float = rng.range_float(0.0, TAU)
	var flat: float = sqrt(1.0 - up * up)
	return Vector3(cos(turn) * flat, up, sin(turn) * flat)


static func _puff(
	data: PackedFloat32Array,
	reach: Vector3,
	place: Vector3,
	birth: float,
	size: float,
	density: float,
	rng: SimRng,
	life: float
) -> void:
	data.append_array([reach.x, place.x, birth, rng.next_float()])
	data.append_array([reach.y, place.y, size, life])
	data.append_array([reach.z, place.z, density, 0.0])
