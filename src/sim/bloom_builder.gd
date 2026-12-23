class_name BloomBuilder
extends RefCounted
## Turns a packed shell into the bloom it makes. The only place that knows how charge,
## wraps, fuse and star position become flight.

## Drag of the closed shell on its way up.
const CLIMB_DRAG: float = 0.1
## The bloom leans a little so a ring reads as a ring in space, not as a flat print.
const LEAN: Vector2 = Vector2(0.16, 0.24)
const CRACKLE_BITS: int = 5
const CRACKLE_SPREAD: float = 0.55
const SPLIT_SPEED: float = 26.0
## Light of one star of glow 10 seen from the bay, chosen so a full six inch shell gives 1.
const LIGHT_PER_STAR: float = 0.0006

const SMOOTH_SCATTER: float = 0.022
const RAGGED_SCATTER: float = 0.2


static func build(design: ShellDesign) -> Bloom:
	var bloom: Bloom = Bloom.new()
	var rng: SimRng = SimRng.new(design.fingerprint())
	var speed_up: float = Ballistics.climb_speed(Casings.height(design.casing), CLIMB_DRAG)
	bloom.burst_at = fuse_seconds(design.casing, design.fuse)
	var climb: Vector3 = Vector3.UP * speed_up
	bloom.burst_point = Ballistics.position(Vector3.ZERO, climb, CLIMB_DRAG, bloom.burst_at)
	var drift: Vector3 = drift_of(design)
	bloom.drift = drift
	bloom.radius = Casings.radius(design.casing) * reach_of_charge(design.charge)
	_pack_stars(bloom, design, drift, rng)
	bloom.figure_count = design.positions().size()
	if bloom.figure_count > 0:
		bloom.openings.append(bloom.burst_at)
	InnerShells.add_stars(bloom, design, drift)
	bloom.packed_count = bloom.size()
	_end_effects(bloom, rng)
	_flash(bloom, design)
	InnerShells.add_breaks(bloom, design, drift)
	_rising_tail(bloom, climb, design)
	_noises(bloom, design)
	_light_curve(bloom)
	return bloom


## How fast the closed shell still moves when it opens. Every star keeps that.
static func drift_of(design: ShellDesign) -> Vector3:
	var speed: float = Ballistics.climb_speed(Casings.height(design.casing), CLIMB_DRAG)
	var at: float = fuse_seconds(design.casing, design.fuse)
	return Ballistics.velocity_at(Vector3.UP * speed, CLIMB_DRAG, at)


## Seconds from launch to burst. fuse 0.5 is the top of the climb.
static func fuse_seconds(casing: int, fuse: float) -> float:
	var speed: float = Ballistics.climb_speed(Casings.height(casing), CLIMB_DRAG)
	return Ballistics.climb_seconds(speed, CLIMB_DRAG) * lerpf(0.62, 1.38, fuse)


## More charge throws the stars wider.
static func reach_of_charge(charge: float) -> float:
	return lerpf(0.55, 1.35, charge)


## From the bench (x right, z toward the player, y out of the bowl) to the sky as the
## crowd sees it: what lies at the top of the bowl is at the top of the bloom.
static func to_sky(point: Vector3) -> Vector3:
	var upright: Vector3 = Vector3(point.x, -point.z, point.y)
	return upright.rotated(Vector3.RIGHT, LEAN.x).rotated(Vector3.UP, LEAN.y)


## The way back: a direction in the sky as it lay on the bench.
static func from_sky(way: Vector3) -> Vector3:
	var upright: Vector3 = way.rotated(Vector3.UP, -LEAN.y).rotated(Vector3.RIGHT, -LEAN.x)
	return Vector3(upright.x, upright.z, -upright.y)


