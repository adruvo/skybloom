class_name Finale
extends RefCounted
## Shells for the look lab and the bench: one full ball per star family, and the sixty shell
## finale of the performance budget in the design document.

const COLOURS: Array[int] = [0, 6, 3, 3, 2, 11, 3, 5, 8, 1, 10, 10, 10, 1]
const MIX: Array[int] = [0, 1, 0, 2, 7, 3, 1, 6, 0, 8, 4, 1, 10, 5]
const PALETTE: Array[int] = [0, 2, 3, 5, 6, 7, 8, 9, 11]
const SPAN: float = 5.0


## A full ball of one family.
static func sample(
	family: int, casing: int = Casings.Id.SIX, colour: int = -1, stars: int = 0
) -> ShellDesign:
	var design: ShellDesign = ShellDesign.new()
	design.casing = casing
	design.charge = 0.5
	design.wraps = ShellDesign.MAX_WRAPS
	var second: int = StarColours.Id.PINK if family == StarFamilies.Id.CHANGING else StarKind.SAME
	var few: bool = family in [StarFamilies.Id.COMET, StarFamilies.Id.CROSSETTE]
	var count: int = design.half_capacity()
	if stars > 0:
		count = stars
	elif few:
		count = 30
	var kind: int = StarKind.pack(family, COLOURS[family] if colour < 0 else colour, second)
	for index: int in count:
		var down: float = -(float(index) + 0.5) / float(count)
		var turn: float = float(index) * 2.399963
		var flat: float = sqrt(1.0 - down * down)
		design.lower.append(Vector3(cos(turn) * flat, down, sin(turn) * flat) * 0.94)
		design.lower_kinds.append(kind)
	return design


## Launches count twelve inch and smaller shells so all burn together, together the sixty
## thousand points of light the budget speaks of. Returns the number of laid stars.
static func launch(sky: FireworkSky, count: int) -> int:
	var total: int = 0
	sky.keep_flights = true
	for index: int in count:
		var casing: int = Casings.Id.TWELVE if index % 3 == 0 else Casings.Id.EIGHT
		var stars: int = 360 if index % 3 == 0 else 215
		var family: int = MIX[index % MIX.size()]
		var design: ShellDesign = sample(family, casing, PALETTE[index % PALETTE.size()], stars)
		design.charge = 0.15 + 0.6 * fmod(float(index) * 0.618, 1.0)
		design.fuse = 0.3 + 0.5 * fmod(float(index) * 0.382, 1.0)
		var bloom: Bloom = BloomBuilder.build(design)
		var at: float = SPAN * float(index) / float(count) + 6.0 - bloom.burst_at
		sky.launch(bloom, Bay.mortar(index % 7, 7), at)
		total += bloom.size()
	return total
