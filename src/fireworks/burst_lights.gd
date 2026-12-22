class_name BurstLights
extends Node3D
## Light the fireworks throw on the town, the water front and the faces. One directional
## lamp with shadows stands for all bursts together, a few point lamps give each burst its
## own place.

const LAMPS: int = 3
const KEY_ENERGY: float = 1.9
const LAMP_ENERGY: float = 11.0
## Burst light a little more colourful than real, so the town answers the sky.
const RICHNESS: float = 1.12
const LAMP_RANGE: float = 520.0
## Where the light falls: roughly the crowd on the pier.
const AIM: Vector3 = Vector3(0.0, 2.0, 0.0)

var _key: DirectionalLight3D
var _lamps: Array[OmniLight3D] = []


func _init() -> void:
	_key = DirectionalLight3D.new()
	_key.shadow_enabled = true
	_key.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	_key.directional_shadow_max_distance = 160.0
	_key.light_angular_distance = 3.0
	_key.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	_key.light_energy = 0.0
	add_child(_key)
	for index: int in LAMPS:
		var lamp: OmniLight3D = OmniLight3D.new()
		lamp.omni_range = LAMP_RANGE
		lamp.omni_attenuation = 0.7
		lamp.light_specular = 0.6
		lamp.visible = false
		add_child(lamp)
		_lamps.append(lamp)


func set_shadows(on: bool) -> void:
	_key.shadow_enabled = on


## Follows the sky. Call after FireworkSky.time changed.
func follow(sky: FireworkSky) -> void:
	var bright: Array[Flight] = sky.brightest()
	var total: Color = Color(0.0, 0.0, 0.0)
	var middle: Vector3 = Vector3.ZERO
	var weight: float = 0.0
	for flight: Flight in bright:
		total += flight.light
		middle += flight.burst_place() * flight.brightness
		weight += flight.brightness
	# Eyes and cameras adapt: ten bursts do not light the town ten times as bright.
	# And in the dark a small shell already lights the pier.
	var ease_off: float = minf(pow(maxf(weight, 0.001), -0.4), 3.0) / (1.0 + 0.55 * weight)
	_key.visible = weight > 0.001
	if _key.visible:
		var place: Vector3 = middle / weight
		_key.look_at_from_position(place, AIM, Vector3.UP)
		_set_light(_key, total, KEY_ENERGY * ease_off)
	for index: int in LAMPS:
		var lamp: OmniLight3D = _lamps[index]
		lamp.visible = index < bright.size()
		if lamp.visible:
			lamp.position = bright[index].burst_place()
			_set_light(lamp, bright[index].light, LAMP_ENERGY * ease_off)


## Light nodes want a colour up to 1 and a separate energy.
static func _set_light(lamp: Light3D, light: Color, energy: float) -> void:
	var grey: float = light.get_luminance()
	var rich: Color = Color(grey, grey, grey).lerp(light, RICHNESS)
	light = Color(maxf(rich.r, 0.0), maxf(rich.g, 0.0), maxf(rich.b, 0.0))
	var peak: float = maxf(maxf(light.r, light.g), maxf(light.b, 0.0001))
	lamp.light_color = Color(light.r / peak, light.g / peak, light.b / peak).linear_to_srgb()
	lamp.light_energy = peak * energy