static func _pack_stars(bloom: Bloom, design: ShellDesign, drift: Vector3, rng: SimRng) -> void:
	var points: PackedVector3Array = design.positions()
	var kinds: PackedInt32Array = design.kinds()
	var scatter: float = lerpf(RAGGED_SCATTER, SMOOTH_SCATTER, design.roundness())
	for index: int in points.size():
		var family: int = StarKind.family(kinds[index])
		var off: Vector3 = Vector3(_bell(rng), _bell(rng), _bell(rng)) * scatter
		var velocity: Vector3 = to_sky(points[index] + off * maxf(points[index].length(), 0.35))
		# Drag stops a star after speed / drag metres, so this speed ends at its reach.
		var reach: float = bloom.radius * StarFamilies.number(family, "reach")
		var speed: float = reach * StarFamilies.number(family, "drag")
		var burn: float = StarFamilies.number(family, "burn") * (1.0 + _bell(rng) * 0.07)
		var star: int = bloom.add(
			bloom.burst_point,
			velocity * speed + drift,
			bloom.burst_at,
			kinds[index],
			rng.next_float(),
			burn
		)
		bloom.strengths[star] = lerpf(0.55, 1.3, pow(rng.next_float(), 1.5))
		var flat: bool = absf(points[index].y) <= ShellDesign.RIM
		var layer: BenchGeometry.Layer = (
			BenchGeometry.Layer.PLATE if flat else BenchGeometry.Layer.OUTER
		)
		bloom.rooms.append(BenchGeometry.spacing(design.casing, layer) * reach)


## Stars that crackle or split at the end of their burn.
static func _end_effects(bloom: Bloom, rng: SimRng) -> void:
	for index: int in bloom.packed_count:
		match StarFamilies.ending(StarKind.family(bloom.kinds[index])):
			StarFamilies.Ending.CRACKLE:
				_crackle(bloom, index, rng)
			StarFamilies.Ending.SPLIT:
				_split(bloom, index)


static func _crackle(bloom: Bloom, index: int, rng: SimRng) -> void:
	var end: float = bloom.ends[index]
	var born: float = bloom.births[index] + end
	var place: Vector3 = bloom.position(index, born)
	var moving: Vector3 = Ballistics.velocity_at(bloom.velocities[index], bloom.drags[index], end)
	var kind: int = StarKind.pack(StarFamilies.Id.CRACKLE_BIT, StarColours.Id.WHITE)
	var burn: float = StarFamilies.number(StarFamilies.Id.CRACKLE_BIT, "burn")
	for bit: int in CRACKLE_BITS:
		var later: float = rng.next_float() * CRACKLE_SPREAD
		var way: Vector3 = Vector3(_bell(rng), _bell(rng), _bell(rng)) * 34.0
		var from: Vector3 = place + moving * later + way * 0.05
		bloom.add(from, moving * 0.4 + way, born + later, kind, rng.next_float(), burn)


static func _split(bloom: Bloom, index: int) -> void:
	var end: float = bloom.ends[index]
	var born: float = bloom.births[index] + end
	var place: Vector3 = bloom.position(index, born)
	var start: Vector3 = bloom.velocities[index]
	var moving: Vector3 = Ballistics.velocity_at(start, bloom.drags[index], end)
	var side: Vector3 = moving.cross(Vector3(0.31, 0.17, 0.93)).normalized()
	var other: Vector3 = side.cross(moving.normalized())
	var kind: int = StarKind.pack(StarFamilies.Id.SPLIT, StarKind.colour(bloom.kinds[index]))
	var burn: float = StarFamilies.number(StarFamilies.Id.SPLIT, "burn")
	for way: Vector3 in [side, -side, other, -other] as Array[Vector3]:
		var velocity: Vector3 = moving * 0.55 + way * SPLIT_SPEED
		bloom.add(place, velocity, born, kind, bloom.seeds[index], burn)


static func _flash(bloom: Bloom, design: ShellDesign) -> void:
	var kind: int = StarKind.pack(StarFamilies.Id.FLASH, StarColours.Id.WHITE)
	var burn: float = StarFamilies.number(StarFamilies.Id.FLASH, "burn")
	var index: int = bloom.add(bloom.burst_point, Vector3.ZERO, bloom.burst_at, kind, 0.5, burn)
	bloom.strengths[index] = lerpf(0.35, 1.0, design.charge) * bloom.radius / 88.0


static func _rising_tail(bloom: Bloom, climb: Vector3, design: ShellDesign) -> void:
	var kind: int = StarKind.pack(StarFamilies.Id.RISING, StarColours.Id.GOLD)
	var index: int = bloom.add(Vector3.ZERO, climb, 0.0, kind, 0.3, bloom.burst_at + 0.05)
	bloom.drags[index] = CLIMB_DRAG
	bloom.strengths[index] = 0.6 + 0.1 * float(design.casing)


