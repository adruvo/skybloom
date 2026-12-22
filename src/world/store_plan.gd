class_name StorePlan
extends RefCounted
## Where things stand along the wall of the store. Jars are sorted by family like in any good
## shop: every family starts a new column of three, with its name painted on the beam above.
## On the low board lie casings, then what is bought once.

## Goods stand between 0 and here.
const WIDE: float = 7.827
const ROWS: int = 3
## Boards for jars from top to bottom, then the low one.
const LEVELS: PackedFloat32Array = [1.898, 1.578, 1.258]
const LOW_LEVEL: float = 0.878
const FRONT: float = -0.86
## The uprights of the shelves cut them into bays, so nothing stands behind a post.
const BAYS: int = 10
const BAY: float = 0.8067
const FIRST_POST: float = -0.12
const JARS: PackedFloat32Array = [0.153, 0.403, 0.653]
const LOW: PackedFloat32Array = [0.22, 0.585]
const SIGN_GAP: float = 0.05
const BEAM: Vector2 = Vector2(2.355, -0.632)

## Kinds in the order in which they stand.
var kinds: Array[int] = []
## Cell of every kind: three to a column, from the left.
var cells: Array[int] = []
## First column of every family.
var families: Dictionary[int, int] = {}


func _init(sold: Array[int]) -> void:
	for family: int in StarFamilies.PLAYABLE:
		for kind: int in sold:
			if StarKind.family(kind) != family:
				continue
			if not families.has(family):
				families[family] = 0 if cells.is_empty() else cells[-1] / ROWS + 1
				cells.append(families[family] * ROWS)
			else:
				cells.append(cells[-1] + 1)
			kinds.append(kind)


static func jar_at(cell: int) -> Vector3:
	return Vector3(_along(cell / ROWS, JARS), LEVELS[cell % ROWS], FRONT)


static func low_at(place: int) -> Vector3:
	return Vector3(_along(place, LOW), LOW_LEVEL, FRONT)


static func sign_at(column: int) -> Vector3:
	return Vector3(_along(column, JARS) - 0.09, BEAM.x, BEAM.y)


## How long the name of a family may be before it runs into the next one.
func sign_room(family: int) -> float:
	var from: int = families[family]
	var next: int = from + JARS.size()
	for column: int in families.values():
		if column > from:
			next = mini(next, column)
	return _along(next, JARS) - _along(from, JARS) - SIGN_GAP


static func _along(column: int, places: PackedFloat32Array) -> float:
	var bay: int = column / places.size()
	return FIRST_POST + float(bay) * BAY + places[column % places.size()]


## The jar to the left (-1) or right (1): in the next column, as close to the same board as
## there is one. The same jar at the end of the wall.
func beside(index: int, way: int) -> int:
	var best: int = index
	var closest: int = 100
	for other: int in cells.size():
		if cells[other] / ROWS == cells[index] / ROWS + way:
			var off: int = absi(cells[other] % ROWS - cells[index] % ROWS)
			if off < closest:
				closest = off
				best = other
	return best


## The jar above (-1) or below (1) in the same column, or -1.
func over(index: int, way: int) -> int:
	var other: int = index + way
	if other < 0 or other >= cells.size() or cells[other] / ROWS != cells[index] / ROWS:
		return -1
	return other


## The lowest jar of the column that stands most directly above a place on the low board.
func above(place: int) -> int:
	var best: int = 0
	for index: int in cells.size():
		if over(index, 1) == -1 and _gap(index, place) < _gap(best, place) - 0.001:
			best = index
	return best


## The place on the low board most directly below a jar.
func below(index: int, places: int) -> int:
	var best: int = 0
	for place: int in places:
		if _gap(index, place) < _gap(index, best):
			best = place
	return best


func _gap(index: int, place: int) -> float:
	return absf(jar_at(cells[index]).x - low_at(place).x)
