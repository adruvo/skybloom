class_name InnerShells
extends RefCounted
## Small shells packed inside a big one. They fly out with its stars, go on for a moment and
## open on their own. How long that takes is up to the fuse of the small shell.

## How many of them fit, and how much of the opening one takes, by casing.
const MOST: PackedInt32Array = [0, 0, 1, 4, 8]
const RADIUS: PackedFloat32Array = [0.0, 0.0, 0.4, 0.3, 0.22]
## Room between a small shell and the stars round it.
const PADDING: float = 0.03
## Reach compared with the stars of the outer shell, and drag.
const REACH: float = 0.62
const DRAG: float = 1.5
## A small shell opens smaller inside another one, there is less to push against.
const SCALE: float = 0.72
const EARLIEST: float = 0.4
const LATEST: float = 1.9
const FLASH: float = 0.4
const BANG: float = 0.6


## Seconds between the big break and the small ones.
static func delay(inner: ShellDesign) -> float:
	return lerpf(EARLIEST, LATEST, inner.fuse)


## True when a small shell has room at a place between those that lie there.
static func fits(casing: int, place: Vector3, others: PackedVector3Array) -> bool:
	var radius: float = RADIUS[casing]
	if others.size() >= MOST[casing] or place.length() + radius > 1.0:
		return false
	for other: Vector3 in others:
		if other.distance_to(place) < radius * 2.0:
			return false
	return true


static func covers(design: ShellDesign, place: Vector3) -> bool:
	for ball: Vector3 in design.inner_at:
		if ball.distance_to(place) < RADIUS[design.casing] + PADDING:
			return true
	return false


## Adds the stars of every small shell behind those that were packed in the big one.
static func add_stars(bloom: Bloom, design: ShellDesign, drift: Vector3) -> void:
	if design.inner_at.is_empty():
		return
	var small: Bloom = BloomBuilder.build(design.inner)
	var own_drift: Vector3 = BloomBuilder.drift_of(design.inner)
	var later: float = delay(design.inner)
	for ball: Vector3 in design.inner_at:
		var speed: Vector3 = _speed(bloom, ball, drift)
		var place: Vector3 = Ballistics.position(bloom.burst_point, speed, DRAG, later)
		var moving: Vector3 = Ballistics.velocity_at(speed, DRAG, later) * 0.5
		for index: int in small.packed_count:
			var star: int = bloom.add(
				place,
				(small.velocities[index] - own_drift) * SCALE + moving,
				bloom.burst_at + later,
				small.kinds[index],
				small.seeds[index],
				small.ends[index]
			)
			bloom.strengths[star] = small.strengths[index]
			bloom.rooms.append(small.rooms[index] * SCALE)
		bloom.openings.append(bloom.burst_at + later)
		bloom.opened_at.append(place)


## Sparks behind each small shell on its way, a flash and a bang where it opens.
static func add_breaks(bloom: Bloom, design: ShellDesign, drift: Vector3) -> void:
	if design.inner_at.is_empty():
		return
	var spark: int = StarKind.pack(StarFamilies.Id.RISING, StarColours.Id.GOLD)
	var flash: int = StarKind.pack(StarFamilies.Id.FLASH, StarColours.Id.WHITE)
	var lasting: float = StarFamilies.number(StarFamilies.Id.FLASH, "burn")
	var later: float = delay(design.inner)
	for index: int in design.inner_at.size():
		var speed: Vector3 = _speed(bloom, design.inner_at[index], drift)
		var tail: int = bloom.add(bloom.burst_point, speed, bloom.burst_at, spark, 0.4, later)
		bloom.drags[tail] = DRAG
		bloom.strengths[tail] = 0.35
		var at: float = bloom.burst_at + later
		var light: int = bloom.add(bloom.opened_at[index], Vector3.ZERO, at, flash, 0.5, lasting)
		bloom.strengths[light] = FLASH
	var gain: float = BANG * (0.35 + 0.65 * design.inner.charge)
	bloom.noises.append(
		ShellSound.new(ShellSound.Kind.BREAK, bloom.burst_at + later, gain, design.inner_at.size())
	)


static func _speed(bloom: Bloom, ball: Vector3, drift: Vector3) -> Vector3:
	return BloomBuilder.to_sky(ball) * bloom.radius * REACH * DRAG + drift
