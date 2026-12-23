class_name ShareWriter
extends RefCounted
## Turns shells and shows into bytes for a share code. ShareReader reads them; the two have to
## change together, with a new version of the code.

## Layers a star can lie on, and one for stars that lie anywhere else.
const LOOSE: int = BenchGeometry.LAYERS
## Height of a star compared with its layer, in grains, that still fits into a byte.
const NEAR: int = 127
## Steps in a second for the time a mortar needs.
const RELOAD_STEPS: float = 100.0


static func write_recipe(to: StreamPeerBuffer, recipe: Recipe) -> void:
	to.put_u8(recipe.title)
	_write_word(to, recipe.wish_id)
	_write_design(to, recipe.design)
	to.put_u8(int(not recipe.design.inner_at.is_empty()))
	if not recipe.design.inner_at.is_empty():
		_write_design(to, recipe.design.inner)
		to.put_u8(recipe.design.inner_at.size())
		for place: Vector3 in recipe.design.inner_at:
			to.put_16(_grains(place.x))
			to.put_16(_grains(place.z))


static func write_night(to: StreamPeerBuffer, night: OpenNight) -> void:
	to.put_u8(night.title)
	to.put_u8(night.place)
	to.put_u8(night.length)
	to.put_u8(night.mortars)
	to.put_u8(night.season)
	to.put_u8(roundi(night.reload * RELOAD_STEPS))
	_write_word(to, night.story)
	to.put_u16(night.shells.size())
	for recipe: Recipe in night.shells:
		write_recipe(to, recipe)
	to.put_u16(night.cues.size())
	for cue: ShowProgramme.Cue in night.cues:
		to.put_u16(cue.recipe)
		to.put_u16(roundi(cue.at / ShowProgramme.GRID))
		to.put_u8(cue.mortar)
		to.put_u8(cue.volley)


static func _write_word(to: StreamPeerBuffer, word: String) -> void:
	var bytes: PackedByteArray = word.to_ascii_buffer()
	to.put_u8(bytes.size())
	if not bytes.is_empty():
		to.put_data(bytes)


static func _write_design(to: StreamPeerBuffer, design: ShellDesign) -> void:
	to.put_u8(design.casing)
	to.put_u8(design.wraps)
	to.put_u8(int(design.mirrored))
	to.put_double(design.charge)
	to.put_double(design.fuse)
	_write_half(to, design.lower, design.lower_kinds)
	if not design.mirrored:
		_write_half(to, design.upper, design.upper_kinds)


## Column by column: numbers that are alike lie next to each other and pack better.
static func _write_half(
	to: StreamPeerBuffer, points: PackedVector3Array, kinds: PackedInt32Array
) -> void:
	to.put_u16(points.size())
	for point: Vector3 in points:
		to.put_16(_grains(point.x))
	for point: Vector3 in points:
		to.put_16(_grains(point.z))
	for point: Vector3 in points:
		var layer: int = _layer_of(point)
		to.put_u8(layer)
		if layer == LOOSE:
			to.put_16(_grains(point.y))
		else:
			to.put_8(_grains(point.y) - height_on(layer, _grains(point.x), _grains(point.z)))
	var own: PackedInt32Array = PackedInt32Array()
	for kind: int in kinds:
		if not own.has(kind):
			own.append(kind)
	to.put_u16(own.size())
	for kind: int in own:
		to.put_u32(kind)
	for kind: int in kinds:
		to.put_u16(own.find(kind))


static func _layer_of(point: Vector3) -> int:
	for layer: int in BenchGeometry.LAYERS:
		var off: int = _grains(point.y) - height_on(layer, _grains(point.x), _grains(point.z))
		if absi(off) <= NEAR:
			return layer
	return LOOSE


static func _grains(value: float) -> int:
	return roundi(value / ShellDesign.GRAIN)


## Height of a layer in grains under a place of the opening. Whole numbers only, so that every
## computer comes to the same one.
static func height_on(layer: int, x: int, z: int) -> int:
	if layer == BenchGeometry.Layer.PLATE:
		return 0
	var radius: int = _grains(BenchGeometry.RADIUS[layer])
	return -_root(maxi(radius * radius - x * x - z * z, 0))


## Largest whole number whose square is not larger.
static func _root(value: int) -> int:
	var result: int = int(sqrt(float(value)))
	while result * result > value:
		result -= 1
	while (result + 1) * (result + 1) <= value:
		result += 1
	return result
