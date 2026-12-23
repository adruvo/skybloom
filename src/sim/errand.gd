class_name Errand
extends RefCounted
## What a wish asks for that does not lie on the bench and that the store across the pier has
## tonight: a colour nobody has a bag of, or something that cracks. The telephone rings for it.

## Fewer stars than that do not make a colour.
const ENOUGH: int = 24
## A wish this loud is not met by powder alone in a small casing.
const LOUD: float = 0.4
const CRACKS: float = 0.3


## The kinds the store sells tonight that would help, best first. Empty when the bench has it all.
static func wanted(wish: Wish, stock: Stock, on_sale: Array[int]) -> Array[int]:
	if wish.tin != null:
		return []
	var here: Array[int] = []
	for kind: int in stock.stars:
		if stock.star_count(kind) >= ENOUGH:
			here.append(kind)
	var result: Array[int] = []
	for asked: WishTrait in wish.traits:
		for colour: int in asked.colours:
			if not here.any(_shows.bind(colour)):
				_add(result, on_sale.filter(_shows.bind(colour)))
		if asked.kind == WishTrait.Kind.LOUDNESS and asked.low >= LOUD:
			if not here.any(_cracks):
				_add(result, on_sale.filter(_cracks))
	return result


static func _shows(kind: int, colour: int) -> bool:
	return colour in [StarKind.colour(kind), StarKind.second(kind), StarKind.third(kind)]


static func _cracks(kind: int) -> bool:
	var loud: float = StarFamilies.TABLE[StarKind.family(kind)]["loud"]
	return loud >= CRACKS


static func _add(to: Array[int], more: Array[int]) -> void:
	for kind: int in more:
		if not to.has(kind):
			to.append(kind)
