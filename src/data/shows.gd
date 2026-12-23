class_name Shows
extends RefCounted
## The show nights: how long, how big, from where, and whether the story can do without.
## loudest, softest: shells beyond that stay in the box. once: no design flies twice.
## quiet_until, quiet_from: seconds before or after which only shells without a noise may open.
## beacon: what the lighthouse does that night.

enum Place { PIER, BEACH, BOAT, MOLE, CASTLE, HILL }

## Rails on the raft, and rows on the board.
const MOST_MORTARS: int = 7

const TABLE: Dictionary[String, Dictionary] = {
	"FIRST_LIGHT":
	{
		"place": Place.PIER,
		"seconds": 60.0,
		"mortars": 3,
		"cues": 44,
		"shells": 120,
		"pay": 180,
		"optional": false
	},
	"THE_WALL":
	{
		"place": Place.PIER,
		"seconds": 60.0,
		"mortars": 3,
		"cues": 44,
		"shells": 120,
		"pay": 190,
		"optional": true
	},
	"BOATS_COME_IN":
	{
		"place": Place.BEACH,
		"seconds": 75.0,
		"mortars": 4,
		"cues": 56,
		"shells": 150,
		"pay": 270,
		"optional": false
	},
	"WINTER_FAIR":
	{
		"place": Place.PIER,
		"seconds": 60.0,
		"mortars": 4,
		"cues": 48,
		"shells": 130,
		"pay": 240,
		"optional": true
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
		"optional": false
	},
	"LAMP_NIGHT":
	{
		"place": Place.MOLE,
		"seconds": 60.0,
		"mortars": 5,
		"cues": 54,
		"shells": 150,
		"pay": 330,
		"optional": true,
		"softest": 0.42,
		"beacon": Beacon.Rule.CLEANED
	},
	"TWELVE_STROKES":
	{
		"place": Place.CASTLE,
		"seconds": 48.0,
		"mortars": 4,
		"cues": 12,
		"shells": 12,
		"pay": 340,
		"optional": true
	},
	"THE_HILL":
	{
		"place": Place.HILL,
		"seconds": 100.0,
		"mortars": 7,
		"cues": 84,
		"shells": 230,
		"pay": 620,
		"optional": false
	},
	"REGATTA":
	{
		"place": Place.BOAT,
		"seconds": 75.0,
		"mortars": 6,
		"cues": 60,
		"shells": 60,
		"pay": 390,
		"optional": true,
		"once": true
	},
	"OLD_PROGRAMME":
	{
		"place": Place.PIER,
		"seconds": 90.0,
		"mortars": 5,
		"cues": 66,
		"shells": 160,
		"pay": 430,
		"optional": true,
		"quiet_from": 60.0
	},
	"MIDSUMMER":
	{
		"place": Place.PIER,
		"seconds": 120.0,
		"mortars": 7,
		"cues": 110,
		"shells": 280,
		"pay": 1000,
		"optional": false,
		"quiet_until": 60.0,
		"beacon": Beacon.Rule.SILENT
	},
}


static func programme(id: String) -> ShowProgramme:
	var row: Dictionary = TABLE[id]
	var seconds: float = row["seconds"]
	var mortars: int = row["mortars"]
	var cues: int = row["cues"]
	var shells: int = row["shells"]
	var result: ShowProgramme = ShowProgramme.new(seconds, mortars, cues, shells)
	result.once = row.get("once", false)
	result.quiet_until = row.get("quiet_until", 0.0)
	result.quiet_from = row.get("quiet_from", INF)
	result.beacon = beacon(id)
	return result


static func place(id: String) -> Place:
	return TABLE[id]["place"]


static func beacon(id: String) -> Beacon.Rule:
	return TABLE[id].get("beacon", Beacon.Rule.LIT)


static func pay(id: String) -> int:
	return TABLE[id]["pay"]


static func is_optional(id: String) -> bool:
	return TABLE[id]["optional"]


## True when some shells have to stay in the box. Only then does every one have to be measured.
static func is_choosy(id: String) -> bool:
	return TABLE[id].has("loudest") or TABLE[id].has("softest")


## Louder shells stay in the box on this night. 1 lets everything pass.
static func loudest(id: String) -> float:
	return TABLE[id].get("loudest", 1.0)


## Quieter shells stay in the box on this night.
static func softest(id: String) -> float:
	return TABLE[id].get("softest", 0.0)


static func text_key(id: String, part: String) -> String:
	return "SHOW_%s_%s" % [id, part]
