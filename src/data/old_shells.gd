class_name OldShells
extends RefCounted
## What customers bring to the bench: shells with gaps, tins of stars, and the shells on
## their photographs.


static func star(family: int, colour: int, second: int = StarKind.SAME) -> int:
	return StarKind.pack(family, colour, second)


## One casing and so many stars of each kind.
static func tin(casing: int, stars: Dictionary[int, int]) -> Stock:
	var result: Stock = Stock.new()
	result.add_casings(casing, 1)
	for kind: int in stars:
		result.add_stars(kind, stars[kind])
	return result


## An amber ball of Ilse's. One side fell out when the shelf came down.
static func torn_loaf() -> ShellDesign:
	var amber: int = star(StarFamilies.Id.PEONY, StarColours.Id.AMBER)
	return _torn(ShellDesign.ball(Casings.Id.FOUR, amber, 84), 0.05)


## Packed twelve years ago and never fired. The mice left the far half.
static func last_willow() -> ShellDesign:
	var gold: int = star(StarFamilies.Id.WILLOW, StarColours.Id.GOLD)
	return _torn(ShellDesign.ball(Casings.Id.FOUR, gold, 84), -0.05)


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


## Everything beyond a line across the bowl is gone, and wraps and charge with it.
static func _torn(shell: ShellDesign, line: float) -> ShellDesign:
	var result: ShellDesign = ShellDesign.new()
	result.casing = shell.casing
	for index: int in shell.lower.size():
		if shell.lower[index].x > line:
			result.lower.append(ShellDesign.on_grain(shell.lower[index]))
			result.lower_kinds.append(shell.lower_kinds[index])
	return result
