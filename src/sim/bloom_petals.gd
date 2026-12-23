class_name BloomPetals
extends RefCounted
## Counts the arms of a rosette, as somebody at the rail would with a finger.

## Share of its fair part of the light below which an arm is missing.
const THIN_ARM: float = 0.3


## Share of the stars that lie on so many evenly spaced arms round the middle: 1 for a perfect
## rosette. Fewer arms than asked for take away from it.
static func fit(points: PackedVector3Array, arms: int) -> float:
	var weight: float = 0.0
	for point: Vector3 in points:
		weight += Vector2(point.x, point.z).length()
	if weight < 0.0001:
		return 0.0
	var result: float = _rhythm(points, arms).length() / weight
	for fewer: int in range(1, arms):
		result = minf(result, 1.6 * result - _rhythm(points, fewer).length() / weight)
	return clampf(result, 0.0, 1.0) if _has_all_arms(points, arms) else 0.0


## Half a flower has the rhythm of a whole one. Every arm needs its stars.
static func _has_all_arms(points: PackedVector3Array, arms: int) -> bool:
	var first: float = _rhythm(points, arms).angle() / float(arms)
	var held: PackedFloat32Array = PackedFloat32Array()
	held.resize(arms)
	var all: float = 0.0
	for point: Vector3 in points:
		var flat: Vector2 = Vector2(point.x, point.z)
		var arm: int = posmod(roundi((flat.angle() - first) / TAU * float(arms)), arms)
		held[arm] += flat.length()
		all += flat.length()
	for arm: float in held:
		if arm < all / float(arms) * THIN_ARM:
			return false
	return true


static func _rhythm(points: PackedVector3Array, arms: int) -> Vector2:
	var sum: Vector2 = Vector2.ZERO
	for point: Vector3 in points:
		var flat: Vector2 = Vector2(point.x, point.z)
		sum += Vector2.from_angle(flat.angle() * float(arms)) * flat.length()
	return sum
