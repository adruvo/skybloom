class_name ShellDesign
extends RefCounted
## A shell exactly as it was packed by hand. Nothing here says how it looks in the sky; that
## is computed from these numbers by BloomBuilder.
##
## Star positions are in the unit ball of the shell as the bench shows it: x right, z toward
## the player, y up out of the open half. The packed half has y <= 0.

const MAX_WRAPS: int = 10
## Stars this close to the rim plane belong to both halves and are not doubled.
const RIM: float = 0.04
## Stars lie on a grid this fine, so a shell on the bench and the same shell read from a
## save file bloom exactly alike.
const GRAIN: float = 0.0001
const FUSE_AT_TOP: float = 0.5

var casing: int = Casings.Id.THREE
var lower: PackedVector3Array = PackedVector3Array()
var lower_kinds: PackedInt32Array = PackedInt32Array()
var upper: PackedVector3Array = PackedVector3Array()
var upper_kinds: PackedInt32Array = PackedInt32Array()
## True: the upper half is the mirror of the lower one. False: it was packed on its own.
var mirrored: bool = true
var charge: float = 0.0
var wraps: int = 0
var fuse: float = FUSE_AT_TOP


## A closed ball of one kind, its stars spread evenly and well wrapped, as a machine would
## pack it. in_half: stars laid in the lower half.
static func ball(size: int, kind: int, in_half: int) -> ShellDesign:
	var result: ShellDesign = ShellDesign.new()
	result.casing = size
	result.charge = 0.5
	result.wraps = MAX_WRAPS
	for index: int in in_half:
		var down: float = -(float(index) + 0.5) / float(in_half)
		var turn: float = float(index) * PI * (3.0 - sqrt(5.0))
		var flat: float = sqrt(1.0 - down * down)
		result.lower.append(Vector3(cos(turn) * flat, down, sin(turn) * flat) * 0.94)
		result.lower_kinds.append(kind)
	return result


## Places in one half.
func half_capacity() -> int:
	@warning_ignore("integer_division")
	return Casings.capacity(casing) / 2


func roundness() -> float:
	return clampf(float(wraps) / float(MAX_WRAPS), 0.0, 1.0)


## Every star of the closed shell.
func positions() -> PackedVector3Array:
	var result: PackedVector3Array = lower.duplicate()
	var source: PackedVector3Array = lower if mirrored else upper
	for point: Vector3 in source:
		if not mirrored or absf(point.y) > RIM:
			result.append(Vector3(point.x, -point.y, point.z))
	return result


## Kinds in the order of positions().
func kinds() -> PackedInt32Array:
	var result: PackedInt32Array = lower_kinds.duplicate()
	if not mirrored:
		result.append_array(upper_kinds)
		return result
	for index: int in lower.size():
		if absf(lower[index].y) > RIM:
			result.append(lower_kinds[index])
	return result


## How many of each kind the finished shell uses.
func used() -> Dictionary[int, int]:
	var result: Dictionary[int, int] = {}
	for kind: int in kinds():
		var before: int = result.get(kind, 0)
		result[kind] = before + 1
	return result


func has_plate() -> bool:
	for half: PackedVector3Array in [lower, upper]:
		for point: Vector3 in half:
			if absf(point.y) <= RIM:
				return true
	return false


## Stars in the finished shell, both halves.
func star_count() -> int:
	var result: int = 0
	var parts: Dictionary[int, int] = used()
	for kind: int in parts:
		result += parts[kind]
	return result


func is_empty() -> bool:
	return lower.is_empty() and (mirrored or upper.is_empty())


static func on_grain(point: Vector3) -> Vector3:
	return Vector3(snappedf(point.x, GRAIN), snappedf(point.y, GRAIN), snappedf(point.z, GRAIN))


func copy() -> ShellDesign:
	return ShellDesign.from_dict(to_dict())


## Same shell, same number: seeds the natural scatter, so a replay looks the same.
func fingerprint() -> int:
	return str(to_dict()).hash()


func to_dict() -> Dictionary:
	return {
		"casing": casing,
		"lower": _pack_points(lower),
		"lower_kinds": Array(lower_kinds),
		"upper": _pack_points(upper),
		"upper_kinds": Array(upper_kinds),
		"mirrored": mirrored,
		"charge": charge,
		"wraps": wraps,
		"fuse": fuse,
	}


## Reads what to_dict wrote, also after a trip through JSON. Broken stars are dropped.
static func from_dict(data: Dictionary) -> ShellDesign:
	var design: ShellDesign = ShellDesign.new()
	design.casing = clampi(Fields.whole(data, "casing"), 0, Casings.COUNT - 1)
	design.mirrored = Fields.flag(data, "mirrored", true)
	design.charge = clampf(Fields.number(data, "charge"), 0.0, 1.0)
	design.wraps = clampi(Fields.whole(data, "wraps"), 0, MAX_WRAPS)
	design.fuse = clampf(Fields.number(data, "fuse", FUSE_AT_TOP), 0.0, 1.0)
	_unpack(data, "lower", design.lower, design.lower_kinds)
	_unpack(data, "upper", design.upper, design.upper_kinds)
	return design


static func _pack_points(points: PackedVector3Array) -> Array:
	var result: Array = []
	for point: Vector3 in points:
		result.append(snappedf(point.x, GRAIN))
		result.append(snappedf(point.y, GRAIN))
		result.append(snappedf(point.z, GRAIN))
	return result


static func _unpack(
	data: Dictionary, key: String, points: PackedVector3Array, kinds_out: PackedInt32Array
) -> void:
	var numbers: Array = Fields.list(data, key)
	var stored_kinds: Array = Fields.list(data, key + "_kinds")
	for index: int in stored_kinds.size():
		if index * 3 + 2 >= numbers.size():
			return
		var kind: int = Fields.to_int(stored_kinds[index])
		var point: Vector3 = Vector3(
			Fields.to_float(numbers[index * 3]),
			Fields.to_float(numbers[index * 3 + 1]),
			Fields.to_float(numbers[index * 3 + 2])
		)
		if StarKind.is_valid(kind) and point.length() <= 1.01:
			points.append(point)
			kinds_out.append(kind)
