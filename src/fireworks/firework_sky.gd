class_name FireworkSky
extends Node3D
## Draws blooms. The owner sets time; everything seen follows from it, so the sky can be
## played, paused, scrubbed backwards or jumped to any moment.
##
## launch() puts a StarCloud and the smoke of a shell up once. A flight that is over is taken out
## unless keep_flights is on (then the time can also be turned back).

signal heard(noise: ShellSound, place: Vector3)

enum Quality { LOW, MEDIUM, HIGH }

const STAR_SHADER: Shader = preload("res://src/fireworks/shaders/star.gdshader")
const SMOKE_SHADER: Shader = preload("res://src/fireworks/shaders/smoke.gdshader")
const HALO_SHADER: Shader = preload("res://src/fireworks/shaders/halo.gdshader")
const TIME_UNIFORM: StringName = &"sky_time"
const LIGHTS: int = 8
const SEGMENTS: Array[int] = [7, 8, 10]
const CROWD_SEGMENTS: Array[int] = [4, 5, 5]
## From this many shells on, tails are drawn with fewer pieces: nobody can tell any more.
const CROWD: int = 16
## So many shells burning at one moment begin to fill the sky, and so many fill it.
const FILLING: float = 7.0
const FULL: float = 16.0
## Many heads crossing one place blink there. So many shells begin to dim them, so many dim them
## all the way, down to this share.
const CROSSING: float = 5.0
const PACKED: float = 20.0
const DIMMEST: float = 0.34
## From so many shells to so many the tails cross each other everywhere, too.
const FLOOD: Vector2 = Vector2(36.0, 80.0)
const HALO_REACH: float = 2.6
const POINTS: Array[float] = [0.35, 0.7, 1.0]
## Points of light that may burn at once. Laid stars are always drawn, only what BloomBuffer
## adds to them gives way.
const MOST_LIGHTS: Array[int] = [20000, 40000, 60000]
const PUFFS: Array[int] = [5, 9, 14]
## Render layers. The water mirror leaves the smoke out in low quality.
const SKY_LAYER: int = 1 << 1
const SMOKE_LAYER: int = 1 << 3
const HALO_LIGHT: float = 0.02
const SMOKE_LIGHT: float = 0.75
## Stars are dimmer in calm mode; smoke as bright as ever would lie over them as grey haze.
const CALM_SMOKE_LIGHT: float = 0.34

var time: float = 0.0:
	set = set_time
var keep_flights: bool = false
## Photosensitivity mode: what the sky lights swells and fades, it never flashes.
var calm: bool = false

var _quality: Quality = Quality.HIGH
var _stock: StarStock = StarStock.new()
var _shape: Mesh
var _crowd_shape: Mesh
var _clouds: Dictionary[Flight, StarCloud] = {}
var _star_layers: int = SKY_LAYER
var _smoke: ShellPool
var _halos: MultiMeshInstance3D
var _star_material: ShaderMaterial
var _smoke_material: ShaderMaterial
var _halo_material: ShaderMaterial
var _flights: Array[Flight] = []
var _bright: Array[Flight] = []
var _total: float = 0.0
var _steady: float = 0.0


func _init() -> void:
	_star_material = _material(STAR_SHADER, 2)
	_smoke_material = _material(SMOKE_SHADER, 0)
	_halo_material = _material(HALO_SHADER, 1)
	_smoke_material.set_shader_parameter(&"noise", _cloud_noise())
	var quad: QuadMesh = QuadMesh.new()
	quad.size = Vector2(2.0, 2.0)
	_smoke = ShellPool.new(quad, _smoke_material, SMOKE_LAYER, SmokePuffs.STRIDE)
	_halos = _make_halos(quad)
	for node: Node3D in [_smoke, _halos]:
		add_child(node)
	set_quality(Quality.HIGH)


func _exit_tree() -> void:
	clear()
	_stock.close()


