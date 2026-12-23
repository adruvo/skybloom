class_name Bay
extends Node3D
## The bay at night: sky, water, hills, town and the fireworks over it.
## The crowd stands around the origin on the pier and looks toward -z.

const LAMP_COLOUR: Color = Color(1.0, 0.66, 0.34)
## Pier lamps that really light the crowd; the many small ones only glow.
const PIER_LAMPS: Array[Vector3] = [Vector3(4.9, 4.6, -4.0), Vector3(4.9, 4.6, -19.0)]

## Where the mortars stand, by Shows.Place: the raft off the pier, the beach, the ferry, the
## breakwater, the castle rock and the hill over the town.
const MORTARS: PackedVector3Array = [
	Vector3(0.0, 1.6, -330.0),
	Vector3(-52.0, 3.0, -236.0),
	Vector3(0.0, 3.6, -285.0),
	Vector3(66.0, 4.4, -240.0),
	Vector3(-84.0, 29.0, -415.0),
	Vector3(-215.0, 64.0, -330.0),
]
const MORTAR_GAPS: PackedFloat32Array = [62.0, 44.0, 46.0, 38.0, 30.0, 30.0]
## The part of the town model that is there only on such a night.
const SITE_PARTS: PackedStringArray = [
	"Barge", "PlaceBeach", "PlaceBoat", "PlaceMole", "PlaceCastle", "PlaceHill"
]
## Parts of the town that are only there once somebody paid for them.
const GIFT_PREFIX: String = "Gift_"
## Seconds the carousel takes to go round once.
const CAROUSEL_TURN: float = 16.0
## The fires on the beach as in art/blender/town.py; they light the sand and who stands there.
const BEACH_FIRES: PackedVector3Array = [
	Vector3(-128.0, 4.5, -217.0),
	Vector3(-88.0, 4.5, -224.0),
	Vector3(-30.0, 4.5, -231.0),
	Vector3(8.0, 4.5, -237.0)
]
const FIRE_REACH: float = 42.0
## Light on the walls of the castle once somebody has paid for the lamps up there.
const CASTLE_LAMPS: PackedVector3Array = [
	Vector3(-140.0, 40.0, -406.0),
	Vector3(-110.0, 38.0, -414.0),
	Vector3(-78.0, 44.0, -426.0),
	Vector3(-28.0, 36.0, -412.0),
]
const CASTLE_REACH: float = 48.0
## From one shell of a volley to the next. A little nearer too, so they do not hide each other.
const IN_A_ROW: Vector3 = Vector3(39.0, 0.0, 14.0)
## The moon only draws the pier and the people on it; one shadow picture is enough for that.
const MOON_SHADOWS: float = 60.0
const RIPPLE: float = 0.13
const ADAPT: float = 0.3
const MOON_COLOUR: Color = Color(0.66, 0.78, 0.9)
const MOON_ENERGY: float = 0.16
## The first light comes from where the last one went.
const SUN_COLOUR: Color = Color(1.0, 0.72, 0.5)
const SUN_ENERGY: float = 0.75
const MOON_FROM: Vector3 = Vector3(42.0, 31.0, -85.0)
const SUN_FROM: Vector3 = Vector3(-75.0, 17.0, -66.0)
## Low quality draws the world smaller; words and buttons stay sharp.
const LOW_SCALE: float = 0.7

## Light a camera lets in, compared with the eye.
var aperture: float = 1.0
var sky: FireworkSky
var place: Shows.Place = Shows.Place.PIER
var beacon: float = -1.0

## 0 night, 1 the hour before sunrise.
var dawn: float = 0.0:
	set(value):
		dawn = value
		Night.break_day(_world.environment, dawn)
		_water.set_dawn(dawn)
		_shine()

var _lights: BurstLights
var _water: WaterMirror
var _world: WorldEnvironment
var _moon: DirectionalLight3D
var _sites: Array[Node3D] = []
var _gifts: Array[Node3D] = []
var _carousel: Node3D
var _boat_ice: Node3D
var _ice: float = 0.0
var _few_chairs: Node3D
var _all_chairs: Node3D
var _snowfall: Snowfall


func _init() -> void:
	sky = FireworkSky.new()
	_lights = BurstLights.new()
	_water = WaterMirror.new()
	_world = WorldEnvironment.new()
	_moon = DirectionalLight3D.new()
	_snowfall = Snowfall.new()


func _ready() -> void:
	_water.set_environment(Night.mirror_environment())
	add_child(_world)
	add_child(_water)
	add_child(sky)
	add_child(_lights)
	add_child(_snowfall)
	_add_town()
	_moon.shadow_enabled = true
	_moon.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	_moon.directional_shadow_max_distance = MOON_SHADOWS
	add_child(_moon)
	_shine()
	set_quality(Settings.data.quality)
	set_season(0.0, 0.0)
	set_beacon(1.0)


