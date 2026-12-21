class_name Flight
extends RefCounted
## One launched shell in the sky: its nodes, uploaded once, and the time span it is seen.

const SMOKE_SECONDS: float = 13.0

var bloom: Bloom
var mortar: Vector3
var launched: float
var nodes: Array[GeometryInstance3D] = []
var halo: MeshInstance3D
## Light it gives at the time the sky shows, and how bright that looks. Set by FireworkSky.
var light: Color = Color(0.0, 0.0, 0.0)
var brightness: float = 0.0


func _init(shell: Bloom, place: Vector3, at: float) -> void:
	bloom = shell
	mortar = place
	launched = at


func burst_time() -> float:
	return launched + bloom.burst_at


func burst_place() -> Vector3:
	return mortar + bloom.burst_point


func ends_at() -> float:
	return launched + maxf(bloom.duration + 1.5, bloom.burst_at + SMOKE_SECONDS)


func is_seen_at(time: float) -> bool:
	return time >= launched and time <= ends_at()


## calm is the photosensitivity mode: the light swells instead of flashing.
func measure(time: float, calm: bool) -> void:
	var since: float = time - launched
	light = bloom.soft_light_at(since) if calm else bloom.light_at(since)
	brightness = light.get_luminance()


func free_nodes() -> void:
	for node: GeometryInstance3D in nodes:
		node.queue_free()
	nodes.clear()
	halo = null
