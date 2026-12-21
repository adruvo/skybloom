class_name StarKind
extends RefCounted
## One kind of star packed into an int: family, colour, and the colours it changes to.
## Packed so a shell with a thousand stars stays one PackedInt32Array in memory and saves.

const SAME: int = 15


static func pack(family: int, colour: int, second: int = SAME, third: int = SAME) -> int:
	return family | (colour << 5) | (second << 9) | (third << 13)


static func family(kind: int) -> int:
	return kind & 31


static func colour(kind: int) -> int:
	return (kind >> 5) & 15


## Colour in the second stage. The first colour when the star does not change.
static func second(kind: int) -> int:
	var id: int = (kind >> 9) & 15
	return colour(kind) if id == SAME else id


## Colour in the last stage. The second colour when there are only two stages.
static func third(kind: int) -> int:
	var id: int = (kind >> 13) & 15
	return second(kind) if id == SAME else id


static func is_valid(kind: int) -> bool:
	return (
		family(kind) < StarFamilies.PLAYABLE
		and colour(kind) < StarColours.COUNT
		and second(kind) < StarColours.COUNT
		and third(kind) < StarColours.COUNT
	)
