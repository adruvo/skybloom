class_name Leftovers
extends RefCounted
## What was left lying in the workshop for twelve years and goes away while the story runs: a
## poor room in the first week, a tidy one later. The names end the parts "Left_" of the model.

## Part and the last evening it is there. Evenings count from 0.
const TABLE: Array[Array] = [
	["LADDER", 3],
	["CHAIR", 5],
	["BUCKET", 7],
	["BOXES", 11],
]


## Parts that still stand about on an evening.
static func on(evening: int) -> PackedStringArray:
	var result: PackedStringArray = PackedStringArray()
	for row: Array in TABLE:
		var last: int = row[1]
		var part: String = row[0]
		if evening <= last:
			result.append(part)
	return result


static func all() -> PackedStringArray:
	return on(0)
