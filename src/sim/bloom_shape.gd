class_name BloomShape
extends RefCounted
## Recognises what a cloud of points looks like to somebody on the shore. Works on plain
## points in bench axes: x right, z down the picture, y depth.

enum Id {
	FREE,
	BALL,
	RING,
	DOUBLE,
	HEART,
	STAR,
	SPIRAL,
	FLAT,
	LETTER_G,
	LETTER_R,
	CLOCK,
	FISH,
	QUESTION,
	CROWN,
	LETTER_K,
}

const KEYS: PackedStringArray = [
	"SHAPE_FREE",
	"SHAPE_BALL",
	"SHAPE_RING",
	"SHAPE_DOUBLE",
	"SHAPE_HEART",
	"SHAPE_STAR",
	"SHAPE_SPIRAL",
	"SHAPE_FLAT",
	"SHAPE_LETTER_G",
	"SHAPE_LETTER_R",
	"SHAPE_CLOCK",
	"SHAPE_FISH",
	"SHAPE_QUESTION",
	"SHAPE_CROWN",
	"SHAPE_LETTER_K",
]
## Below this the crowd sees no figure at all.
const RECOGNISED: float = 0.5
## From here on a drawn figure is read, whatever else its lines could be.
const READ: float = 0.62
## Shapes that are no drawing.
const BODIES: Array[int] = [Id.FREE, Id.BALL, Id.DOUBLE, Id.FLAT]
## Any figure on a plate is flat; a figure people can name wins.
const FLAT_ONLY: float = 0.54
## Of a ball no side may hold less than so much of what the other holds.
const LEAN_ALLOWED: Vector2 = Vector2(0.45, 0.7)
const SIDES: int = 8
## A figure less like its model than this is another one.
const DOUBTFUL: float = 0.35
## Corner to corner of a frame, in the measure of normalised().
const FRAME: float = 0.45
## Mean depth of a flat figure, compared with its width.
const FLAT_BELOW: float = 0.24
const OUTLINE_POINTS: int = 60
const MOST_SAMPLES: int = 160
## Mean distance, in units of the figure's own size, at which a likeness is lost.
const TOLERANCE: float = 0.26
## A ball has stars before its middle. Of an even one an eighth lies within half its width.
const MIDDLE: float = 0.5
const MIDDLE_FEWEST: float = 0.04
const MIDDLE_SHARE: float = 0.1
## Few stars on a plate lie farther apart than those of a bowl, and that is no gap yet.
const BOWL_GAP: Vector2 = Vector2(0.06, 0.12)
const PLATE_GAP: Vector2 = Vector2(0.2, 0.26)
const FEWEST: int = 8
## So many stars inside another bloom, or one in so many, are seen as a bloom of their own.
const FEWEST_INSIDE: int = 6
const SHARE_INSIDE: int = 24
## Slices of the picture around the middle in which the outer bloom is looked for.
const SLICES: int = 16


## How well a bloom matches each shape, 0 to 1. points: where its stars are, seen from the middle.
## lines: the same stars on the lines they draw. A body is judged by the first, a figure by the
## second.
static func fits(points: PackedVector3Array, lines: PackedVector3Array) -> PackedFloat32Array:
	var result: PackedFloat32Array = PackedFloat32Array()
	result.resize(Id.size())
	if points.size() < FEWEST:
		return result
	var solid: PackedVector3Array = _scaled(_thinned(points))
	var picture: PackedVector2Array = PackedVector2Array()
	for point: Vector3 in _thinned(lines):
		picture.append(Vector2(point.x, point.z))
	result[Id.SPIRAL] = BloomSpiral.fit(picture)
	picture = normalised(picture)
	if _is_flat(lines):
		result[Id.FLAT] = FLAT_ONLY
		result[Id.DOUBLE] = _double(solid, PLATE_GAP)
	else:
		result[Id.DOUBLE] = _double(solid, BOWL_GAP)
		result[Id.BALL] = _ball(solid)
	result[Id.RING] = likeness(picture, outline(Id.RING))
	result[Id.HEART] = likeness(picture, outline(Id.HEART))
	result[Id.STAR] = _best_turned(picture, outline(Id.STAR), 6, TAU / 5.0)
	for drawn: int in Figures.STROKES:
		result[drawn] = _drawn_like(picture, drawn as Id, result[Id.RING] < RECOGNISED)
	return result


