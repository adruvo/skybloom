class_name BloomAnalyser
extends RefCounted
## Measures a finished bloom the way the shore sees it (architecture decision 2). It gets
## the bloom, never the recipe, so any road to a look counts.

## Moment after the burst at which the figure is read.
const LOOK_AT: float = 1.0
## Stars per square metre of radius in a full shell.
const FULL_DENSITY: float = 0.0456
## Shares of the whole burn that count as its beginning and its end.
const BEGINNING: float = 0.3
const END: float = 0.7
const MOMENTS: int = 5
## The lowest lights: one in so many.
const LOW_SHARE: int = 24
## Below this share of the peak a bloom counts as gone.
const GONE: float = 0.12


static func measure(bloom: Bloom) -> BloomTraits:
	var traits: BloomTraits = BloomTraits.new()
	traits.palette.resize(StarColours.COUNT)
	traits.shape_fits.resize(BloomShape.Id.size())
	if bloom.packed_count == 0:
		return traits
	var points: PackedVector3Array = figure(bloom)
	var lines: PackedVector3Array = drawing(bloom)
	traits.shape_fits = BloomShape.fits(points, lines)
	traits.shape = BloomShape.best(traits.shape_fits)
	traits.symmetry = BloomShape.symmetry(points)
	if traits.shape_fits[BloomShape.Id.FLAT] > 0.0:
		for drawn: int in Figures.STROKES:
			traits.behind_fits[drawn] = BloomShape.fit_from_behind(lines, drawn as BloomShape.Id)
	for number: int in BloomTraits.MOST_ARMS + 1:
		traits.arms.append(BloomPetals.fit(lines, number) if number > 1 else 0.0)
	traits.lights = bloom.packed_count
	traits.openings = bloom.openings.size()
	traits.later = bloom.openings[-1] - bloom.openings[0]
	traits.lowest = _lowest(bloom)
	traits.left = _left(bloom, points)
	traits.height = bloom.burst_point.y
	traits.moment = bloom.burst_at
	traits.size = _size(bloom)
	traits.palette = _palette(bloom, 0.0, 1.0)
	traits.warmth = _warmth(traits.palette)
	traits.contrast = contrast_of(traits.palette)
	traits.density = clampf(
		float(bloom.packed_count) / (FULL_DENSITY * bloom.radius * bloom.radius), 0.0, 1.0
	)
	_read_light(bloom, traits)
	var length: float = traits.duration
	traits.early = _palette_between(bloom, 0.0, length * BEGINNING)
	traits.late = _palette_between(bloom, length * END, length)
	traits.softness = _softness(bloom)
	traits.loudness = loudness(bloom)
	traits.surprise = _surprise(bloom)
	return traits


## Where the stars of the big shell are when the figure is read, in bench axes, seen from the
## middle of the bloom. A shell that holds only small ones is read from those.
static func figure(bloom: Bloom) -> PackedVector3Array:
	var result: PackedVector3Array = PackedVector3Array()
	for index: int in bloom.figure_count:
		result.append(BloomBuilder.from_sky(bloom.from_middle(index, LOOK_AT)))
	return result if bloom.figure_count > 0 else _small_ones(bloom)


## The same stars where they lie on the lines they draw, however far their kind flies.
static func drawing(bloom: Bloom) -> PackedVector3Array:
	var result: PackedVector3Array = PackedVector3Array()
	for index: int in bloom.figure_count:
		result.append(BloomBuilder.from_sky(bloom.in_figure(index)))
	return result if bloom.figure_count > 0 else _small_ones(bloom)


static func _small_ones(bloom: Bloom) -> PackedVector3Array:
	var result: PackedVector3Array = PackedVector3Array()
	for index: int in bloom.packed_count:
		var place: Vector3 = bloom.position(index, bloom.births[index] + LOOK_AT)
		result.append(BloomBuilder.from_sky(place - bloom.burst_point))
	return result


