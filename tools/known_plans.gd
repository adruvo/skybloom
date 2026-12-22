class_name KnownPlans
extends RefCounted
## The shells the solver bot has found so far, one for every wish. Searching takes minutes, trying
## one out takes a blink. tools/find_plans.gd writes the file; a plan that no longer does what its
## wish asks is searched again by whoever needs it.

const PATH: String = "res://tools/known_plans.json"

static var _known: Dictionary = {}


static func of(id: String) -> ShellPlan:
	if _known.is_empty() and FileAccess.file_exists(PATH):
		_known = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	return ShellPlan.from_dict(Fields.table(_known, id)) if _known.has(id) else null


static func write(plans: Dictionary[String, ShellPlan]) -> void:
	var lines: PackedStringArray = PackedStringArray()
	for id: String in plans:
		lines.append("\t%s: %s" % [JSON.stringify(id), JSON.stringify(plans[id].to_dict())])
	var file: FileAccess = FileAccess.open(PATH, FileAccess.WRITE)
	file.store_string("{\n%s\n}\n" % ",\n".join(lines))
