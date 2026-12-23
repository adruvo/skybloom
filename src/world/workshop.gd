class_name Workshop
extends Node3D
## Ilse's workshop behind the pier: the room, its lamps, and the tools that move. The hatch
## looks over the pier to the bay, so everything outside is the real world.

const MOON_COLOUR: Color = Color(0.5, 0.72, 0.95)
## Where the workshop stands in the bay.
const PLACE: Vector3 = Vector3(0.0, 1.62, 24.0)
const BENCH_TOP: Vector3 = Vector3(0.0, 0.95, 0.0)
## Things the bench brings out only when a step needs them.
const TOOLS: PackedStringArray = [
	"BowlLower",
	"BowlUpper",
	"Plate",
	"Ball",
	"Strip",
	"Grain",
	"Star",
	"Tweezers",
	"Scoop",
	"Knife",
	"Rule",
	"RuleMark",
	"Brush",
	"MouldHeart",
	"MouldStar",
	"MouldSpiral",
	"MouldLetterG",
	"MouldLetterR",
	"MouldFish",
	"MouldCrown",
	"Template",
	"CutterHeart",
	"CutterStar",
	"CutterSpiral",
	"CutterLetterG",
	"CutterLetterR",
	"CutterFish",
	"CutterCrown",
	"StarCase",
	"CaseFrame",
	"CasePull",
	"PictureSlate",
	"PictureFace",
	"Telephone",
	"Tin",
	"ToolRoll",
	"Gauge",
	"GaugeOuter",
	"GaugeMiddle",
	"GaugeCore",
	"GaugePlate",
	"Wheel",
]
## Patterns the game copies, and what people leave when they do: hidden until then.
const PUT_AWAY: PackedStringArray = [
	"JarGlass",
	"JarFill1",
	"JarFill2",
	"JarFill3",
	"ComfortRolled_RUG",
	"ComfortRolled_BELT",
	"GiftModel_WATER_LAMPS",
	"GiftModel_FLEET",
	"GiftModel_BANDSTAND",
	"GiftModel_CAROUSEL",
	"GiftModel_CASTLE_PATH"
]
const MOON_ENERGY: float = 3.6
const MORNING_COLOUR: Color = Color(1.0, 0.74, 0.5)
const MORNING_ENERGY: float = 9.0
const LAMP_ENERGY: float = 1.25
const LAMP_BY_DAY: float = 0.35
const LAMP_COLOUR: Color = Color(1.0, 0.76, 0.5)
## What is left of moon and glow when nobody has lit the lamp over the bench.
const UNLIT: float = 0.22
## The lamp over the bench is whiter than the glow of the room, so colours stay colours.
const BENCH_LAMP: Color = Color(1.0, 0.86, 0.68)
## Moonlight that comes in through the hatch and lies across the bench.
const MOON_FROM: Vector3 = Vector3(-2.0, 3.05, -3.3)
const MOON_TO: Vector3 = Vector3(-0.1, 0.95, 0.0)

var furnishing: Furnishing

var _model: Node3D
var _lamp: SpotLight3D
var _moon: SpotLight3D
## Every light that only makes the room warm, and how bright it is.
var _glows: Dictionary[OmniLight3D, float] = {}


func _init() -> void:
	position = PLACE
	_model = Depot.model(Depot.WORKSHOP)
	Materials.dress(_model)
	add_child(_model)
	for piece: String in TOOLS + PUT_AWAY + Pellets.PARTS + PackedStringArray([Pellets.SEAL]):
		part(piece).visible = false
	for row: Array in Keepsakes.TABLE:
		var id: String = row[0]
		part("Keep_" + id).visible = false
	for bought: Node in _model.find_children("Comfort*", "MeshInstance3D", false, false):
		part(bought.name).visible = false
	furnishing = Furnishing.new(self)
	add_child(furnishing)
	_add_lights()


## A named part of the model.
func part(part_name: String) -> MeshInstance3D:
	var found: MeshInstance3D = _model.get_node(part_name)
	return found


## Another piece with the same form and surface, for things there are several of.
func copy_of(part_name: String) -> MeshInstance3D:
	var source: MeshInstance3D = part(part_name)
	var piece: MeshInstance3D = MeshInstance3D.new()
	piece.mesh = source.mesh
	for surface: int in source.mesh.get_surface_count():
		piece.set_surface_override_material(surface, source.get_active_material(surface))
	return piece


func set_shadows(on: bool) -> void:
	_lamp.shadow_enabled = on
	_moon.shadow_enabled = on


## Morning at the hatch: what comes in is warm, and the lamps are nearly not needed.
func set_dawn(on: bool) -> void:
	_moon.light_color = MORNING_COLOUR if on else MOON_COLOUR
	_moon.light_energy = MORNING_ENERGY if on else MOON_ENERGY
	_lamp.light_energy = LAMP_BY_DAY if on else LAMP_ENERGY


## The lamp over the bench goes out and the room with it, or somebody has mended it.
func set_dark(on: bool) -> void:
	set_dawn(false)
	_lamp.visible = not on
	if on:
		_moon.light_energy *= UNLIT
	for glow: OmniLight3D in _glows:
		glow.light_energy = _glows[glow] * (UNLIT if on else 1.0)


func _add_lights() -> void:
	_lamp = SpotLight3D.new()
	_lamp.position = Vector3(0.0, 2.02, -0.1)
	_lamp.rotation_degrees.x = -90.0
	_lamp.spot_angle = 64.0
	_lamp.spot_angle_attenuation = 0.7
	_lamp.spot_range = 3.4
	_lamp.light_size = 0.05
	_lamp.light_color = BENCH_LAMP
	_lamp.shadow_enabled = true
	_lamp.shadow_blur = 1.6
	add_child(_lamp)
	_moon = SpotLight3D.new()
	_moon.transform = Transform3D(Basis.IDENTITY, MOON_FROM).looking_at(MOON_TO)
	_moon.spot_angle = 24.0
	_moon.spot_angle_attenuation = 0.6
	_moon.spot_range = 9.0
	_moon.spot_attenuation = 0.3
	_moon.light_size = 0.0
	_moon.shadow_enabled = true
	add_child(_moon)
	set_dawn(false)
	# The glow of the room itself, and a lantern under the outside roof for the customers.
	_add_glow(Vector3(0.0, 2.3, 1.0), 0.7, 4.5)
	_add_glow(Vector3(0.62, 1.95, -0.5), 1.5, 2.6, LAMP_COLOUR.lerp(Color.WHITE, 0.5))
	# The night behind them draws the outline: moonlight on one side, pier lamps on the other.
	_add_glow(Vector3(-0.75, 2.05, -1.95), 2.6, 1.9, MOON_COLOUR)
	_add_glow(Vector3(0.85, 1.95, -1.95), 1.6, 1.8, LAMP_COLOUR)
	# The stove behind the player.
	_add_glow(Vector3(2.0, 0.75, 2.1), 1.3, 3.0)
	_add_glow(Vector3(-1.9, 1.9, -0.2), 0.45, 2.0)
	_add_glow(Vector3(1.9, 1.9, -0.2), 0.45, 2.0)


func _add_glow(at: Vector3, energy: float, reach: float, colour: Color = LAMP_COLOUR) -> void:
	var glow: OmniLight3D = OmniLight3D.new()
	glow.position = at
	glow.light_color = colour
	glow.light_energy = energy
	glow.omni_range = reach
	glow.light_specular = 0.4
	add_child(glow)
	_glows[glow] = energy