## Shells that fly already keep the tails they have.
func set_quality(quality: Quality) -> void:
	if _shape != null and quality == _quality:
		return
	_quality = quality
	_shape = BloomBuffer.star_mesh(SEGMENTS[quality])
	_crowd_shape = BloomBuffer.star_mesh(CROWD_SEGMENTS[quality])


## Switches one part of the picture off or on, to measure what it costs.
func set_part(part: StringName, on: bool) -> void:
	match part:
		&"stars":
			_star_layers = SKY_LAYER if on else 0
			for cloud: StarCloud in _clouds.values():
				cloud.layers = _star_layers
		&"smoke":
			_smoke.layers = SMOKE_LAYER if on else 0
		&"halo":
			_halos.layers = SKY_LAYER if on else 0


func flights() -> Array[Flight]:
	return _flights


func launch(bloom: Bloom, mortar: Vector3, at: float) -> Flight:
	var flight: Flight = Flight.new(bloom, mortar, at)
	var company: Array[Flight] = _company(flight)
	var batch: StarStock.Batch = _stock.batch(bloom)
	var share: float = _points(batch, company)
	flight.lights = batch.lights(share)
	var shape: Mesh = _shape if company.size() < CROWD else _crowd_shape
	var cloud: StarCloud = StarCloud.new(flight, batch, share, shape, _star_material)
	cloud.layers = _star_layers
	_clouds[flight] = cloud
	add_child(cloud)
	_smoke.add(flight, SmokePuffs.pack(bloom, _puffs(company.size()), mortar, at))
	_flights.append(flight)
	_stock.tidy(_flights)
	return flight


## Shells that burn at the same time as this one.
func _company(flight: Flight) -> Array[Flight]:
	var result: Array[Flight] = []
	for other: Flight in _flights:
		if other.burns_with(flight):
			result.append(other)
	return result


## Share of the added points. A crowded sky is full with fewer from each shell.
func _points(batch: StarStock.Batch, company: Array[Flight]) -> float:
	var burning: int = 0
	for other: Flight in company:
		burning += other.lights
	var laid: int = batch.lights(0.0)
	var room: float = float(MOST_LIGHTS[_quality] - burning - laid)
	var wanted: float = float(batch.lights(1.0) - laid)
	var share: float = POINTS[_quality] / (1.0 + float(company.size()) / 16.0)
	return clampf(room / maxf(wanted, 1.0), 0.0, share)


## A crowded sky needs less smoke from each shell.
func _puffs(company: int) -> int:
	return maxi(roundi(float(PUFFS[_quality]) / (1.0 + float(company) / 14.0)), 3)


## Takes one shell out of the sky, whatever it is doing.
func take_out(flight: Flight) -> void:
	_flights.erase(flight)
	_put_out(flight)
	_smoke.drop(flight)


func clear() -> void:
	for flight: Flight in _flights:
		_put_out(flight)
	_flights.clear()
	_smoke.clear()


## Takes the stars of a shell out of the sky.
func _put_out(flight: Flight) -> void:
	if _clouds.has(flight):
		_clouds[flight].queue_free()
		_clouds[flight].visible = false
		_clouds.erase(flight)


## Shells whose stars are in the sky or still to come.
func cloud_count() -> int:
	return _clouds.size()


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
		if not keep_flights:
			_let_go(flight)
			if time > flight.ends_at():
				_flights.remove_at(index)
	_star_material.set_shader_parameter(&"crowd", crowding())
	var burning: float = float(_burning())
	_star_material.set_shader_parameter(&"heads", _head_light(burning))
	_star_material.set_shader_parameter(&"flood", smoothstep(FLOOD.x, FLOOD.y, burning))
	for cloud: StarCloud in _clouds.values():
		cloud.show_at(time)
	_smoke.upload()
	_measure()
	_light_air()


