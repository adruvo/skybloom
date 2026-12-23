class_name BloomSpiral
extends RefCounted
## Tells a line that goes round and outwards from rings that only lie in each other. A likeness of
## places cannot: two rings are never far from the turns of a spiral.

## Turns of the line from the middle to its end that still look like a spiral to people.
const TURNS: PackedFloat32Array = [1.5, 1.75, 2.0, 2.25, 2.5, 3.0]
## How well the stars keep to the line: nothing to see, and clear.
const KEEPS: Vector2 = Vector2(0.35, 0.75)
## Pieces of the way out and of the way round. Every one needs its stars.
const PIECES: int = 8
const DIRECTIONS: int = 12
const ROUND: Vector2 = Vector2(0.65, 0.85)


## places: seen from the middle of the bloom.
static func fit(places: PackedVector2Array) -> float:
	var edge: float = 0.0
	for place: Vector2 in places:
		edge = maxf(edge, place.length())
	if edge < 0.0001:
		return 0.0
	var clearest: float = 0.0
	for turns: float in TURNS:
		for way: float in [-1.0, 1.0]:
			clearest = maxf(clearest, _kept(places, turns * way * TAU / edge))
	return smoothstep(KEEPS.x, KEEPS.y, clearest) * _reached(places, edge) * _round(places)


## 1 when every star is turned as far as it is away from the middle.
static func _kept(places: PackedVector2Array, twist: float) -> float:
	var sum: Vector2 = Vector2.ZERO
	for place: Vector2 in places:
		sum += Vector2.from_angle(place.angle() - place.length() * twist)
	return sum.length() / float(places.size())


## Share of the way from the middle to the edge that holds stars.
static func _reached(places: PackedVector2Array, edge: float) -> float:
	var held: PackedByteArray = PackedByteArray()
	held.resize(PIECES)
	for place: Vector2 in places:
		held[mini(int(place.length() / edge * float(PIECES)), PIECES - 1)] = 1
	return clampf(float(held.count(1)) / float(PIECES - 2), 0.0, 1.0)


## Share of the directions that hold stars. One side of a spiral is only some arcs.
static func _round(places: PackedVector2Array) -> float:
	var held: PackedByteArray = PackedByteArray()
	held.resize(DIRECTIONS)
	for place: Vector2 in places:
		held[posmod(floori(place.angle() / TAU * float(DIRECTIONS)), DIRECTIONS)] = 1
	return smoothstep(ROUND.x, ROUND.y, float(held.count(1)) / float(DIRECTIONS))