## How well a figure reads for somebody behind it, as the ferry sees it.
static func fit_from_behind(points: PackedVector3Array, shape: Id) -> float:
	if points.size() < FEWEST:
		return 0.0
	var picture: PackedVector2Array = PackedVector2Array()
	for point: Vector3 in _thinned(points):
		picture.append(Vector2(-point.x, point.z))
	return likeness(normalised(picture), outline(shape))


## The shape the crowd would name. A ball in a ball is round outside as well, but nobody
## calls it only a ball.
static func best(all_fits: PackedFloat32Array) -> Id:
	var winner: int = Id.FREE
	for shape: int in range(1, all_fits.size()):
		if all_fits[shape] >= RECOGNISED and all_fits[shape] > all_fits[winner]:
			winner = shape
	if winner == Id.BALL and all_fits[Id.DOUBLE] >= RECOGNISED:
		return Id.DOUBLE
	if winner == Id.DOUBLE or winner == Id.FLAT:
		# Hands in a dial are no bloom inside a bloom. Who can read a drawing reads it.
		return _best_figure(all_fits, winner as Id)
	return winner as Id


static func _best_figure(all_fits: PackedFloat32Array, otherwise: Id) -> Id:
	var winner: int = Id.FREE
	for shape: int in all_fits.size():
		if not shape in BODIES and all_fits[shape] >= READ and all_fits[shape] > all_fits[winner]:
			winner = shape
	return otherwise if winner == Id.FREE else winner as Id


## Whether something people call named is also a wanted one: a double bloom is still round.
static func counts_as(named: Id, wanted: Id) -> bool:
	return named == wanted or (named == Id.DOUBLE and wanted == Id.BALL)


## Points along a figure, z down as on the bench, centred and scaled like normalised().
static func outline(shape: Id) -> PackedVector2Array:
	var result: PackedVector2Array = PackedVector2Array()
	for index: int in OUTLINE_POINTS:
		result.append(figure_point(shape, float(index) / float(OUTLINE_POINTS)))
	return normalised(result)


## A place on a figure that fits the unit circle. along runs from 0 to 1.
static func figure_point(shape: Id, along: float) -> Vector2:
	if Figures.STROKES.has(shape):
		return Figures.on_strokes(shape, along)
	var turn: float = along * TAU
	match shape:
		Id.HEART:
			var x: float = 16.0 * pow(sin(turn), 3.0)
			var up: float = (
				13.0 * cos(turn) - 5.0 * cos(2.0 * turn) - 2.0 * cos(3.0 * turn) - cos(4.0 * turn)
			)
			return Vector2(x, -up - 2.5) / 17.0
		Id.STAR:
			var corner: float = along * 10.0
			var index: int = int(corner)
			return _star_corner(index).lerp(_star_corner(index + 1), corner - float(index))
		Id.SPIRAL:
			var way: float = sqrt(along)
			return Vector2.from_angle(way * TAU * 2.0) * way
	return Vector2(sin(turn), -cos(turn))


## A line may have more stars at one end than at the other. That moves the mean but not the figure,
## so a doubtful one is laid edge to edge on its model as well. is_open: it is no ring either, which
## with one star in the middle would be a clock at once.
static func _drawn_like(picture: PackedVector2Array, shape: Id, is_open: bool) -> float:
	var result: float = likeness(picture, outline(shape))
	if not is_open or result < DOUBTFUL or result >= READ:
		return result
	return maxf(result, likeness(framed(picture), framed(outline(shape))))


