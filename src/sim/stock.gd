class_name Stock
extends RefCounted
## Stars and casings on the shelf.

var stars: Dictionary[int, int] = {}
var casings: Dictionary[int, int] = {}


func star_count(kind: int) -> int:
	return stars.get(kind, 0)


func casing_count(casing: int) -> int:
	return casings.get(casing, 0)


## How many sizes there are to pick from.
func casings_to_choose() -> int:
	var result: int = 0
	for casing: int in Casings.COUNT:
		result += int(casing_count(casing) > 0)
	return result


func add_stars(kind: int, count: int) -> void:
	stars[kind] = star_count(kind) + count


func add_casings(casing: int, count: int) -> void:
	casings[casing] = casing_count(casing) + count


## Tops the free basics up to their level. Bought stock above it stays.
func refill() -> void:
	for kind: int in Catalogue.FREE_KINDS:
		stars[kind] = maxi(star_count(kind), Catalogue.FREE_STARS)
	casings[Casings.Id.THREE] = maxi(casing_count(Casings.Id.THREE), Catalogue.FREE_CASINGS)


func covers(design: ShellDesign) -> bool:
	if casing_count(design.casing) < 1:
		return false
	var used: Dictionary[int, int] = design.used()
	for kind: int in used:
		if star_count(kind) < used[kind]:
			return false
	return true


## The shell leaves the workshop.
func take(design: ShellDesign) -> void:
	casings[design.casing] = maxi(casing_count(design.casing) - 1, 0)
	var used: Dictionary[int, int] = design.used()
	for kind: int in used:
		stars[kind] = maxi(star_count(kind) - used[kind], 0)


func to_dict() -> Dictionary:
	return {"stars": _pairs(stars), "casings": _pairs(casings)}


static func from_dict(data: Dictionary) -> Stock:
	var result: Stock = Stock.new()
	_read(Fields.list(data, "stars"), result.stars)
	_read(Fields.list(data, "casings"), result.casings)
	return result


## JSON has no whole number keys, so counts are stored as a flat list of pairs.
static func _pairs(counts: Dictionary[int, int]) -> Array:
	var result: Array = []
	for id: int in counts:
		result.append_array([id, counts[id]])
	return result


static func _read(pairs: Array, into: Dictionary[int, int]) -> void:
	for index: int in range(0, pairs.size() - 1, 2):
		into[Fields.to_int(pairs[index])] = maxi(Fields.to_int(pairs[index + 1]), 0)
