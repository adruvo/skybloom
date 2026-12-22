class_name WaterMirror
extends Node3D
## The water of the bay: a wide plane at height zero and the mirrored camera behind it.
## The mirror draws at reduced size; waves blur it anyway.

const WATER_SHADER: Shader = preload("res://src/world/shaders/water.gdshader")
## Render layer of the water itself, which must not see itself.
const WATER_LAYER: int = 1 << 2
const SIZE: Vector2 = Vector2(2400.0, 1600.0)
const SCALES: Array[float] = [0.25, 0.33, 0.45]

var _viewport: SubViewport
var _camera: Camera3D
var _material: ShaderMaterial
var _scale: float = SCALES[2]
var _active: bool = true
## Low quality: the water keeps each picture for two frames. The waves hide it.
var _every_second: bool = false


func _init() -> void:
	_viewport = SubViewport.new()
	_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_viewport.msaa_3d = Viewport.MSAA_DISABLED
	_viewport.positional_shadow_atlas_size = 0
	_viewport.use_hdr_2d = true
	_camera = Camera3D.new()
	_viewport.add_child(_camera)
	add_child(_viewport)
	_material = ShaderMaterial.new()
	_material.shader = WATER_SHADER
	_material.set_shader_parameter(&"waves", _wave_texture())
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = SIZE
	var surface: MeshInstance3D = MeshInstance3D.new()
	surface.mesh = plane
	surface.material_override = _material
	surface.layers = WATER_LAYER
	surface.position = Vector3(0.0, 0.0, -SIZE.y * 0.5 + 60.0)
	surface.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(surface)


func _ready() -> void:
	_viewport.world_3d = get_world_3d()
	_material.set_shader_parameter(&"mirror", _viewport.get_texture())


func set_quality(level: int) -> void:
	_scale = SCALES[level]
	_every_second = level == 0
	_camera.cull_mask = 0xFFFFF & ~WATER_LAYER
	if level == 0:
		_camera.cull_mask &= ~FireworkSky.SMOKE_LAYER
	set_active(_active)


func set_ice(share: float) -> void:
	_material.set_shader_parameter(&"ice", share)


## The mirror needs the same sky and tone as the bay but without screen effects.
func set_environment(environment: Environment) -> void:
	_camera.environment = environment


func set_dawn(dawn: float) -> void:
	Night.break_day(_camera.environment, dawn)


func set_active(on: bool) -> void:
	_active = on
	var mode: SubViewport.UpdateMode = SubViewport.UPDATE_DISABLED
	if on and not _every_second:
		mode = SubViewport.UPDATE_ALWAYS
	_viewport.render_target_update_mode = mode
	set_process(on)


func _process(_delta: float) -> void:
	var eye: Camera3D = get_viewport().get_camera_3d()
	if eye == null:
		return
	if _every_second:
		if Engine.get_process_frames() % 2 == 1:
			return
		_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	var wanted: Vector2i = Vector2i(get_viewport().get_visible_rect().size * _scale)
	var texture_size: Vector2i = Vector2i(get_viewport().get_texture().get_size() * _scale)
	if texture_size.x > 0:
		wanted = texture_size
	if _viewport.size != wanted:
		_viewport.size = wanted
	_camera.global_transform = mirrored(eye.global_transform)
	_camera.fov = eye.fov
	_camera.near = eye.near
	_camera.far = eye.far
	_camera.keep_aspect = eye.keep_aspect


## The transform seen in a mirror lying at height zero.
static func mirrored(view: Transform3D) -> Transform3D:
	var flip: Vector3 = Vector3(1.0, -1.0, 1.0)
	var forward: Vector3 = -view.basis.z * flip
	var up: Vector3 = -(view.basis.y * flip)
	return Transform3D(Basis.looking_at(forward, up), view.origin * flip)


static func _wave_texture() -> NoiseTexture2D:
	var noise: FastNoiseLite = FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.frequency = 0.014
	noise.fractal_octaves = 4
	var texture: NoiseTexture2D = NoiseTexture2D.new()
	texture.width = 512
	texture.height = 512
	texture.seamless = true
	texture.as_normal_map = true
	texture.bump_strength = 6.0
	texture.generate_mipmaps = true
	texture.noise = noise
	return texture
