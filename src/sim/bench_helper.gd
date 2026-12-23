class_name BenchHelper
extends RefCounted
## Customers who cannot keep their hands still. What they do happens on the real shell, once the
## hand of the player has let go, and one undo takes both back.

const PIM_TRIES: int = 12
## The kitten waits until there is something worth taking.
const KITTEN_WAITS: int = 7
const INES_SCOOP: float = 0.18
const INES_WAITS: float = 0.08


## After a stroke that laid so many stars or changed the charge. True when something happened.
static func act(bench: BenchState, laid: int) -> bool:
	match bench.twist.helper:
		BenchTwist.Helper.PIM when laid > 0:
			return _throw_stars(bench)
		BenchTwist.Helper.KITTEN when bench.helped == 0 and laid > 0:
			return _take_one(bench)
		BenchTwist.Helper.INES when bench.helped == 0:
			return _add_powder(bench)
	return false


## The next star out of the cup. The one with two bowls takes turns with the star of before. From a
## tin that two are laying from, Marta takes what there is most of, so the dough gets mixed.
static func kind_for(bench: BenchState, tool: Catalogue.Tool, wanted: int) -> int:
	if tool == Catalogue.Tool.PAIR and bench.other_kind >= 0:
		var is_other: bool = bench.points().size() % 2 == 1
		return bench.other_kind if is_other and bench.left_of(bench.other_kind) > 1 else wanted
	if bench.twist.helper != BenchTwist.Helper.MARTA:
		return wanted
	var used: Dictionary[int, int] = bench.design.used()
	var best: int = wanted
	var most: int = 0
	for kind: int in bench.stock.stars:
		var left: int = bench.stock.star_count(kind) - used.get(kind, 0)
		if left > most:
			most = left
			best = kind
	return best


## One star of the last kind somewhere else in the bowl.
static func _throw_stars(bench: BenchState) -> bool:
	var points: PackedVector3Array = bench.points()
	var rng: SimRng = SimRng.new(bench.design.fingerprint())
	var kind: int = bench.kinds()[-1]
	var layer: BenchGeometry.Layer = BenchGeometry.layer_of(points[-1])
	for attempt: int in PIM_TRIES:
		var away: float = sqrt(rng.next_float()) * 0.86
		var at: Vector2 = Vector2.from_angle(rng.next_float() * TAU) * away
		var place: Vector3 = BenchGeometry.on_layer(layer, at)
		if bench.half().lay(place, layer, kind, 1, bench.left_of(kind)) > 0:
			bench.helped += 1
			return true
	return false


static func _take_one(bench: BenchState) -> bool:
	if bench.design.star_count() < KITTEN_WAITS:
		return false
	bench.half().keep_first(bench.points().size() - 1)
	bench.helped = 1
	return true


static func _add_powder(bench: BenchState) -> bool:
	if bench.step != BenchState.Step.CHARGE or bench.design.charge < INES_WAITS:
		return false
	bench.design.charge = minf(bench.design.charge + INES_SCOOP, 1.0)
	bench.helped = 1
	return true