static func _noises(bloom: Bloom, design: ShellDesign) -> void:
	var size: float = float(Casings.inch(design.casing)) / 6.0
	bloom.noises.append(ShellSound.new(ShellSound.Kind.LIFT, 0.0, 0.35 + 0.2 * size))
	var bang: float = (0.35 + 0.65 * design.charge) * (0.5 + 0.5 * size)
	bloom.noises.append(ShellSound.new(ShellSound.Kind.BREAK, bloom.burst_at, bang))
	var counts: Dictionary[int, int] = {}
	for index: int in bloom.packed_count:
		var family: int = StarKind.family(bloom.kinds[index])
		var before: int = counts.get(family, 0)
		counts[family] = before + 1
	_noise_of(bloom, counts, StarFamilies.Id.CRACKLE, ShellSound.Kind.CRACKLE, true)
	_noise_of(bloom, counts, StarFamilies.Id.CROSSETTE, ShellSound.Kind.SPLIT, true)
	_noise_of(bloom, counts, StarFamilies.Id.WHISTLE, ShellSound.Kind.WHISTLE, false)


static func _noise_of(
	bloom: Bloom, counts: Dictionary[int, int], family: int, kind: ShellSound.Kind, at_end: bool
) -> void:
	var count: int = counts.get(family, 0)
	if count == 0:
		return
	var later: float = StarFamilies.number(family, "burn") if at_end else 0.0
	var gain: float = clampf(0.25 + float(count) / 120.0, 0.0, 1.0)
	bloom.noises.append(ShellSound.new(kind, bloom.burst_at + later, gain, count))


## Adds up the light of all stars. Stars of one kind born together burn alike, so one of
## them stands for all; that keeps a thousand star shell cheap. It burns as long as they do on
## average: no single star may decide how long people say the shell stayed.
static func _light_curve(bloom: Bloom) -> void:
	var share: Dictionary[int, float] = {}
	var burnt: Dictionary[int, float] = {}
	var sample: Dictionary[int, int] = {}
	for index: int in bloom.size():
		var born: int = roundi(bloom.births[index] / Bloom.LIGHT_STEP)
		var group: int = bloom.kinds[index] | (born << 20)
		var strength: float = bloom.strengths[index]
		var light: float = share.get(group, 0.0)
		var time: float = burnt.get(group, 0.0)
		share[group] = light + strength
		burnt[group] = time + strength * bloom.ends[index]
		if not sample.has(group):
			sample[group] = index
	bloom.light.resize(ceili(bloom.duration / Bloom.LIGHT_STEP) + 2)
	bloom.light.fill(Color(0.0, 0.0, 0.0))
	for group: int in share:
		_add_light(bloom, sample[group], share[group], burnt[group] / maxf(share[group], 0.0001))


static func _add_light(bloom: Bloom, index: int, count: float, end: float) -> void:
	var family: int = StarKind.family(bloom.kinds[index])
	var glow: float = StarFamilies.number(family, "glow") * StarFamilies.number(family, "head")
	var first: int = floori(bloom.births[index] / Bloom.LIGHT_STEP)
	var last: int = ceili((bloom.births[index] + end) / Bloom.LIGHT_STEP)
	for step: int in range(first, mini(last + 1, bloom.light.size())):
		var time: float = float(step) * Bloom.LIGHT_STEP
		var level: float = Ballistics.light(bloom.ignites[index], end, time - bloom.births[index])
		var weight: float = level * count * glow * LIGHT_PER_STAR
		# The colour of a changing star follows the share of its own burn.
		var own: float = (
			bloom.births[index] + (time - bloom.births[index]) * bloom.ends[index] / end
		)
		bloom.light[step] += StarColours.light(bloom.colour(index, own)) * weight


## Roughly bell shaped noise with spread 1, never beyond 3.
static func _bell(rng: SimRng) -> float:
	return (rng.next_float() + rng.next_float() + rng.next_float() - 1.5) * 2.0
