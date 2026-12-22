class_name BenchStars
extends Node3D
## Draws unlit stars, one batch for every form: in the open half, in the case, on the labels,
## or as ghosts of those about to be laid. A star that is new in the bowl falls the last
## centimetres and settles, and the ones beside it give a little.

const SHADER: Shader = preload("res://src/bench/shaders/bench_star.gdshader")
const MOST: int = 1100
## A batch never holds less than this, so that a stroke does not make it grow at every star.
const LEAST: int = 64
## Inner radius of the bowl.
const WALL: float = 0.95
## The alpha of a star carries the number of its third colour over this.
const STAGES: float = 32.0
const FALL: float = 0.045
const FALL_SECONDS: float = 0.06
const SETTLE_SECONDS: float = 0.3
## Height of the first bounce and how far a neighbour is pushed.
const BOUNCE: float = 0.005
const NUDGE: float = 0.0016
const NUDGE_REACH: float = 2.6

var _material: ShaderMaterial
var _ghosts: bool
var _batches: Array[MultiMeshInstance3D] = []
## Per star that is drawn: its batch, its place in the batch, how it rests, when it fell and
## how high it bounces.
var _batch_of: PackedInt32Array = PackedInt32Array()
var _index_of: PackedInt32Array = PackedInt32Array()
var _rests: Array[Transform3D] = []
var _born: PackedFloat32Array = PackedFloat32Array()
var _jump: PackedFloat32Array = PackedFloat32Array()
## Places that were taken when the bowl was last drawn, and whether it ever was.
var _known: Dictionary[Vector3, bool] = {}
var _knows: bool = false
var _now: float = 0.0


## seals: flat painted discs for the labels instead of the stars themselves.
func _init(room: Workshop, ghosts: bool = false, seals: bool = false) -> void:
	_ghosts = ghosts
	_material = ShaderMaterial.new()
	_material.shader = SHADER
	var paints: PackedVector3Array = PackedVector3Array()
	for paint: Color in StarColours.PAINT:
		var linear: Color = paint.srgb_to_linear()
		paints.append(Vector3(linear.r, linear.g, linear.b))
	_material.set_shader_parameter(&"paints", paints)
	_material.set_shader_parameter(&"is_seal", 1.0 if seals else 0.0)
	var parts: PackedStringArray = Pellets.PARTS
	if seals:
		parts = PackedStringArray([Pellets.SEAL])
	for part: String in parts:
		_batches.append(_make_batch(room.part(part).mesh))
	set_process(false)


## points in the unit ball, bowl is the radius of the bowl in metres. Stars that were not
## there before fall in when settling is asked for.
func show_stars(
	points: PackedVector3Array,
	kinds: PackedInt32Array,
	sizes: PackedFloat32Array,
	bowl: float,
	settles: bool = false
) -> void:
	_start()
	var fresh: PackedInt32Array = PackedInt32Array()
	for index: int in points.size():
		var size: float = sizes[index] * Pellets.size(kinds[index])
		# Stars lie against the wall, they do not poke through it.
		var inside: float = (WALL - size) / BenchGeometry.RADIUS[BenchGeometry.Layer.OUTER]
		var place: Vector3 = points[index] * bowl * inside
		_rests.append(Transform3D(_lying(points[index], size * bowl), place))
		if settles and _knows and not _known.has(points[index]):
			fresh.append(index)
	if settles:
		_knows = true
		_known.clear()
		for point: Vector3 in points:
			_known[point] = true
	_fill(kinds)
	if not fresh.is_empty() and not Juice.reduced_motion:
		_let_fall(points, sizes, fresh)


## The bowl is another one now: what lies in it did not just fall.
func forget() -> void:
	_knows = false
	_born.fill(-1.0)


## Stars lying about at places in metres, with their radius. A seal lies flat.
func show_loose(
	places: PackedVector3Array, kinds: PackedInt32Array, widths: PackedFloat32Array
) -> void:
	_start()
	var is_flat: bool = _batches.size() == 1
	for index: int in places.size():
		var form: Basis = Basis.from_scale(Vector3.ONE * widths[index])
		if is_flat:
			form = Basis(Vector3.RIGHT, 0.24) * form
		else:
			var number: float = float(index)
			var tilt: Vector3 = Vector3(sin(number * 3.1) * 0.5, number * 2.4, sin(number) * 0.5)
			form = Basis.from_euler(tilt) * form.scaled(Vector3.ONE * Pellets.size(kinds[index]))
		_rests.append(Transform3D(form, places[index]))
	_fill(kinds)


func clear() -> void:
	_start()
	_fill(PackedInt32Array())


func _process(delta: float) -> void:
	_now += delta
	var moves: bool = false
	for index: int in _born.size():
		if _born[index] < 0.0:
			continue
		var age: float = _now - _born[index]
		var rest: Transform3D = _rests[index]
		if age >= SETTLE_SECONDS:
			_born[index] = -1.0
		else:
			rest.origin.y += height_at(age, _jump[index])
			moves = true
		_batches[_batch_of[index]].multimesh.set_instance_transform(_index_of[index], rest)
	set_process(moves)