func _add_town() -> void:
	var town: Node3D = Depot.model(Depot.TOWN)
	MeshCrowd.gather(town)
	for node: Node in town.get_children():
		var part: GeometryInstance3D = node
		part.material_override = OneSurface.material()
		if part.name.begins_with(GIFT_PREFIX):
			_gifts.append(part)
	_carousel = town.get_node(GIFT_PREFIX + "CAROUSEL_Ride")
	_boat_ice = town.get_node("PlaceBoatIce")
	_few_chairs = town.get_node("ChairsFew")
	_all_chairs = town.get_node("ChairsAll")
	add_child(town)
	set_gifts([])
	set_chairs(0)
	for part_name: String in SITE_PARTS:
		_sites.append(town.get_node(part_name))
	set_place(place)
	for spot: Vector3 in PIER_LAMPS:
		_add_lamp(self, spot, 11.0, 2.2)
	for fire: Vector3 in BEACH_FIRES:
		_add_lamp(_sites[Shows.Place.BEACH], fire, FIRE_REACH, 9.0)
	var way_up: Node3D = town.get_node(GIFT_PREFIX + "CASTLE_PATH")
	for glow: Vector3 in CASTLE_LAMPS:
		_add_lamp(way_up, glow, CASTLE_REACH, 14.0)


func _add_lamp(parent: Node3D, at: Vector3, reach: float, energy: float) -> void:
	var lamp: OmniLight3D = OmniLight3D.new()
	lamp.light_color = LAMP_COLOUR
	lamp.light_energy = energy
	lamp.omni_range = reach
	lamp.position = at
	parent.add_child(lamp)


func set_quality(level: int) -> void:
	_world.environment = Night.environment(level)
	Night.break_day(_world.environment, dawn)
	sky.set_quality(level as FireworkSky.Quality)
	_water.set_quality(level)
	_lights.set_shadows(level > 0)
	var viewport: Viewport = get_viewport()
	viewport.msaa_3d = Viewport.MSAA_2X if level > 1 else Viewport.MSAA_DISABLED
	viewport.scaling_3d_scale = LOW_SCALE if level == 0 else 1.0
	viewport.screen_space_aa = (
		Viewport.SCREEN_SPACE_AA_SMAA if level > 0 else Viewport.SCREEN_SPACE_AA_FXAA
	)
	_moon.shadow_enabled = level > 0


## Moon or first sun, whichever is up.
func _shine() -> void:
	_moon.light_color = MOON_COLOUR.lerp(SUN_COLOUR, dawn)
	_moon.light_energy = lerpf(MOON_ENERGY, SUN_ENERGY, dawn)
	_moon.look_at_from_position(MOON_FROM if dawn < 0.5 else SUN_FROM, Vector3.ZERO)


func set_place(next: Shows.Place) -> void:
	place = next
	for index: int in _sites.size():
		_sites[index].visible = index == next
	_show_boat_ice()


## What the town owns by now, by the names of the parts in the model.
func set_gifts(owned: PackedStringArray) -> void:
	for gift: Node3D in _gifts:
		var id: String = String(gift.name).trim_prefix(GIFT_PREFIX).trim_suffix("_Ride")
		gift.visible = owned.has(id)


## snow, ice and green from 0 to 1, see Season.
func set_season(snow: float, ice: float, green: float = 0.0) -> void:
	_snowfall.set_amount(snow)
	OneSurface.material().set_shader_parameter(&"snow", snow)
	OneSurface.material().set_shader_parameter(&"green", green)
	_water.set_ice(ice)
	_ice = ice
	_show_boat_ice()


## People walk out to the Grete only while there is ice. She also goes in summer.
func _show_boat_ice() -> void:
	_boat_ice.visible = place == Shows.Place.BOAT and _ice > 0.0


## Chairs on the pier: none, the few of every show or all of them, see Season.
func set_chairs(count: int) -> void:
	_few_chairs.visible = count > 0 and count < Season.ALL_CHAIRS
	_all_chairs.visible = count >= Season.ALL_CHAIRS


## The lamp of the lighthouse, from 0 to 1, see Beacon. Its glow and its picture in the water
## follow.
func set_beacon(light: float) -> void:
	if light != beacon:
		beacon = light
		OneSurface.material().set_shader_parameter(&"beacon", light)


## Mortar place by index around the middle one.
static func mortar(index: int, count: int, at: Shows.Place = Shows.Place.PIER) -> Vector3:
	var away: float = (float(index) - float(count - 1) * 0.5) * MORTAR_GAPS[at]
	return MORTARS[at] + Vector3(away, 0.0, 0.0)


## Place of one shell of a volley: the first in the middle, the others by turns to both sides.
static func volley_place(
	battery: int, count: int, index: int, at: Shows.Place = Shows.Place.PIER
) -> Vector3:
	var closer: float = MORTAR_GAPS[at] / MORTAR_GAPS[Shows.Place.PIER]
	return mortar(battery, count, at) + IN_A_ROW * closer * float(_side(index))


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
	_carousel.rotation.y = fmod(time / CAROUSEL_TURN, 1.0) * TAU
	# The eye closes a little when the sky gets bright, so a finale keeps its colours.
	var eye: float = adaptation(sky.steady_light())
	_world.environment.tonemap_exposure = Night.EXPOSURE * eye * aperture


## Share of the normal exposure for the light in the sky (1 is one full six inch shell).
static func adaptation(light: float) -> float:
	return 1.0 / (1.0 + ADAPT * maxf(light - 0.6, 0.0))
