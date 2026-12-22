class_name Pellets
extends RefCounted
## What an unlit star looks like. A family has its own form, as in a real workshop: cut cubes,
## rolled balls, pressed barrels. So the hand can tell them apart without any colour.

enum Form { CUBE, BALL, LUMP, BARREL, ROD, CHIP, CROSS, GRAINS, TUBE }

const COUNT: int = 9
## Parts of the workshop model.
const PARTS: PackedStringArray = [
	"PelletCube",
	"PelletBall",
	"PelletLump",
	"PelletBarrel",
	"PelletRod",
	"PelletChip",
	"PelletCross",
	"PelletGrains",
	"PelletTube",
]
## The painted seal on a label: a flat disc with the colour and its mark.
const SEAL: String = "PelletSeal"
## Order as in StarFamilies.Id.
const FORMS: PackedInt32Array = [
	Form.CUBE,
	Form.BALL,
	Form.ROD,
	Form.LUMP,
	Form.GRAINS,
	Form.BARREL,
	Form.BARREL,
	Form.BALL,
	Form.CHIP,
	Form.CHIP,
	Form.CROSS,
	Form.TUBE,
	Form.ROD,
	Form.LUMP,
]
## Compared with the room a star has in the bowl.
const SIZES: PackedFloat32Array = [
	0.74, 0.72, 0.84, 0.7, 0.76, 0.68, 0.94, 0.78, 0.74, 0.86, 0.84, 0.8, 0.68, 0.64
]
## How much metal powder glints in it.
const GLINTS: PackedFloat32Array = [
	0.15, 0.25, 0.1, 1.0, 0.5, 0.7, 0.3, 0.2, 0.0, 0.3, 0.6, 0.5, 0.35, 0.05
]


static func form(kind: int) -> Form:
	return FORMS[StarKind.family(kind)] as Form


static func size(kind: int) -> float:
	return SIZES[StarKind.family(kind)]


static func glint(kind: int) -> float:
	return GLINTS[StarKind.family(kind)]
