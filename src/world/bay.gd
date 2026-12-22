class_name Bay
extends Node3D
## The bay at night: sky, water, hills, town and the fireworks over it.
## The crowd stands around the origin on the pier and looks toward -z.

const TOWN: PackedScene = preload("res://assets/models/town.glb")
const LAMP_COLOUR: Color = Color(1.0, 0.66, 0.34)
## Pier lamps that really light the crowd; the many small ones only glow.
const PIER_LAMPS: Array[Vector3] = [Vector3(4.9, 4.6, -4.0), Vector3(4.9, 4.6, -19.0)]

const MORTARS: Vector3 = Vector3(0.0, 1.6, -330.0)
const MORTAR_GAP: float = 62.0
## From one shell of a volley to the next. A little nearer too, so they do not hide each other.
const IN_A_ROW: Vector3 = Vector3(39.0, 0.0, 14.0)
## The moon only draws the pier and the people on it; one shadow picture is enough for that.
const MOON_SHADOWS: float = 60.0
const RIPPLE: float = 0.13
const ADAPT: float = 0.3
## Low quality draws the world smaller; words and buttons stay sharp.
const LOW_SCALE: float = 0.7

var sky: FireworkSky

var _lights: BurstLights
var _water: WaterMirror
var _world: WorldEnvironment
var _moon: DirectionalLight3D


func _init() -> void:
	sky = FireworkSky.new()
	_lights = BurstLights.new()
	_water = WaterMirror.new()
	_world = WorldEnvironment.new()
	_moon = DirectionalLight3D.new()


func _ready() -> void:
	_water.set_environment(Night.mirror_environment())
	add_child(_world)
	add_child(_water)
	add_child(sky)
	add_child(_lights)
	_add_town()
	_moon.light_color = Color(0.66, 0.78, 0.9)
	_moon.light_energy = 0.16
	_moon.shadow_enabled = true
	_moon.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	_moon.directional_shadow_max_distance = MOON_SHADOWS
	_moon.look_at_from_position(Vector3(42.0, 31.0, -85.0), Vector3.ZERO)
	add_child(_moon)
	set_quality(Settings.data.quality)


func _add_town() -> void:
	var town: Node3D = TOWN.instantiate()
	MeshCrowd.gather(town)
	for node: Node in town.get_children():
		var part: GeometryInstance3D = node
		part.material_override = OneSurface.material()
	add_child(town)
	for place: Vector3 in PIER_LAMPS:
		var lamp: OmniLight3D = OmniLight3D.new()
		lamp.light_color = LAMP_COLOUR
		lamp.light_energy = 2.2
		lamp.omni_range = 11.0
		lamp.position = place
		add_child(lamp)


func set_quality(level: int) -> void:
	_world.environment = Night.environment(level)
	sky.set_quality(level as FireworkSky.Quality)
	_water.set_quality(level)
	_lights.set_shadows(level > 0)
	var viewport: Viewport = get_viewport()
	viewport.msaa_3d = Viewport.MSAA_2X if level > 1 else Viewport.MSAA_DISABLED
	viewport.scaling_3d_scale = LOW_SCALE if level == 0 else 1.0
	viewport.screen_space_aa = Viewport.SCREEN_SPACE_AA_SMAA


## Mortar place by index around the middle one.
static func mortar(index: int, count: int) -> Vector3:
	return MORTARS + Vector3((float(index) - float(count - 1) * 0.5) * MORTAR_GAP, 0.0, 0.0)


## Place of one shell of a volley: the first in the middle, the others by turns to both sides.
static func volley_place(battery: int, count: int, index: int) -> Vector3:
	return mortar(battery, count) + IN_A_ROW * float(_side(index))


## The middle one leads, the others follow in a quick ripple.
static func volley_delay(index: int) -> float:
	return RIPPLE * float(absi(_side(index)))


static func _side(index: int) -> int:
	return ceili(float(index) / 2.0) * (1 if index % 2 == 1 else -1)


## The mirror costs a second look at the bay; indoors nobody sees it.
func set_mirror(on: bool) -> void:
	_water.set_active(on)


func set_time(time: float) -> void:
	sky.time = time
	_lights.follow(sky)
	# The eye closes a little when the sky gets bright, so a finale keeps its colours.
	_world.environment.tonemap_exposure = Night.EXPOSURE * adaptation(sky.total_light())


## Share of the normal exposure for the light in the sky (1 is one full six inch shell).
static func adaptation(light: float) -> float:
	return 1.0 / (1.0 + ADAPT * maxf(light - 0.6, 0.0))
