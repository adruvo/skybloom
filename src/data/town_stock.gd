class_name TownStock
extends RefCounted
## Small, plain shells the town keeps in a dry shed for every show. Nobody judges them; they
## fill the sky between the shells that were made for somebody.

const TABLE: Array[Dictionary] = [
	{
		"id": "TOWN_RED",
		"family": StarFamilies.Id.PEONY,
		"colour": StarColours.Id.RED,
		"stars": 34,
		"charge": 0.55
	},
	{
		"id": "TOWN_SILVER",
		"family": StarFamilies.Id.CHRYSANTHEMUM,
		"colour": StarColours.Id.SILVER,
		"stars": 30,
		"charge": 0.75
	},
	{
		"id": "TOWN_GOLD",
		"family": StarFamilies.Id.GLITTER,
		"colour": StarColours.Id.GOLD,
		"stars": 32,
		"charge": 0.4
	},
	{
		"id": "TOWN_TEAL",
		"family": StarFamilies.Id.PEONY,
		"colour": StarColours.Id.TEAL,
		"stars": 34,
		"charge": 0.6
	},
	{
		"id": "TOWN_VIOLET",
		"family": StarFamilies.Id.CHRYSANTHEMUM,
		"colour": StarColours.Id.VIOLET,
		"stars": 30,
		"charge": 0.65
	},
]


static func ids() -> PackedStringArray:
	var result: PackedStringArray = PackedStringArray()
	for row: Dictionary in TABLE:
		result.append(str(row["id"]))
	return result


## The shell of this id, null for any other word.
static func find(id: String) -> Recipe:
	for recipe: Recipe in recipes():
		if recipe.wish_id == id:
			return recipe
	return null


static func recipes() -> Array[Recipe]:
	var result: Array[Recipe] = []
	for row: Dictionary in TABLE:
		var id: String = row["id"]
		var family: int = row["family"]
		var colour: int = row["colour"]
		var stars: int = row["stars"]
		var charge: float = row["charge"]
		var design: ShellDesign = ShellDesign.ball(
			Casings.Id.THREE, StarKind.pack(family, colour), stars
		)
		design.charge = charge
		result.append(Recipe.new(id, design, 0.0))
	return result
