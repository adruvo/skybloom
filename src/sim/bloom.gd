class_name Bloom
extends RefCounted
## A shell in flight as plain numbers: every point of light with its start, speed and life.
## BloomBuilder makes it, the sky draws it, the analyser measures it. Nobody else decides
## anything about how a shell looks.
##
## Time 0 is the moment the shell leaves the mortar. Positions are metres from the mortar:
## x right, y up, z toward the crowd.

const LIGHT_STEP: float = 0.1
## Photosensitivity mode spreads the light of a break over this many seconds.
const SOFT_SECONDS: float = 1.2
const SOFT_SAMPLES: int = 7

var origins: PackedVector3Array = PackedVector3Array()
var velocities: PackedVector3Array = PackedVector3Array()
var births: PackedFloat32Array = PackedFloat32Array()
## Seconds after birth: when the star lights and when it is gone.
var ignites: PackedFloat32Array = PackedFloat32Array()
var ends: PackedFloat32Array = PackedFloat32Array()
var drags: PackedFloat32Array = PackedFloat32Array()
var kinds: PackedInt32Array = PackedInt32Array()
## 0 to 1, different for every star: rhythm of strobes, phase of sway, grain pattern.
var seeds: PackedFloat32Array = PackedFloat32Array()
var strengths: PackedFloat32Array = PackedFloat32Array()

## Metres between neighbours when the bloom is open, for every star packed by hand.
var rooms: PackedFloat32Array = PackedFloat32Array()

## Number of stars that were packed by hand; they come first in the arrays.
var packed_count: int = 0
## Those of them that lie in the big shell itself and draw its figure. The rest came in small
## shells and opens later.
var figure_count: int = 0
## Seconds after the launch of every break, and the places of those of the small shells.
var openings: PackedFloat32Array = PackedFloat32Array()
var opened_at: PackedVector3Array = PackedVector3Array()
var burst_at: float = 0.0
var burst_point: Vector3 = Vector3.ZERO
## Speed of the closed shell when it opened. Every star keeps it, so nobody sees it in the figure.
var drift: Vector3 = Vector3.ZERO
## Metres the bloom reaches.
var radius: float = 0.0
var duration: float = 0.0
var noises: Array[ShellSound] = []
## Light the whole shell gives, one colour every LIGHT_STEP seconds. rgb is the light,
## not normalised: a full six inch shell is around 1.
var light: PackedColorArray = PackedColorArray()

var _soft: PackedColorArray = PackedColorArray()


func size() -> int:
	return origins.size()


func add(
	origin: Vector3, velocity: Vector3, birth: float, kind: int, seed: float, burn: float
) -> int:
	var family: int = StarKind.family(kind)
	origins.append(origin)
	velocities.append(velocity)
	births.append(birth)
	ignites.append(StarFamilies.number(family, "ignite"))
	ends.append(burn)
	drags.append(StarFamilies.number(family, "drag"))
	kinds.append(kind)
	seeds.append(seed)
	strengths.append(1.0)
	duration = maxf(duration, birth + burn)
	return origins.size() - 1


## Place of a star at a time since launch. The same function the graphics card runs.
func position(index: int, time: float) -> Vector3:
	var age: float = maxf(time - births[index], 0.0)
	var family: int = StarKind.family(kinds[index])
	var place: Vector3 = Ballistics.position(origins[index], velocities[index], drags[index], age)
	var size_of_sway: float = StarFamilies.number(family, "sway")
	if size_of_sway > 0.0:
		var hz: float = StarFamilies.number(family, "sway_hz")
		place += Ballistics.sway(size_of_sway, hz, seeds[index], age)
	return place


## Where a star of the big shell is, seen from the middle of the bloom: without the fall and the
## drift that all stars have in common.
func from_middle(index: int, age: float) -> Vector3:
	return (velocities[index] - drift) * Ballistics.reach(drags[index], age)


## The place a star has in the figure, in units of the shell. Slow stars and fast ones draw the
## same line, only not at the same moment, and the eye puts it together.
func in_figure(index: int) -> Vector3:
	var reach: float = StarFamilies.number(StarKind.family(kinds[index]), "reach")
	return (velocities[index] - drift) / (drags[index] * radius * reach)


## 0 dark to 1 full. Strobes count with their average.
func brightness(index: int, time: float) -> float:
	var age: float = time - births[index]
	if age < ignites[index] or age > ends[index]:
		return 0.0
	return Ballistics.light(ignites[index], ends[index], age) * strengths[index]


## Colour id at a time: changing stars go through their stages in equal parts.
func colour(index: int, time: float) -> int:
	var kind: int = kinds[index]
	if StarKind.family(kind) != StarFamilies.Id.CHANGING:
		return StarKind.colour(kind)
	var lit: float = (time - births[index] - ignites[index]) / (ends[index] - ignites[index])
	if StarKind.third(kind) == StarKind.second(kind):
		return StarKind.colour(kind) if lit < 0.45 else StarKind.second(kind)
	if lit < 0.33:
		return StarKind.colour(kind)
	return StarKind.second(kind) if lit < 0.66 else StarKind.third(kind)


## Light of the whole shell at a time since launch.
func light_at(time: float) -> Color:
	return _read(light, time)


## The same light without its flash: the mean of the seconds around a moment. Worked out once.
func soft_light_at(time: float) -> Color:
	if _soft.is_empty():
		var around: float = SOFT_SECONDS * 0.5
		for step: int in ceili((duration + around) / LIGHT_STEP) + 2:
			_soft.append(_mean_light(float(step) * LIGHT_STEP))
	return _read(_soft, time)


func _mean_light(time: float) -> Color:
	var sum: Color = Color(0.0, 0.0, 0.0)
	for sample: int in SOFT_SAMPLES:
		var share: float = float(sample) / float(SOFT_SAMPLES - 1) - 0.5
		sum += light_at(time + share * SOFT_SECONDS)
	return sum / float(SOFT_SAMPLES)


static func _read(steps: PackedColorArray, time: float) -> Color:
	var place: float = time / LIGHT_STEP
	var index: int = int(floorf(place))
	if index < 0 or index >= steps.size() - 1:
		return Color(0.0, 0.0, 0.0)
	return steps[index].lerp(steps[index + 1], place - floorf(place))
