class_name Shows
extends RefCounted
## The show nights: how long, how big, from where, and whether the story can do without.

enum Place { PIER, BEACH, BOAT, MOLE, CASTLE, HILL }

const TABLE: Dictionary[String, Dictionary] = {
	"FIRST_LIGHT":
	{
		"place": Place.PIER,
		"seconds": 60.0,
		"mortars": 3,
		"cues": 44,
		"shells": 120,
		"pay": 180,
		"optional": false,
		"loudest": 1.0
	},
	"THE_WALL":
	{
		"place": Place.PIER,
		"seconds": 60.0,
		"mortars": 3,
		"cues": 44,
		"shells": 120,
		"pay": 190,
		"optional": true,
		"loudest": 1.0
	},
	"BOATS_COME_IN":
	{
		"place": Place.BEACH,
		"seconds": 75.0,
		"mortars": 4,
		"cues": 56,
		"shells": 150,
		"pay": 270,
		"optional": false,
		"loudest": 1.0
	},
	"WINTER_FAIR":
	{
		"place": Place.PIER,
		"seconds": 60.0,
		"mortars": 4,
		"cues": 48,
		"shells": 130,
		"pay": 240,
		"optional": true,
		"loudest": 1.0
	},
	"QUIETER":
	{
		"place": Place.BEACH,
		"seconds": 60.0,
		"mortars": 4,
		"cues": 48,
		"shells": 130,
		"pay": 260,
		"optional": true,
		"loudest": 0.42
	},
	"LONGEST_NIGHT":
	{
		"place": Place.BOAT,
		"seconds": 90.0,
		"mortars": 5,
		"cues": 66,
		"shells": 180,
		"pay": 380,
		"optional": false,
		"loudest": 1.0
	},
}


static func programme(id: String) -> ShowProgramme:
	var row: Dictionary = TABLE[id]
	var seconds: float = row["seconds"]
	var mortars: int = row["mortars"]
	var cues: int = row["cues"]
	var shells: int = row["shells"]
	return ShowProgramme.new(seconds, mortars, cues, shells)


static func place(id: String) -> Place:
	return TABLE[id]["place"]


static func pay(id: String) -> int:
	return TABLE[id]["pay"]


static func is_optional(id: String) -> bool:
	return TABLE[id]["optional"]


## Louder shells stay in the box on this night. 1 lets everything pass.
static func loudest(id: String) -> float:
	return TABLE[id]["loudest"]


static func text_key(id: String, part: String) -> String:
	return "SHOW_%s_%s" % [id, part]