## Height over the resting place after some seconds: a short fall, then one bounce that dies.
static func height_at(age: float, jump: float) -> float:
	var falls: bool = jump >= BOUNCE
	if falls and age < FALL_SECONDS:
		var share: float = age / FALL_SECONDS
		return FALL * (1.0 - share * share)
	var since: float = age - (FALL_SECONDS if falls else 0.0)
	var left: float = 1.0 - clampf(since / (SETTLE_SECONDS - FALL_SECONDS), 0.0, 1.0)
	return jump * absf(sin(since * 30.0)) * left * left


func _start() -> void:
	_rests.clear()
	_material.set_shader_parameter(&"show_marks", 1.0 if Settings.data.star_marks else 0.0)


## The new ones come from above in the order they were laid, their neighbours feel it.
func _let_fall(
	points: PackedVector3Array, sizes: PackedFloat32Array, fresh: PackedInt32Array
) -> void:
	for turn: int in fresh.size():
		var index: int = fresh[turn]
		_born[index] = _now + 0.012 * float(mini(turn, 12))
		_jump[index] = BOUNCE
		for other: int in points.size():
			if _born[other] >= 0.0:
				continue
			if points[other].distance_to(points[index]) < sizes[index] * NUDGE_REACH * 2.0:
				_born[other] = _born[index] + FALL_SECONDS
				_jump[other] = NUDGE
	set_process(true)


func _fill(kinds: PackedInt32Array) -> void:
	var count: int = mini(_rests.size(), MOST)
	var used: PackedInt32Array = PackedInt32Array()
	used.resize(_batches.size())
	var stays: bool = _born.size() <= count
	_batch_of.resize(count)
	_index_of.resize(count)
	var before: int = _born.size()
	_born.resize(count)
	_jump.resize(count)
	_make_room(kinds, count)
	for index: int in count:
		if index >= before or not stays:
			_born[index] = -1.0
		var kind: int = kinds[index]
		var batch: int = _batch_of[index]
		var multimesh: MultiMesh = _batches[batch].multimesh
		_index_of[index] = used[batch]
		multimesh.set_instance_transform(used[batch], _rests[index])
		_paint(multimesh, used[batch], kind)
		used[batch] += 1
	for batch: int in _batches.size():
		_batches[batch].multimesh.visible_instance_count = used[batch]
		_batches[batch].visible = used[batch] > 0


func _paint(multimesh: MultiMesh, index: int, kind: int) -> void:
	var colour: int = StarKind.colour(kind)
	var first: Color = StarColours.PAINT[colour].srgb_to_linear()
	first.a = 0.0
	if StarKind.third(kind) != StarKind.second(kind):
		first.a = float(StarKind.third(kind) + 1) / STAGES
	multimesh.set_instance_color(index, first)
	# The whole number is the mark, what is behind the point is the glint.
	var mark: float = float(StarColours.mark(colour)) + 1.0 + Pellets.glint(kind) * 0.5
	var second: Color = Color(0.0, 0.0, 0.0)
	if StarKind.second(kind) != colour:
		second = StarColours.PAINT[StarKind.second(kind)].srgb_to_linear()
	second.a = -mark if _ghosts else mark
	multimesh.set_instance_custom_data(index, second)


## Upright toward the middle of the shell, each one turned its own way.
static func _lying(point: Vector3, size: float) -> Basis:
	var up: Vector3 = Vector3.UP if absf(point.y) < 0.001 else -point.normalized()
	var spin: float = point.x * 57.0 + point.z * 31.0
	var side: Vector3 = up.cross(Vector3.BACK).normalized()
	if side.is_zero_approx():
		side = Vector3.RIGHT
	var lying: Basis = Basis(side, up, side.cross(up))
	return lying * Basis(Vector3.UP, spin) * Basis.from_scale(Vector3.ONE * size)


func _make_batch(mesh: Mesh) -> MultiMeshInstance3D:
	var batch: MultiMeshInstance3D = MultiMeshInstance3D.new()
	batch.multimesh = MultiMesh.new()
	batch.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	batch.multimesh.use_colors = true
	batch.multimesh.use_custom_data = true
	batch.multimesh.mesh = mesh
	batch.material_override = _material
	if _ghosts:
		batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(batch)
	return batch


## Makes room in every batch. Growing empties a batch, so this comes before the writing.
func _make_room(kinds: PackedInt32Array, count: int) -> void:
	var needed: PackedInt32Array = PackedInt32Array()
	needed.resize(_batches.size())
	for index: int in count:
		_batch_of[index] = 0 if _batches.size() == 1 else Pellets.form(kinds[index]) as int
		needed[_batch_of[index]] += 1
	for batch: int in _batches.size():
		var multimesh: MultiMesh = _batches[batch].multimesh
		if multimesh.instance_count < needed[batch]:
			multimesh.instance_count = maxi(nearest_po2(needed[batch]), LEAST)