## 1 when every point lies on the figure and the figure is covered, 0 when lost.
static func likeness(points: PackedVector2Array, figure: PackedVector2Array) -> float:
	var off: float = _mean_nearest(points, figure)
	var gaps: float = _mean_nearest(figure, points)
	return clampf(1.0 - maxf(off, gaps * 0.8) / TOLERANCE, 0.0, 1.0)


## Centred with a mean distance of 1 from the middle.
static func normalised(points: PackedVector2Array) -> PackedVector2Array:
	var middle: Vector2 = Vector2.ZERO
	for point: Vector2 in points:
		middle += point
	middle /= float(points.size())
	var size: float = 0.0
	for point: Vector2 in points:
		size += point.distance_to(middle)
	size = maxf(size / float(points.size()), 0.0001)
	var result: PackedVector2Array = PackedVector2Array()
	for point: Vector2 in points:
		result.append((point - middle) / size)
	return result


## The same picture with the middle and the size of the frame round it.
static func framed(points: PackedVector2Array) -> PackedVector2Array:
	var box: Rect2 = Rect2(points[0], Vector2.ZERO)
	for point: Vector2 in points:
		box = box.expand(point)
	var size: float = maxf(box.size.length() * FRAME, 0.0001)
	var result: PackedVector2Array = PackedVector2Array()
	for point: Vector2 in points:
		result.append((point - box.get_center()) / size)
	return result


## 1 when the picture is the same after a mirror or a half turn.
static func symmetry(points: PackedVector3Array) -> float:
	if points.size() < 3:
		return 0.0
	var picture: PackedVector2Array = PackedVector2Array()
	for point: Vector3 in _thinned(points):
		picture.append(Vector2(point.x, point.z))
	picture = normalised(picture)
	var mirrored: PackedVector2Array = PackedVector2Array()
	var turned: PackedVector2Array = PackedVector2Array()
	for point: Vector2 in picture:
		mirrored.append(Vector2(-point.x, point.y))
		turned.append(-point)
	var off: float = minf(_mean_nearest(mirrored, picture), _mean_nearest(turned, picture))
	return clampf(1.0 - off / 0.42, 0.0, 1.0)


static func _star_corner(index: int) -> Vector2:
	var radius: float = 1.0 if index % 2 == 0 else 0.42
	return Vector2.from_angle(-PI * 0.5 + float(index) * PI / 5.0) * radius


static func _thinned(points: PackedVector3Array) -> PackedVector3Array:
	if points.size() <= MOST_SAMPLES:
		return points
	var result: PackedVector3Array = PackedVector3Array()
	var step: float = float(points.size()) / float(MOST_SAMPLES)
	for index: int in MOST_SAMPLES:
		result.append(points[int(float(index) * step)])
	return result


## As large as the unit ball, with the middle where it was.
static func _scaled(points: PackedVector3Array) -> PackedVector3Array:
	var size: float = 0.0001
	for point: Vector3 in points:
		size = maxf(size, point.length())
	var result: PackedVector3Array = PackedVector3Array()
	for point: Vector3 in points:
		result.append(point / size)
	return result


## Share of directions that hold a star.
static func _coverage(points: PackedVector3Array, nearest: float, farthest: float) -> float:
	var ways: int = 26
	var filled: int = 0
	for index: int in ways:
		var height: float = 1.0 - (float(index) + 0.5) * 2.0 / float(ways)
		var turn: float = float(index) * 2.399963
		var flat: float = sqrt(1.0 - height * height)
		var way: Vector3 = Vector3(cos(turn) * flat, height, sin(turn) * flat)
		for point: Vector3 in points:
			var away: float = point.length()
			if away >= nearest and away <= farthest and point.dot(way) > 0.78 * away:
				filled += 1
				break
	return float(filled) / float(ways)


