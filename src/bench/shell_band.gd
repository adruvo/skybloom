class_name ShellBand
extends RefCounted
## A band of coloured paper round a small shell, in the colour that most of its stars have, so that
## a tray full of paper balls can be read like a shelf of jars.

const NAME: StringName = &"Band"
## Of a ball with the radius 1.
const INNER: float = 0.985
const OUTER: float = 1.05
const SQUASHED: float = 4.6
const TILTED: Vector3 = Vector3(0.42, 0.0, 0.2)
const SHINE: float = 0.35

static var _papers: Dictionary[int, StandardMaterial3D] = {}


## Lays the band round a ball that belongs to somebody.
static func round(ball: MeshInstance3D) -> void:
	var ring: TorusMesh = TorusMesh.new()
	ring.inner_radius = INNER
	ring.outer_radius = OUTER
	ring.rings = 32
	ring.ring_segments = 6
	var band: MeshInstance3D = MeshInstance3D.new()
	band.name = NAME
	band.mesh = ring
	band.scale.y = SQUASHED
	band.rotation = TILTED
	band.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ball.add_child(band)


static func paint(ball: MeshInstance3D, design: ShellDesign) -> void:
	var band: MeshInstance3D = ball.get_node(NodePath(NAME))
	band.visible = design != null
	if design == null:
		return
	band.transparency = ball.transparency
	band.material_override = _paper(StarKind.colour(ShellPalette.main_kind(design)))


static func _paper(colour: int) -> StandardMaterial3D:
	if not _papers.has(colour):
		var paper: StandardMaterial3D = StandardMaterial3D.new()
		paper.albedo_color = StarColours.light(colour)
		paper.roughness = 0.75
		paper.emission_enabled = true
		paper.emission = StarColours.light(colour)
		paper.emission_energy_multiplier = SHINE
		_papers[colour] = paper
	return _papers[colour]
