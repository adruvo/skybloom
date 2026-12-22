class_name StarJar
extends Node3D
## A jar with one kind of star. Stars that change colour lie in layers, the first colour at
## the bottom; the level says how much is left.

const LAYERS: int = 3
## Mended glass: stars have to shine through it.
const BRIGHTER: float = 0.12

static var _paints: Dictionary[int, StandardMaterial3D] = {}

var _fills: Array[MeshInstance3D] = []


func _init(room: Workshop, kind: int) -> void:
	var colours: Array[int] = [StarKind.colour(kind), StarKind.second(kind), StarKind.third(kind)]
	for layer: int in LAYERS:
		var fill: MeshInstance3D = room.copy_of("JarFill%d" % (layer + 1))
		fill.set_surface_override_material(0, _paint(colours[layer]))
		fill.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(fill)
		_fills.append(fill)
	var glass: MeshInstance3D = room.copy_of("JarGlass")
	glass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(glass)


## A bag fills one layer. A kind that changes colour always shows all of its colours.
func show_count(kind: int, count: int) -> void:
	var is_changing: bool = StarKind.second(kind) != StarKind.colour(kind)
	for layer: int in LAYERS:
		_fills[layer].visible = count > layer * Catalogue.BAG or (is_changing and count > 0)


static func _paint(colour: int) -> StandardMaterial3D:
	if not _paints.has(colour):
		var paint: StandardMaterial3D = StandardMaterial3D.new()
		paint.albedo_color = StarColours.PAINT[colour]
		paint.roughness = 0.75
		paint.emission_enabled = true
		paint.emission = StarColours.PAINT[colour]
		paint.emission_energy_multiplier = BRIGHTER
		_paints[colour] = paint
	return _paints[colour]
