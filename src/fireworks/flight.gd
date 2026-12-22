class_name Flight
extends RefCounted
## One launched shell in the sky: where and when it flies and the light it gives.

const SMOKE_SECONDS: float = 13.0
const AFTERGLOW: float = 1.5

var bloom: Bloom
var mortar: Vector3
var launched: float
## Points of light uploaded for it.
var lights: int = 0
## Light it gives at the time the sky shows, and how bright that looks. Set by FireworkSky.
var light: Color = Color(0.0, 0.0, 0.0)
var brightness: float = 0.0
## The same without the flash, as an eye gets used to it.
var steady: float = 0.0


func _init(shell: Bloom, place: Vector3, at: float) -> void:
	bloom = shell
	mortar = place
	launched = at


func burst_time() -> float:
	return launched + bloom.burst_at


func burst_place() -> Vector3:
	return mortar + bloom.burst_point


func ends_at() -> float:
	return maxf(stars_end_at(), burst_time() + SMOKE_SECONDS)


## True when stars of both shells burn at the same time.
func burns_with(other: Flight) -> bool:
	return burst_time() < other.stars_end_at() and other.burst_time() < stars_end_at()


func is_alight_at(time: float) -> bool:
	return time >= launched and time <= stars_end_at()


## calm is the photosensitivity mode: the light swells instead of flashing.
func measure(time: float, calm: bool) -> void:
	var since: float = time - launched
	var soft: Color = bloom.soft_light_at(since)
	light = soft if calm else bloom.light_at(since)
	brightness = light.get_luminance()
	steady = soft.get_luminance()


## When the last spark is out. The smoke stays longer.
func stars_end_at() -> float:
	return launched + bloom.duration + AFTERGLOW
