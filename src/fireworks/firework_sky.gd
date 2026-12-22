class_name FireworkSky
extends Node3D
## Draws blooms. The owner sets time; everything seen follows from it, so the sky can be
## played, paused, scrubbed backwards or jumped to any moment.
##
## launch() uploads a shell once. A flight that is over is freed unless keep_flights is on
## (a show keeps them so it can be scrubbed).

signal heard(noise: ShellSound, place: Vector3)

enum Quality { LOW, MEDIUM, HIGH }

const STAR_SHADER: Shader = preload("res://src/fireworks/shaders/star.gdshader")
const SMOKE_SHADER: Shader = preload("res://src/fireworks/shaders/smoke.gdshader")
const HALO_SHADER: Shader = preload("res://src/fireworks/shaders/halo.gdshader")
const TIME_UNIFORM: StringName = &"sky_time"
const LIGHTS: int = 8
const SEGMENTS: Array[int] = [7, 11, 16]
const CROWD_SEGMENTS: Array[int] = [5, 6, 7]
## From this many shells on, tails are drawn with fewer pieces: nobody can tell any more.
const CROWD: int = 16
const POINTS: Array[float] = [0.35, 0.7, 1.0]
## Points of light that may burn at once. Laid stars are always drawn, only what BloomBuffer
## adds to them gives way.
const MOST_LIGHTS: Array[int] = [20000, 40000, 60000]
const PUFFS: Array[int] = [5, 9, 14]
## Render layers. The water mirror leaves the smoke out.
const SKY_LAYER: int = 1 << 1
const SMOKE_LAYER: int = 1 << 3
const HALO_LIGHT: float = 0.02
const SMOKE_LIGHT: float = 0.4

var time: float = 0.0:
	set = set_time
var keep_flights: bool = false
## Photosensitivity mode: what the sky lights swells and fades, it never flashes.
var calm: bool = false

var _quality: Quality = Quality.HIGH
var _star_mesh: ArrayMesh
var _crowd_mesh: ArrayMesh
var _quad: QuadMesh
var _star_material: ShaderMaterial
var _smoke_material: ShaderMaterial
var _halo_material: ShaderMaterial
var _flights: Array[Flight] = []
var _bright: Array[Flight] = []
var _total: float = 0.0


func _init() -> void:
	_star_material = _material(STAR_SHADER, 2)
	_smoke_material = _material(SMOKE_SHADER, 0)
	_halo_material = _material(HALO_SHADER, 1)
	_quad = QuadMesh.new()
	_quad.size = Vector2(2.0, 2.0)
	_smoke_material.set_shader_parameter(&"noise", _cloud_noise())
	set_quality(Quality.HIGH)


func set_quality(quality: Quality) -> void:
	_quality = quality
	_star_mesh = BloomBuffer.star_mesh(SEGMENTS[quality])
	_crowd_mesh = BloomBuffer.star_mesh(CROWD_SEGMENTS[quality])


func flights() -> Array[Flight]:
	return _flights


func launch(bloom: Bloom, mortar: Vector3, at: float) -> Flight:
	var flight: Flight = Flight.new(bloom, mortar, at)
	var mesh: ArrayMesh = _star_mesh if _flights.size() < CROWD else _crowd_mesh
	var stars: PackedFloat32Array = BloomBuffer.pack(bloom, _points(flight))
	flight.lights = roundi(float(stars.size()) / float(BloomBuffer.STRIDE))
	_add_layer(flight, mesh, _star_material, stars, true)
	var smoke: PackedFloat32Array = SmokePuffs.pack(bloom, _puffs())
	_add_layer(flight, _quad, _smoke_material, smoke, false)
	_add_halo(flight)
	_flights.append(flight)
	_show(flight)
	return flight


## Share of the added points. A crowded sky is full with fewer from each shell.
func _points(flight: Flight) -> float:
	var burning: int = 0
	var shells: int = 0
	for other: Flight in _flights:
		if other.burns_with(flight):
			burning += other.lights
			shells += 1
	var laid: int = flight.bloom.size()
	var room: float = float(MOST_LIGHTS[_quality] - burning - laid)
	var wanted: float = float(BloomBuffer.count(flight.bloom) - laid)
	var share: float = POINTS[_quality] / (1.0 + float(shells) / 16.0)
	return clampf(room / maxf(wanted, 1.0), 0.0, share)


## A crowded sky needs less smoke from each shell.
func _puffs() -> int:
	return maxi(roundi(float(PUFFS[_quality]) / (1.0 + float(_flights.size()) / 14.0)), 3)


func clear() -> void:
	for flight: Flight in _flights:
		flight.free_nodes()
	_flights.clear()