## Distance that nine of ten stars stay within at half burn, around their own middle.
static func _size(bloom: Bloom) -> float:
	var places: PackedVector3Array = PackedVector3Array()
	var middle: Vector3 = Vector3.ZERO
	for index: int in bloom.packed_count:
		var place: Vector3 = bloom.position(index, bloom.births[index] + bloom.ends[index] * 0.6)
		places.append(place)
		middle += place
	middle /= float(places.size())
	var away: PackedFloat32Array = PackedFloat32Array()
	for place: Vector3 in places:
		away.append(place.distance_to(middle))
	away.sort()
	return away[int(float(away.size() - 1) * 0.9)]


## Share of light by colour between two moments of each star's burn (0 start, 1 end).
static func _palette(bloom: Bloom, from: float, to: float) -> PackedFloat32Array:
	var result: PackedFloat32Array = PackedFloat32Array()
	result.resize(StarColours.COUNT)
	var total: float = 0.0
	for index: int in bloom.packed_count:
		var family: int = StarKind.family(bloom.kinds[index])
		var glow: float = StarFamilies.number(family, "glow") * bloom.ends[index]
		var lit: float = bloom.ends[index] - bloom.ignites[index]
		for step: int in 4:
			var along: float = lerpf(from, to, (float(step) + 0.5) / 4.0)
			var at: float = bloom.births[index] + bloom.ignites[index] + lit * along
			result[bloom.colour(index, at)] += glow
			total += glow
	for colour: int in result.size():
		result[colour] /= maxf(total, 0.0001)
	return result


## Share of light by colour while the whole bloom burns, in seconds after its first break.
static func _palette_between(bloom: Bloom, from: float, to: float) -> PackedFloat32Array:
	var result: PackedFloat32Array = PackedFloat32Array()
	result.resize(StarColours.COUNT)
	var total: float = 0.0
	# Stars of one kind that were born together burn alike, so one of them speaks for all.
	var counts: Dictionary[Vector2i, int] = {}
	var one: Dictionary[Vector2i, int] = {}
	for index: int in bloom.packed_count:
		var group: Vector2i = Vector2i(bloom.kinds[index], roundi(bloom.births[index] * 20.0))
		counts[group] = counts.get(group, 0) + 1
		one[group] = index
	for group: Vector2i in counts:
		var index: int = one[group]
		var glow: float = StarFamilies.number(StarKind.family(group.x), "glow")
		for step: int in MOMENTS:
			var share: float = (float(step) + 0.5) / float(MOMENTS)
			var at: float = bloom.openings[0] + lerpf(from, to, share)
			var age: float = at - bloom.births[index]
			if age < bloom.ignites[index] or age > bloom.ends[index]:
				continue
			var light: float = Ballistics.light(bloom.ignites[index], bloom.ends[index], age)
			light *= glow * float(counts[group])
			result[bloom.colour(index, at)] += light
			total += light
	for colour: int in result.size():
		result[colour] /= maxf(total, 0.0001)
	return result


## Where the lowest lights are when they go out.
static func _lowest(bloom: Bloom) -> float:
	var heights: PackedFloat32Array = PackedFloat32Array()
	for index: int in bloom.packed_count:
		heights.append(bloom.position(index, bloom.births[index] + bloom.ends[index] * 0.9).y)
	heights.sort()
	return heights[mini(heights.size() / LOW_SHARE, heights.size() - 1)]


## A star in the middle counts for both sides.
static func _left(bloom: Bloom, points: PackedVector3Array) -> PackedFloat32Array:
	var result: PackedFloat32Array = PackedFloat32Array()
	var counts: PackedFloat32Array = PackedFloat32Array()
	result.resize(StarColours.COUNT)
	counts.resize(StarColours.COUNT)
	var middle: float = bloom.radius * 0.02
	for index: int in points.size():
		var colour: int = StarKind.colour(bloom.kinds[index])
		var x: float = points[index].x
		counts[colour] += 1.0
		result[colour] += 0.5 if absf(x) < middle else float(x < 0.0)
	for colour: int in result.size():
		result[colour] /= maxf(counts[colour], 1.0)
	return result


