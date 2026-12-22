class_name BenchStars
extends MultiMeshInstance3D
## Draws the stars that lie in the open half, or the ghosts of those about to be laid.

const SHADER: Shader = preload("res://src/bench/shaders/bench_star.gdshader")
const MOST: int = 700
## Inner radius of the bowl.
const WALL: float = 0.95
## The alpha of a star carries the number of its third colour over this.
const STAGES: float = 32.0

var _material: ShaderMaterial
var _ghosts: bool


func _init(mesh: Mesh, ghosts: bool) -> void:
	_ghosts = ghosts
	_material = ShaderMaterial.new()
	_material.shader = SHADER
	var paints: PackedVector3Array = PackedVector3Array()
	for paint: Color in StarColours.PAINT:
		var linear: Color = paint.srgb_to_linear()
		paints.append(Vector3(linear.r, linear.g, linear.b))
	_material.set_shader_parameter(&"paints", paints)
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.use_custom_data = true
	multimesh.mesh = mesh
	multimesh.instance_count = MOST
	multimesh.visible_instance_count = 0
	material_override = _material
	if ghosts:
		cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## points in the unit ball, bowl is the radius of the bowl in metres.
func show_stars(
	points: PackedVector3Array, kinds: PackedInt32Array, sizes: PackedFloat32Array, bowl: float
) -> void:
	var places: PackedVector3Array = PackedVector3Array()
	var widths: PackedFloat32Array = PackedFloat32Array()
	for index: int in points.size():
		# Stars lie against the wall, they do not poke through it.
		var inside: float = (WALL - sizes[index]) / BenchGeometry.RADIUS[BenchGeometry.Layer.OUTER]
		places.append(points[index] * bowl * inside)
		widths.append(sizes[index] * bowl)
	show_loose(places, kinds, widths)


## Stars lying about at places in metres, with their radius.
func show_loose(
	places: PackedVector3Array, kinds: PackedInt32Array, widths: PackedFloat32Array
) -> void:
	_material.set_shader_parameter(&"show_marks", 1.0 if Settings.data.star_marks else 0.0)
	var count: int = mini(places.size(), MOST)
	multimesh.visible_instance_count = count
	for index: int in count:
		var kind: int = kinds[index]
		var colour: int = StarKind.colour(kind)
		var form: Basis = Basis.from_scale(Vector3.ONE * widths[index])
		multimesh.set_instance_transform(index, Transform3D(form, places[index]))
		var first: Color = StarColours.PAINT[colour].srgb_to_linear()
		first.a = 0.0
		if StarKind.third(kind) != StarKind.second(kind):
			first.a = float(StarKind.third(kind) + 1) / STAGES
		multimesh.set_instance_color(index, first)
		var mark: float = float(StarColours.mark(colour)) + 1.0
		var second: Color = Color(0.0, 0.0, 0.0)
		if StarKind.second(kind) != colour:
			second = StarColours.PAINT[StarKind.second(kind)].srgb_to_linear()
		second.a = -mark if _ghosts else mark
		multimesh.set_instance_custom_data(index, second)
