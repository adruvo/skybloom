class_name StarJar
extends Node3D
## A jar with one kind of star. Stars that change colour lie in layers, the first colour at
## the bottom; the level says how much is left.

const LAYERS: int = 3
## Unlit stars are charcoal with a tint, a little lighter than on the bench: glass eats light.
const TINT: float = 0.82
const COAL: Color = Color(0.07, 0.065, 0.06)
const GLOW: float = 0.12
## Grains to a metre.
const GRAIN: float = 34.0

## Middle of the paper on the glass.
const LABEL: Vector3 = Vector3(0.0, 0.066, 0.067)

static var _paints: Dictionary[int, StandardMaterial3D] = {}
static var _powder: NoiseTexture2D

var _glass: MeshInstance3D
var _fills: Array[MeshInstance3D] = []


func _init(room: Workshop, kind: int) -> void:
	var colours: Array[int] = [StarKind.colour(kind), StarKind.second(kind), StarKind.third(kind)]
	for layer: int in LAYERS:
		var fill: MeshInstance3D = room.copy_of("JarFill%d" % (layer + 1))
		fill.set_surface_override_material(0, _paint(colours[layer]))
		fill.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(fill)
		_fills.append(fill)
	_glass = room.copy_of("JarGlass")
	_glass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_glass)


## Words on the paper of the jar. paper is for a label of another colour.
func write(words: Label3D, paper: Material = null) -> void:
	words.position = LABEL
	add_child(words)
	if paper == null:
		return
	for surface: int in _glass.mesh.get_surface_count():
		if _glass.mesh.surface_get_material(surface).resource_name == "paper":
			_glass.set_surface_override_material(surface, paper)


## A bag fills one layer. A kind that changes colour always shows all of its colours.
func show_count(kind: int, count: int) -> void:
	var is_changing: bool = StarKind.second(kind) != StarKind.colour(kind)
	for layer: int in LAYERS:
		_fills[layer].visible = count > layer * Catalogue.BAG or (is_changing and count > 0)


static func _paint(colour: int) -> StandardMaterial3D:
	if not _paints.has(colour):
		var paint: StandardMaterial3D = StandardMaterial3D.new()
		var tint: Color = StarColours.PAINT[colour]
		paint.albedo_color = COAL.lerp(tint, TINT)
		paint.albedo_texture = _grains()
		paint.uv1_triplanar = true
		paint.uv1_scale = Vector3.ONE * GRAIN
		paint.roughness = 0.95
		paint.emission_enabled = true
		paint.emission = tint
		paint.emission_energy_multiplier = GLOW
		_paints[colour] = paint
	return _paints[colour]


static func _grains() -> NoiseTexture2D:
	if _powder == null:
		var noise: FastNoiseLite = FastNoiseLite.new()
		noise.noise_type = FastNoiseLite.TYPE_VALUE
		noise.frequency = 0.22
		var steps: Gradient = Gradient.new()
		steps.colors = PackedColorArray([Color(0.35, 0.35, 0.35), Color.WHITE])
		_powder = NoiseTexture2D.new()
		_powder.width = 128
		_powder.height = 128
		_powder.seamless = true
		_powder.generate_mipmaps = true
		_powder.color_ramp = steps
		_powder.noise = noise
	return _powder
