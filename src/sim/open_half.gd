class_name OpenHalf
extends RefCounted
## The half of a shell that lies open on the bench: what finds a place in it and what comes out
## of it again. It works on the design itself and keeps nothing.

var _design: ShellDesign
var _is_upper: bool


func _init(design: ShellDesign, is_upper: bool) -> void:
	_design = design
	_is_upper = is_upper


func points() -> PackedVector3Array:
	return _design.upper if _is_upper else _design.lower


func kinds() -> PackedInt32Array:
	return _design.upper_kinds if _is_upper else _design.lower_kinds


func room_left() -> int:
	return _design.half_capacity() - points().size()


## Drops what a smaller casing has no place for.
func fit() -> void:
	keep_first(_design.half_capacity())


func keep_first(count: int) -> void:
	_put(points().slice(0, count), kinds().slice(0, count))


## Lays one star with its repeats. left: stars of this kind on the shelf. Returns how many
## found a place.
func lay(point: Vector3, layer: BenchGeometry.Layer, kind: int, folds: int, left: int) -> int:
	var gap: float = BenchGeometry.spacing(_design.casing, layer) * 0.98
	var copies: int = 2 if _design.mirrored and absf(point.y) > ShellDesign.RIM else 1
	var laid: int = 0
	for fold: int in folds:
		var place: Vector3 = ShellDesign.on_grain(BenchGeometry.turned(point, fold, folds))
		if room_left() < 1 or left < copies or not _is_free(place, gap):
			continue
		if _is_upper:
			_design.upper.append(place)
			_design.upper_kinds.append(kind)
		else:
			_design.lower.append(place)
			_design.lower_kinds.append(kind)
		left -= copies
		laid += 1
	return laid


## Small shells lie on the rim plane, where the halves meet, so they are never doubled.
func lay_shell(point: Vector3) -> bool:
	var place: Vector3 = ShellDesign.on_grain(point)
	if not InnerShells.fits(_design.casing, place, _design.inner_at) or _is_on_stars(place):
		return false
	_design.inner_at.append(place)
	return true


## Takes out stars and small shells near a point, but none of the first kept ones. Returns how
## many.
func take(middle: Vector3, reach: float, kept: int) -> int:
	var stay: PackedVector3Array = PackedVector3Array()
	var stay_kinds: PackedInt32Array = PackedInt32Array()
	var all: PackedVector3Array = points()
	var all_kinds: PackedInt32Array = kinds()
	for index: int in all.size():
		if index < kept or all[index].distance_to(middle) > reach:
			stay.append(all[index])
			stay_kinds.append(all_kinds[index])
	var shells: PackedVector3Array = PackedVector3Array()
	for ball: Vector3 in _design.inner_at:
		var flat: Vector2 = Vector2(ball.x - middle.x, ball.z - middle.z)
		if flat.length() > InnerShells.RADIUS[_design.casing] * 0.8:
			shells.append(ball)
	var taken: int = all.size() - stay.size() + _design.inner_at.size() - shells.size()
	_design.inner_at = shells
	_put(stay, stay_kinds)
	return taken


func _put(new_points: PackedVector3Array, new_kinds: PackedInt32Array) -> void:
	if _is_upper:
		_design.upper = new_points
		_design.upper_kinds = new_kinds
	else:
		_design.lower = new_points
		_design.lower_kinds = new_kinds


func _is_on_stars(place: Vector3) -> bool:
	for half: PackedVector3Array in [_design.lower, _design.upper]:
		for star: Vector3 in half:
			if star.distance_to(place) < InnerShells.RADIUS[_design.casing]:
				return true
	return false


func _is_free(place: Vector3, gap: float) -> bool:
	# The hand passes most places again and again, and the engine is quicker at finding equals.
	if points().has(place) or InnerShells.covers(_design, place):
		return false
	for other: Vector3 in points():
		if other.distance_squared_to(place) < gap * gap:
			return false
	return true