## Jumps to a moment. Sounds are only made when time moves forward by less than half a
## second, so scrubbing stays silent.
func set_time(value: float) -> void:
	var before: float = time
	time = value
	RenderingServer.global_shader_parameter_set(TIME_UNIFORM, time)
	var plays: bool = time > before and time - before < 0.5
	for index: int in range(_flights.size() - 1, -1, -1):
		var flight: Flight = _flights[index]
		if plays:
			_let_hear(flight, before)
		if not keep_flights and time > flight.ends_at():
			flight.free_nodes()
			_flights.remove_at(index)
			continue
		_show(flight)
	_measure()
	_light_smoke()


## The brightest breaks right now, brightest first. For lamps and smoke.
func brightest() -> Array[Flight]:
	return _bright


## Light of the whole sky right now; 1 is one full six inch shell.
func total_light() -> float:
	return _total


func _brighter(a: Flight, b: Flight) -> bool:
	return a.brightness > b.brightness


func _let_hear(flight: Flight, before: float) -> void:
	for noise: ShellSound in flight.bloom.noises:
		var at: float = flight.launched + noise.at
		if at > before and at <= time:
			var from_mortar: bool = noise.kind == ShellSound.Kind.LIFT
			heard.emit(noise, flight.mortar if from_mortar else flight.burst_place())


func _show(flight: Flight) -> void:
	var seen: bool = flight.is_seen_at(time)
	for node: GeometryInstance3D in flight.nodes:
		node.visible = seen


## Adds up the light and picks the brightest bursts. Only those light smoke and air, and
## they share the glow of the air between them.
func _measure() -> void:
	_total = 0.0
	_bright.clear()
	for flight: Flight in _flights:
		flight.halo.visible = false
		if not flight.is_seen_at(time):
			continue
		flight.measure(time, calm)
		_total += flight.brightness
		if flight.brightness > 0.0005:
			_bright.append(flight)
	_bright.sort_custom(_brighter)
	if _bright.size() > LIGHTS:
		_bright.resize(LIGHTS)
	for flight: Flight in _bright:
		var glow: Color = flight.light * HALO_LIGHT / (1.0 + 0.35 * _total)
		flight.halo.visible = true
		flight.halo.set_instance_shader_parameter(&"light", Vector3(glow.r, glow.g, glow.b))


func _light_smoke() -> void:
	var places: PackedVector3Array = PackedVector3Array()
	var lights: PackedVector3Array = PackedVector3Array()
	places.resize(LIGHTS)
	lights.resize(LIGHTS)
	for index: int in _bright.size():
		var light: Color = _bright[index].light * SMOKE_LIGHT
		places[index] = _bright[index].burst_place()
		lights[index] = Vector3(light.r, light.g, light.b)
	_smoke_material.set_shader_parameter(&"burst_place", places)
	_smoke_material.set_shader_parameter(&"burst_light", lights)


func _add_layer(
	flight: Flight, mesh: Mesh, material: ShaderMaterial, data: PackedFloat32Array, colours: bool
) -> void:
	var multi: MultiMesh = MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_colors = colours
	multi.mesh = mesh
	@warning_ignore("integer_division")
	multi.instance_count = data.size() / (BloomBuffer.STRIDE if colours else SmokePuffs.STRIDE)
	multi.buffer = data
	var node: MultiMeshInstance3D = MultiMeshInstance3D.new()
	node.multimesh = multi
	_place(flight, node, material)


func _add_halo(flight: Flight) -> void:
	var node: MeshInstance3D = MeshInstance3D.new()
	node.mesh = _quad
	flight.halo = node
	_place(flight, node, _halo_material)
	node.set_instance_shader_parameter(&"middle", flight.burst_place())
	node.set_instance_shader_parameter(&"radius", flight.bloom.radius * 2.6)


func _place(flight: Flight, node: GeometryInstance3D, material: ShaderMaterial) -> void:
	var reach: float = flight.bloom.radius * 2.5
	var from: Vector3 = flight.mortar - Vector3(reach, 40.0, reach)
	var height: float = flight.bloom.burst_point.y + reach
	node.custom_aabb = AABB(from, Vector3(reach * 2.0 + 60.0, height + 40.0, reach * 2.0))
	node.material_override = material
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	node.layers = SMOKE_LAYER if material == _smoke_material else SKY_LAYER
	add_child(node)
	if material != _halo_material:
		node.set_instance_shader_parameter(&"mortar", flight.mortar)
		node.set_instance_shader_parameter(&"launched", flight.launched)
	flight.nodes.append(node)


static func _material(shader: Shader, priority: int) -> ShaderMaterial:
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = shader
	material.render_priority = priority
	return material


static func _cloud_noise() -> NoiseTexture2D:
	var noise: FastNoiseLite = FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.frequency = 0.011
	noise.fractal_octaves = 5
	noise.fractal_gain = 0.55
	var texture: NoiseTexture2D = NoiseTexture2D.new()
	texture.width = 512
	texture.height = 512
	texture.seamless = true
	texture.seamless_blend_skirt = 0.3
	texture.generate_mipmaps = true
	texture.noise = noise
	return texture
