class_name StarKind
extends RefCounted
## One kind of star packed into an int: family, colour, and the colours it changes to.
## Packed so a shell with a thousand stars stays one PackedInt32Array in memory and saves.

const SAME: int = 31
const BITS: int = 5
const MASK: int = 31


static func pack(family: int, colour: int, second: int = SAME, third: int = SAME) -> int:
	return family | (colour << BITS) | (second << 2 * BITS) | (third << 3 * BITS)


static func family(kind: int) -> int:
	return kind & MASK


static func colour(kind: int) -> int:
	return (kind >> BITS) & MASK


## Colour in the second stage. The first colour when the star does not change.
static func second(kind: int) -> int:
	var id: int = (kind >> 2 * BITS) & MASK
	return colour(kind) if id == SAME else id


## Colour in the last stage. The second colour when there are only two stages.
static func third(kind: int) -> int:
	var id: int = (kind >> 3 * BITS) & MASK
	return second(kind) if id == SAME else id


static func is_valid(kind: int) -> bool:
	return (
		family(kind) < StarFamilies.PLAYABLE
		and colour(kind) < StarColours.COUNT
		and second(kind) < StarColours.COUNT
		and third(kind) < StarColours.COUNT
	)