static func _warmth(palette: PackedFloat32Array) -> float:
	var result: float = 0.0
	for colour: int in palette.size():
		result += palette[colour] * StarColours.WARMTH[colour]
	return result


## Two strong colours far apart give 1; one colour alone gives 0.
static func contrast_of(palette: PackedFloat32Array) -> float:
	var result: float = 0.0
	for first: int in palette.size():
		for second: int in range(first + 1, palette.size()):
			var both: float = 4.0 * palette[first] * palette[second]
			if both > 0.0:
				result += both * apart(first, second)
	return clampf(result, 0.0, 1.0)


## How different two colours look, 0 to 1.
static func apart(first: int, second: int) -> float:
	var a: Color = StarColours.light(first)
	var b: Color = StarColours.light(second)
	return clampf(Vector3(a.r - b.r, a.g - b.g, a.b - b.b).length() / 1.05, 0.0, 1.0)


static func _read_light(bloom: Bloom, traits: BloomTraits) -> void:
	var first: int = ceili(
		(bloom.burst_at + StarFamilies.number(StarFamilies.Id.FLASH, "burn")) / 0.1
	)
	var peak: float = 0.0
	for step: int in range(first, bloom.light.size()):
		peak = maxf(peak, bloom.light[step].get_luminance())
	traits.brightness = peak
	for step: int in range(bloom.light.size() - 1, first, -1):
		if bloom.light[step].get_luminance() > peak * GONE:
			traits.duration = float(step) * Bloom.LIGHT_STEP - bloom.burst_at
			return


## Soft is slow, lasting and gentle; a hard throw takes some of it away.
static func _softness(bloom: Bloom) -> float:
	var total: float = 0.0
	for index: int in bloom.packed_count:
		total += StarFamilies.number(StarKind.family(bloom.kinds[index]), "soft")
	var gentle: float = total / float(bloom.packed_count)
	var throw: float = _bang(bloom)
	return clampf(gentle - 0.45 * maxf(throw - 0.35, 0.0), 0.0, 1.0)


static func _bang(bloom: Bloom) -> float:
	for noise: ShellSound in bloom.noises:
		if noise.kind == ShellSound.Kind.BREAK:
			return noise.gain
	return 0.0


static func loudness(bloom: Bloom) -> float:
	var result: float = _bang(bloom) * 0.6
	for noise: ShellSound in bloom.noises:
		match noise.kind:
			ShellSound.Kind.BREAK:
				if noise.at > bloom.burst_at:
					result += 0.1 * noise.gain * sqrt(float(noise.count))
			ShellSound.Kind.CRACKLE:
				result += 0.45 * noise.gain
			ShellSound.Kind.WHISTLE:
				result += 0.6 * noise.gain
			ShellSound.Kind.SPLIT:
				result += 0.25 * noise.gain
	return clampf(result, 0.0, 1.0)


## Something that becomes something else: new colours, a late light, an ending with a snap.
static func _surprise(bloom: Bloom) -> float:
	var early: PackedFloat32Array = _palette(bloom, 0.0, 0.3)
	var late: PackedFloat32Array = _palette(bloom, 0.7, 1.0)
	var moved: float = 0.0
	for colour: int in early.size():
		moved += absf(early[colour] - late[colour]) * 0.5
	var ghost: float = 0.0
	var snap: float = 0.0
	for index: int in bloom.packed_count:
		var family: int = StarKind.family(bloom.kinds[index])
		if StarFamilies.number(family, "ignite") > 0.5:
			ghost += 1.0
		if StarFamilies.ending(family) != StarFamilies.Ending.FADE:
			snap += 1.0
	var count: float = float(bloom.packed_count)
	var again: float = 0.4 if bloom.openings.size() > 1 else 0.0
	return clampf(moved + again + 0.85 * ghost / count + 0.55 * snap / count, 0.0, 1.0)