## Takes the numbers of a shell off the card as soon as nothing of them is seen.
func _let_go(flight: Flight) -> void:
	if time > flight.stars_end_at():
		_put_out(flight)
	if time > flight.ends_at():
		_smoke.drop(flight)


## The brightest breaks right now, brightest first. For lamps and smoke.
func brightest() -> Array[Flight]:
	return _bright


## Light of the whole sky right now; 1 is one full six inch shell.
func total_light() -> float:
	return _total


## The same as an eye gets used to it: without the flash of every break.
func steady_light() -> float:
	return _steady


func _brighter(a: Flight, b: Flight) -> bool:
	return a.brightness > b.brightness


func _let_hear(flight: Flight, before: float) -> void:
	for noise: ShellSound in flight.bloom.noises:
		var at: float = flight.launched + noise.at
		if at > before and at <= time:
			var from_mortar: bool = noise.kind == ShellSound.Kind.LIFT
			heard.emit(noise, flight.mortar if from_mortar else flight.burst_place())


## 0 for a few shells, 1 for a sky full of them.
func crowding() -> float:
	return smoothstep(FILLING, FULL, float(_burning()))


func _burning() -> int:
	var burning: int = 0
	for flight: Flight in _flights:
		if time >= flight.burst_time() and time <= flight.stars_end_at():
			burning += 1
	return burning


static func _head_light(burning: float) -> float:
	return lerpf(1.0, DIMMEST, smoothstep(CROSSING, PACKED, burning))


## Adds up the light and picks the brightest bursts. Only those light smoke and air.
func _measure() -> void:
	_total = 0.0
	_steady = 0.0
	_bright.clear()
	for flight: Flight in _flights:
		if not flight.is_alight_at(time):
			continue
		flight.measure(time, calm)
		_total += flight.brightness
		_steady += flight.steady
		if flight.brightness > 0.0005:
			_bright.append(flight)
	_bright.sort_custom(_brighter)
	if _bright.size() > LIGHTS:
		_bright.resize(LIGHTS)


func _light_air() -> void:
	var places: PackedVector3Array = PackedVector3Array()
	var lights: PackedVector3Array = PackedVector3Array()
	var glows: PackedVector3Array = PackedVector3Array()
	var radii: PackedFloat32Array = PackedFloat32Array()
	places.resize(LIGHTS)
	lights.resize(LIGHTS)
	glows.resize(LIGHTS)
	radii.resize(LIGHTS)
	var share: float = HALO_LIGHT / (1.0 + 0.35 * _total)
	for index: int in _bright.size():
		var flight: Flight = _bright[index]
		var light: Vector3 = Vector3(flight.light.r, flight.light.g, flight.light.b)
		places[index] = flight.burst_place()
		lights[index] = light * (CALM_SMOKE_LIGHT if calm else SMOKE_LIGHT)
		glows[index] = light * share
		radii[index] = flight.bloom.radius * HALO_REACH
	_smoke_material.set_shader_parameter(&"burst_place", places)
	_smoke_material.set_shader_parameter(&"burst_light", lights)
	_halo_material.set_shader_parameter(&"burst_place", places)
	_halo_material.set_shader_parameter(&"burst_glow", glows)
	_halo_material.set_shader_parameter(&"burst_radius", radii)
	_halos.visible = not _bright.is_empty()
	_halos.multimesh.visible_instance_count = _bright.size()


## One soft disc for each of the brightest bursts. The shader knows their places.
func _make_halos(quad: QuadMesh) -> MultiMeshInstance3D:
	var node: MultiMeshInstance3D = MultiMeshInstance3D.new()
	node.multimesh = MultiMesh.new()
	node.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	node.multimesh.mesh = quad
	node.multimesh.custom_aabb = ShellPool.REACH
	node.multimesh.instance_count = LIGHTS
	node.custom_aabb = ShellPool.REACH
	node.material_override = _halo_material
	node.layers = SKY_LAYER
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	return node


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
