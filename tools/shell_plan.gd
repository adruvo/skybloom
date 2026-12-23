class_name ShellPlan
extends RefCounted
## One way to pack a shell, as the solver thinks of it. kind goes on the first layer, inner on a
## second one.

const NOTHING: int = -1
## Order of the search. The casing comes last: a bigger one costs more.
const FIELDS: Array[StringName] = [
	&"tool",
	&"layer",
	&"kind",
	&"inner",
	&"inner_layer",
	&"mixed",
	&"charge",
	&"fuse",
	&"turned",
	&"count",
	&"petals",
	&"figure",
	&"halved",
	&"emptied",
	&"scattered",
	&"balls",
	&"rack",
	&"casing",
]

var casing: int = Casings.Id.FOUR
var tool: Catalogue.Tool = Catalogue.Tool.POUR
var layer: BenchGeometry.Layer = BenchGeometry.Layer.OUTER
var kind: int = NOTHING
var inner: int = NOTHING
var inner_layer: BenchGeometry.Layer = BenchGeometry.Layer.CORE
## Both kinds share the first layer in slices, like a cake.
var mixed: bool = false
var charge: float = 0.45
var fuse: float = ShellDesign.FUSE_AT_TOP
## Turn the plate over so the figure reads from the ferry.
var turned: bool = false
## Exactly so many stars in a circle on the plate. 0: as many as fit.
var count: int = 0
## So many rays from the middle. 0: none.
var petals: int = 0
## A figure drawn with the free hand, star by star.
var figure: BloomShape.Id = BloomShape.Id.FREE
## kind on the left of the bowl, inner on the right.
var halved: bool = false
## Everything that is in the tin.
var emptied: bool = false
## So many stars laid one by one, evenly over the whole bowl: a few that have to look like many.
var scattered: int = 0
## Small shells inside, and which one of the rack.
var balls: int = 0
var rack: ShellDesign


func with(field: StringName, value: Variant) -> ShellPlan:
	var result: ShellPlan = ShellPlan.new()
	for own: StringName in FIELDS:
		result.set(own, get(own))
	result.set(field, value)
	return result


func to_dict() -> Dictionary:
	var plain: ShellPlan = ShellPlan.new()
	var result: Dictionary = {}
	for own: StringName in FIELDS:
		if own != &"rack" and get(own) != plain.get(own):
			result[String(own)] = get(own)
	if rack != null:
		result["rack"] = rack.to_dict()
	return result


static func from_dict(data: Dictionary) -> ShellPlan:
	var result: ShellPlan = ShellPlan.new()
	for own: StringName in FIELDS:
		if not data.has(String(own)):
			continue
		if own == &"rack":
			result.rack = ShellDesign.from_dict(Fields.table(data, "rack"))
		else:
			result.set(own, type_convert(data[String(own)], typeof(result.get(own))))
	return result
