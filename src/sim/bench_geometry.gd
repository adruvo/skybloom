class_name BenchGeometry
extends RefCounted
## Where stars can lie in the open half: three bowls and the flat paper plate on the rim.

enum Layer { OUTER, MIDDLE, CORE, PLATE }

const LAYERS: int = 4
const LAYER_KEYS: PackedStringArray = ["LAYER_OUTER", "LAYER_MIDDLE", "LAYER_CORE", "LAYER_PLATE"]
const RADIUS: PackedFloat32Array = [0.92, 0.6, 0.3, 0.92]
## Spacing between stars compared with the outer bowl.
const SPACING: PackedFloat32Array = [1.0, 0.85, 0.7, 0.52]
const GOLDEN: float = 2.399963
## Gaps between the star in the tip of a mould arm and the next ones.
const TIP_ROOM: float = 1.65
const HALF_STEPS: int = 2000

## Places by tool, casing and layer.
static var _known: Dictionary[Vector3i, PackedVector3Array] = {}


## Moulds always lie on the paper plate.
static func layer_for(tool: Catalogue.Tool, layer: Layer) -> Layer:
	return Layer.PLATE if Catalogue.MOULDS.has(tool) or tool == Catalogue.Tool.SHELL else layer


## The place on a layer under a point of the opening (x right, z toward the player).
static func on_layer(layer: Layer, point: Vector2) -> Vector3:
	var radius: float = RADIUS[layer]
	var held: Vector2 = point.limit_length(radius)
	if layer == Layer.PLATE:
		return Vector3(held.x, 0.0, held.y)
	return Vector3(held.x, -sqrt(maxf(radius * radius - held.length_squared(), 0.0)), held.y)


## The layer a place in the open half belongs to.
static func layer_of(place: Vector3) -> Layer:
	if absf(place.y) < 0.001:
		return Layer.PLATE
	var away: float = place.length()
	if away > 0.76:
		return Layer.OUTER
	return Layer.MIDDLE if away > 0.45 else Layer.CORE


## Smallest distance between two stars of a casing on a layer.
static func spacing(casing: int, layer: Layer) -> float:
	var half: float = float(Casings.capacity(casing)) * 0.5
	return 0.83 * sqrt(7.2 / half) * SPACING[layer]


## Fixed places a tool snaps to. The free hand has none. radius: of the ring being laid.
## The hand asks for the same places many times a second, so they are worked out once.
static func slots(
	tool: Catalogue.Tool, casing: int, layer: Layer, radius: float
) -> PackedVector3Array:
	if tool == Catalogue.Tool.RING:
		return _ring(casing, layer, radius)
	var asked: Vector3i = Vector3i(tool, casing, layer)
	if not _known.has(asked):
		_known[asked] = _places(tool, casing, layer)
	return _known[asked]


static func _places(tool: Catalogue.Tool, casing: int, layer: Layer) -> PackedVector3Array:
	match tool:
		Catalogue.Tool.POUR, Catalogue.Tool.PAIR:
			return _filled(casing, layer)
		Catalogue.Tool.HEART:
			return _heart(casing)
		Catalogue.Tool.STAR:
			return _star(casing)
	if Catalogue.MOULDS.has(tool):
		return _line(casing, Catalogue.MOULDS[tool] as BloomShape.Id)
	return PackedVector3Array()


## Turns a point around the middle for n-fold symmetry.
static func turned(point: Vector3, step: int, folds: int) -> Vector3:
	return point.rotated(Vector3.UP, TAU * float(step) / float(folds))


static func _ring(casing: int, layer: Layer, radius: float) -> PackedVector3Array:
	var result: PackedVector3Array = PackedVector3Array()
	var held: float = clampf(radius, 0.12, RADIUS[layer])
	var count: int = maxi(int(TAU * held / (spacing(casing, layer) * 1.02)), 3)
	for index: int in count:
		var turn: float = TAU * float(index) / float(count)
		result.append(on_layer(layer, Vector2.from_angle(turn) * held))
	return result


