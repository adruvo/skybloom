class_name Night
extends RefCounted
## Sky, air and tone of the bay at night.

const SKY_SHADER: Shader = preload("res://src/world/shaders/night_sky.gdshader")
const EXPOSURE: float = 1.15
const GLOW_LEVELS: PackedFloat32Array = [0.0, 0.9, 0.7, 0.5, 0.35, 0.25, 0.0]
const NIGHT_FOG: Color = Color(0.10, 0.19, 0.22)
const DAWN_FOG: Color = Color(0.78, 0.60, 0.50)
## Low quality draws a smaller world: the narrow bands would smear it, and the wide ones cost.
const LOW_GLOW: PackedFloat32Array = [0.55, 0.6, 0.35, 0.0, 0.0, 0.0, 0.0]


static func environment(level: int) -> Environment:
	var result: Environment = _base()
	result.glow_enabled = true
	result.glow_normalized = false
	result.glow_intensity = 0.55
	result.glow_strength = 1.0
	result.glow_bloom = 0.0
	result.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
	result.glow_hdr_threshold = 0.9
	result.glow_hdr_scale = 2.0
	result.glow_hdr_luminance_cap = 14.0
	var bands: PackedFloat32Array = GLOW_LEVELS if level > 0 else LOW_GLOW
	for band: int in bands.size():
		result.set_glow_level(band, bands[band])
	result.ssao_enabled = level > 0
	result.ssao_radius = 1.2
	result.ssao_intensity = 2.2
	result.fog_enabled = true
	result.fog_mode = Environment.FOG_MODE_EXPONENTIAL
	result.fog_light_color = NIGHT_FOG
	result.fog_light_energy = 0.55
	result.fog_density = 0.0005
	result.fog_sky_affect = 0.0
	result.fog_sun_scatter = 0.0
	return result


## The same night for the water mirror: no glow, no occlusion, linear tone, because the
## picture is graded once with everything else.
static func mirror_environment() -> Environment:
	var result: Environment = _base()
	result.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	result.tonemap_exposure = 1.0
	result.fog_enabled = true
	result.fog_light_color = NIGHT_FOG
	result.fog_light_energy = 0.55
	result.fog_density = 0.0005
	result.fog_sky_affect = 0.0
	return result


## Turns the night of an environment into the hour before sunrise, 0 to 1.
static func break_day(night: Environment, dawn: float) -> void:
	var sky: ShaderMaterial = night.sky.sky_material
	sky.set_shader_parameter(&"dawn", dawn)
	night.fog_light_color = NIGHT_FOG.lerp(DAWN_FOG, dawn)
	night.fog_density = lerpf(0.0005, 0.0011, dawn)
	night.ambient_light_energy = lerpf(0.9, 1.15, dawn)


static func _base() -> Environment:
	var result: Environment = Environment.new()
	result.background_mode = Environment.BG_SKY
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = SKY_SHADER
	material.set_shader_parameter(&"clouds", _clouds())
	var sky: Sky = Sky.new()
	sky.sky_material = material
	sky.radiance_size = Sky.RADIANCE_SIZE_128
	sky.process_mode = Sky.PROCESS_MODE_QUALITY
	result.sky = sky
	result.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	result.ambient_light_energy = 0.9
	result.tonemap_mode = Environment.TONE_MAPPER_AGX
	result.tonemap_exposure = EXPOSURE
	result.tonemap_agx_white = 14.0
	result.tonemap_agx_contrast = 1.35
	return result


static func _clouds() -> NoiseTexture2D:
	var noise: FastNoiseLite = FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.frequency = 0.006
	noise.fractal_octaves = 6
	var texture: NoiseTexture2D = NoiseTexture2D.new()
	texture.width = 1024
	texture.height = 1024
	texture.seamless = true
	texture.generate_mipmaps = true
	texture.noise = noise
	return texture
