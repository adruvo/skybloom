class_name Flight
extends RefCounted
## One launched shell in the sky: where and when it flies and the light it gives.

const SMOKE_SECONDS: float = 13.0
const AFTERGLOW: float = 1.5
const DARK: float = -1.0

var bloom: Bloom
var mortar: Vector3
var launched: float
## Moments of the sky, worked out once because the sky asks for them in every frame: the break and
## where it is, the last spark, and the last of the smoke.
var burst_time: float
var burst_place: Vector3
var stars_end_at: float
var ends_at: float
## When the next of its sounds is made, see expect_sound().
var next_sound: float = INF
## Points of light uploaded for it.
var lights: int = 0
## Its stars are in the picture.
var is_shown: bool = false
var glow: Glow
## Light it gives at the time the sky shows, and how bright that looks. Set by FireworkSky, the
## colour only for the brightest.
var light: Color = Color(0.0, 0.0, 0.0)
var brightness: float = 0.0
## The same without the flash, as an eye gets used to it.
var steady: float = 0.0


func _init(shell: Bloom, place: Vector3, at: float) -> void:
	bloom = shell
	mortar = place
	launched = at
	burst_time = launched + bloom.burst_at
	burst_place = mortar + bloom.burst_point
	stars_end_at = launched + bloom.duration + AFTERGLOW
	ends_at = maxf(stars_end_at, burst_time + SMOKE_SECONDS)


## True when stars of both shells burn at the same time.
func burns_with(other: Flight) -> bool:
	return burst_time < other.stars_end_at and other.burst_time < stars_end_at


func is_alight_at(time: float) -> bool:
	return time >= launched and time <= stars_end_at


## Finds the first sound later than a moment.
func expect_sound(after: float) -> void:
	next_sound = INF
	for noise: ShellSound in bloom.noises:
		var at: float = launched + noise.at
		if at > after:
			next_sound = minf(next_sound, at)


## What it gives at a moment, or DARK before the launch and after the last spark. All in one step,
## because the sky asks every shell in every frame. calm is the photosensitivity mode: the light
## swells instead of flashing.
func measure(time: float, calm: bool) -> float:
	brightness = 0.0
	steady = 0.0
	if time < launched or time > stars_end_at:
		return DARK
	var place: float = (time - launched) / Bloom.LIGHT_STEP
	var step: int = int(place)
	if step < glow.full.size() - 1:
		var share: float = place - float(step)
		steady = lerpf(glow.soft[step], glow.soft[step + 1], share)
		brightness = steady
		if not calm:
			brightness = lerpf(glow.full[step], glow.full[step + 1], share)
	return brightness


## The colour of that light.
func shine(time: float, calm: bool) -> void:
	var since: float = time - launched
	light = bloom.soft_light_at(since) if calm else bloom.light_at(since)