static func _filled(casing: int, layer: Layer) -> PackedVector3Array:
	var result: PackedVector3Array = PackedVector3Array()
	var radius: float = RADIUS[layer]
	var gap: float = spacing(casing, layer) * 1.08
	if layer == Layer.PLATE:
		var places: int = int(PI * radius * radius / (gap * gap * 0.95))
		for index: int in places:
			var away: float = radius * sqrt((float(index) + 0.5) / float(places))
			var place: Vector2 = Vector2.from_angle(float(index) * GOLDEN) * away
			result.append(Vector3(place.x, 0.0, place.y))
		return result
	var count: int = maxi(int(TAU * radius * radius / (gap * gap * 0.95)), 4)
	for index: int in count:
		var deep: float = (float(index) + 0.5) / float(count)
		var flat: Vector2 = Vector2.from_angle(float(index) * GOLDEN) * sqrt(1.0 - deep * deep)
		result.append(Vector3(flat.x, -deep, flat.y) * radius)
	return result


## One star in the notch, one in the tip and both sides alike. Near those two places the
## sides run close together, so their stars start where there is room for two.
static func _heart(casing: int) -> PackedVector3Array:
	var gap: float = spacing(casing, Layer.PLATE) * 1.05
	var side: PackedVector3Array = PackedVector3Array()
	var runs: PackedFloat32Array = PackedFloat32Array()
	for step: int in HALF_STEPS + 1:
		var place: Vector3 = _on_figure(BloomShape.Id.HEART, 0.5 * float(step) / HALF_STEPS)
		if place.x < gap * 0.5:
			continue
		runs.append(0.0 if side.is_empty() else runs[-1] + place.distance_to(side[-1]))
		side.append(place)
	var between: int = maxi(int(runs[-1] / gap), 1)
	var result: PackedVector3Array = [
		_on_figure(BloomShape.Id.HEART, 0.0), _on_figure(BloomShape.Id.HEART, 0.5)
	]
	for index: int in between + 1:
		var wanted: float = runs[-1] * float(index) / float(between)
		var place: Vector3 = side[mini(runs.bsearch(wanted), side.size() - 1)]
		result.append(place)
		result.append(Vector3(-place.x, 0.0, place.z))
	return result


## A star in every corner. The arms are narrow at the tip, so the next two keep away from it.
static func _star(casing: int) -> PackedVector3Array:
	var gap: float = spacing(casing, Layer.PLATE) * 1.05
	var result: PackedVector3Array = PackedVector3Array()
	for arm: int in 5:
		var tip: Vector3 = _on_figure(BloomShape.Id.STAR, float(arm) * 0.2)
		var inner: Vector3 = _on_figure(BloomShape.Id.STAR, float(arm) * 0.2 + 0.1)
		var next: Vector3 = _on_figure(BloomShape.Id.STAR, fposmod(float(arm) * 0.2 + 0.2, 1.0))
		var first: float = TIP_ROOM * gap / tip.distance_to(inner)
		var between: int = maxi(int((1.0 - first) * tip.distance_to(inner) / gap), 1)
		result.append(tip)
		result.append(inner)
		for step: int in between:
			var share: float = lerpf(first, 1.0, float(step) / float(between))
			result.append(tip.lerp(inner, share))
			result.append(next.lerp(inner, share))
	return result


## Stars at even steps along a drawn line. Where lines meet, the later star gives way.
static func _line(casing: int, shape: BloomShape.Id) -> PackedVector3Array:
	var gap: float = spacing(casing, Layer.PLATE) * 1.05
	var result: PackedVector3Array = PackedVector3Array()
	for step: int in HALF_STEPS + 1:
		var place: Vector3 = _on_figure(shape, float(step) / HALF_STEPS)
		var is_clear: bool = true
		for other: Vector3 in result:
			if other.distance_to(place) < gap:
				is_clear = false
				break
		if is_clear:
			result.append(place)
	return result


static func _on_figure(shape: BloomShape.Id, along: float) -> Vector3:
	var place: Vector2 = BloomShape.figure_point(shape, along) * RADIUS[Layer.PLATE]
	return Vector3(place.x, 0.0, place.y)
