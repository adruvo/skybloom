class_name OldShells
extends RefCounted
## What customers bring to the bench: shells with gaps, tins of stars, and the shells on
## their photographs.

## Middles of the holes the mouse has left, and how wide they are.
const MOUSE_HOLES: PackedVector2Array = [
	Vector2(0.42, -0.3), Vector2(-0.5, 0.12), Vector2(0.12, 0.52), Vector2(-0.18, -0.66)
]
const MOUSE: float = 0.3
const CHAIRS_SET: int = 35


static func star(family: int, colour: int, second: int = StarKind.SAME) -> int:
	return StarKind.pack(family, colour, second)


## One casing and so many stars of each kind.
static func tin(casing: int, stars: Dictionary[int, int]) -> Stock:
	var result: Stock = Stock.new()
	result.add_casings(casing, 1)
	for kind: int in stars:
		result.add_stars(kind, stars[kind])
	return result


## An amber ball of Ilse's. It lay behind the oven, and a mouse has been through it: round holes,
## all over.
static func eaten_loaf() -> ShellDesign:
	var amber: int = star(StarFamilies.Id.PEONY, StarColours.Id.AMBER)
	var whole: ShellDesign = _full(Casings.Id.FOUR, amber)
	var result: ShellDesign = ShellDesign.new()
	result.casing = whole.casing
	for index: int in whole.lower.size():
		var is_eaten: bool = false
		for hole: Vector2 in MOUSE_HOLES:
			var place: Vector3 = whole.lower[index]
			is_eaten = is_eaten or Vector2(place.x, place.z).distance_to(hole) < MOUSE
		if not is_eaten:
			result.lower.append(whole.lower[index])
			result.lower_kinds.append(amber)
	return result


## Packed twelve years ago and never fired. The mice had one half and left the other alone, so it is
## the second half that lies open.
static func last_willow() -> ShellDesign:
	var result: ShellDesign = _full(
		Casings.Id.FOUR, star(StarFamilies.Id.WILLOW, StarColours.Id.GOLD)
	)
	result.mirrored = false
	return result


## The first thirty-five chairs, along the edge, set out by somebody with a tape measure.
static func first_rows() -> ShellDesign:
	var amber: int = star(StarFamilies.Id.PEONY, StarColours.Id.AMBER)
	var result: ShellDesign = ShellDesign.new()
	result.casing = Casings.Id.SIX
	for index: int in CHAIRS_SET:
		var way: Vector2 = Vector2.from_angle(TAU * float(index) / float(CHAIRS_SET) - PI * 0.5)
		var at: Vector2 = way * BenchGeometry.RADIUS[BenchGeometry.Layer.PLATE]
		result.lower.append(ShellDesign.on_grain(Vector3(at.x, 0.0, at.y)))
		result.lower_kinds.append(amber)
	return result


## Five red stones of the chain of office. Marta has washed them.
static func stones_of_the_chain() -> Dictionary[int, int]:
	return {star(StarFamilies.Id.STROBE, StarColours.Id.CRIMSON): 5}


## What a ferry has on board against fog and boredom.
static func ferry_locker() -> Stock:
	return tin(
		Casings.Id.SIX,
		{
			star(StarFamilies.Id.CRACKLE, StarColours.Id.TEAL): 60,
			star(StarFamilies.Id.PEONY, StarColours.Id.BLUE): 60,
			star(StarFamilies.Id.CRACKLE, StarColours.Id.LEMON): 60,
			star(StarFamilies.Id.PEONY, StarColours.Id.WHITE): 40
		}
	)


## A ring in two colours that a man of thirty-five photographed instead of his wife.
static func photograph() -> ShellDesign:
	var result: ShellDesign = ShellDesign.new()
	result.casing = Casings.Id.FOUR
	result.charge = 0.45
	result.wraps = ShellDesign.MAX_WRAPS
	var gold: int = star(StarFamilies.Id.CHRYSANTHEMUM, StarColours.Id.GOLD)
	for slot: Vector3 in BenchGeometry.slots(
		Catalogue.Tool.RING, result.casing, BenchGeometry.Layer.PLATE, 0.9
	):
		result.lower.append(slot)
		result.lower_kinds.append(gold)
	return result


## Vane's best seller: dark at first, then everything at once.
static func city_shell() -> ShellDesign:
	var ghost: int = star(StarFamilies.Id.GHOST, StarColours.Id.WHITE)
	return ShellDesign.ball(Casings.Id.SIX, ghost, 150)


## It climbs, stops, thinks about it and opens on the way down.
static func slow_white() -> ShellDesign:
	var white: int = star(StarFamilies.Id.CHRYSANTHEMUM, StarColours.Id.WHITE)
	var result: ShellDesign = ShellDesign.ball(Casings.Id.SIX, white, 120)
	result.fuse = 0.95
	return result


## One side of a ball in silver, laid by somebody who counted under his breath.
static func apprentice_half() -> ShellDesign:
	var silver: int = star(StarFamilies.Id.CHRYSANTHEMUM, StarColours.Id.SILVER)
	return _torn(ShellDesign.ball(Casings.Id.FOUR, silver, 84), 0.0)


## Tove's own: small, quick and exact.
static func toves_shell() -> ShellDesign:
	var red: int = star(StarFamilies.Id.PEONY, StarColours.Id.RED)
	var result: ShellDesign = ShellDesign.ball(Casings.Id.THREE, red, 44)
	result.fuse = 0.4
	return result


## The first shell of Rasmus Pell. Six wraps, because he lost count.
static func first_shell() -> ShellDesign:
	var orange: int = star(StarFamilies.Id.CHRYSANTHEMUM, StarColours.Id.ORANGE)
	var result: ShellDesign = ShellDesign.ball(Casings.Id.FOUR, orange, 62)
	result.wraps = 6
	return result


## Handfuls of everything she ever scraped out of the oven.
static func bakery_drawer() -> Stock:
	return tin(
		Casings.Id.EIGHT,
		{
			star(StarFamilies.Id.PEONY, StarColours.Id.AMBER): 52,
			star(StarFamilies.Id.CHRYSANTHEMUM, StarColours.Id.ORANGE): 52,
			star(StarFamilies.Id.PEONY, StarColours.Id.ROSE): 52,
			star(StarFamilies.Id.PEONY, StarColours.Id.LEMON): 52
		}
	)


## One bowl with a star in every place, as a cup fills it.
static func _full(casing: int, kind: int) -> ShellDesign:
	var result: ShellDesign = ShellDesign.new()
	result.casing = casing
	for slot: Vector3 in BenchGeometry.slots(
		Catalogue.Tool.POUR, casing, BenchGeometry.Layer.OUTER, 0.0
	):
		result.lower.append(ShellDesign.on_grain(slot))
		result.lower_kinds.append(kind)
	return result


## Everything beyond a line across the bowl is gone, and wraps and charge with it.
static func _torn(shell: ShellDesign, line: float) -> ShellDesign:
	var result: ShellDesign = ShellDesign.new()
	result.casing = shell.casing
	for index: int in shell.lower.size():
		if shell.lower[index].x > line:
			result.lower.append(ShellDesign.on_grain(shell.lower[index]))
			result.lower_kinds.append(shell.lower_kinds[index])
	return result