## Round on every side and not hollow in the picture: a ring laid in the bowl becomes two
## rings one behind the other, and from the shore those are one ring.
static func _ball(points: PackedVector3Array) -> float:
	var inside: int = 0
	for point: Vector3 in points:
		if Vector2(point.x, point.z).length() < MIDDLE:
			inside += 1
	var share: float = float(inside) / float(points.size())
	var filled: float = (share - MIDDLE_FEWEST) / (MIDDLE_SHARE - MIDDLE_FEWEST)
	# With a second bloom inside it is never hollow, however few stars that one has.
	filled = maxf(filled, _double(points, BOWL_GAP))
	var round_about: float = (_coverage(points, 0.45, 2.0) - 0.45) / 0.45
	var even: float = smoothstep(LEAN_ALLOWED.x, LEAN_ALLOWED.y, _lightest_side(points))
	return clampf(round_about, 0.0, 1.0) * clampf(filled, 0.0, 1.0) * even


## The emptiest side of the picture compared with the side across from it, 1 when they are alike.
static func _lightest_side(points: PackedVector3Array) -> float:
	var result: float = 1.0
	for turn: int in SIDES:
		var way: Vector2 = Vector2.from_angle(PI * float(turn) / float(SIDES))
		var here: int = 0
		var there: int = 0
		for point: Vector3 in points:
			var along: float = Vector2(point.x, point.z).dot(way)
			here += int(along > 0.0)
			there += int(along < 0.0)
		result = minf(result, float(mini(here, there)) / float(maxi(maxi(here, there), 1)))
	return result


## A bloom inside a bloom: a clear gap between an inner and an outer layer. wanted: the width from
## which something begins to be a gap, and the one at which nobody doubts it.
static func _double(points: PackedVector3Array, wanted: Vector2) -> float:
	var away: PackedFloat32Array = PackedFloat32Array()
	for point: Vector3 in points:
		away.append(point.length())
	away.sort()
	var fewest: int = maxi(points.size() / SHARE_INSIDE, FEWEST_INSIDE)
	var gap: float = 0.0
	var edge: float = 0.0
	for index: int in range(fewest - 1, away.size() - fewest):
		var step: float = away[index + 1] - away[index]
		if step > gap:
			gap = step
			edge = (away[index + 1] + away[index]) * 0.5
	if gap < wanted.x or edge < 0.2:
		return 0.0
	return (
		clampf(gap / wanted.y, 0.0, 1.0)
		* clampf((_surrounded(points, edge) - 0.5) / 0.35, 0.0, 1.0)
	)


## Share of the slices around the middle that hold a star farther out than edge. The bottom of
## the bowl points away from the shore: nobody misses a star there.
static func _surrounded(points: PackedVector3Array, edge: float) -> float:
	var held: PackedByteArray = PackedByteArray()
	held.resize(SLICES)
	for point: Vector3 in points:
		if point.length() > edge:
			var turn: float = fposmod(Vector2(point.x, point.z).angle(), TAU) / TAU
			held[mini(int(turn * float(SLICES)), SLICES - 1)] = 1
	return float(held.count(1)) / float(SLICES)


## Stars on a plate and no body. Loose paper throws them a little to the front and back.
static func _is_flat(lines: PackedVector3Array) -> bool:
	var deep: float = 0.0
	var wide: float = 0.0
	for point: Vector3 in lines:
		deep += absf(point.y)
		wide += Vector2(point.x, point.z).length()
	return deep < FLAT_BELOW * wide


static func _best_turned(
	picture: PackedVector2Array, figure: PackedVector2Array, steps: int, span: float
) -> float:
	var highest: float = 0.0
	for step: int in steps:
		var turn: Transform2D = Transform2D(span * float(step) / float(steps), Vector2.ZERO)
		highest = maxf(highest, likeness(picture, turn * figure))
	return highest


static func _mean_nearest(from: PackedVector2Array, to: PackedVector2Array) -> float:
	var total: float = 0.0
	for point: Vector2 in from:
		var nearest: float = INF
		for other: Vector2 in to:
			nearest = minf(nearest, point.distance_squared_to(other))
		total += sqrt(nearest)
	return total / float(maxi(from.size(), 1))
