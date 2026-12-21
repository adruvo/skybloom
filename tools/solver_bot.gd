class_name SolverBot
extends RefCounted
## Finds a shell for a wish with the parts of its evening and packs it on a real bench,
## stroke by stroke, like a patient player. Proves that every wish can be met. It says
## nothing about fun.

const CHARGES: PackedFloat32Array = [0.15, 0.45, 0.8]
const CLEAR_ENOUGH: float = 0.97


## One way to pack a half.
class Plan:
	extends RefCounted
	var casing: int
	var tool: Catalogue.Tool
	var layer: BenchGeometry.Layer
	var kind: int
	var inner: int
	var charge: float


## The best shell found, on a bench that is ready to deliver.
static func solve(wish: Wish, evening: int) -> BenchState:
	return pack(best_plan(wish, evening))


static func best_plan(wish: Wish, evening: int) -> Plan:
	var best: Plan = null
	var highest: float = -1.0
	for plan: Plan in _plans(evening):
		var bloom: Bloom = BloomBuilder.build(pack(plan).design)
		var total: float = WishJudge.judge(wish, BloomAnalyser.measure(bloom)).total
		if total > highest:
			highest = total
			best = plan
		if highest >= CLEAR_ENOUGH:
			break
	return best


## Cost of the parts beyond the free basics.
static func price(design: ShellDesign) -> int:
	var result: int = 0
	if design.casing != Casings.Id.THREE:
		result += Casings.price(design.casing)
	var used: Dictionary[int, int] = design.used()
	for kind: int in used:
		var free: int = Catalogue.FREE_STARS if Catalogue.FREE_KINDS.has(kind) else 0
		var bags: int = ceili(float(maxi(used[kind] - free, 0)) / float(Catalogue.BAG))
		result += bags * Catalogue.bag_price(kind)
	return result


static func pack(plan: Plan) -> BenchState:
	var shelf: Stock = Stock.new()
	for kind: int in [plan.kind, plan.inner]:
		if kind >= 0:
			shelf.add_stars(kind, 2000)
	shelf.add_casings(plan.casing, 1)
	var bench: BenchState = BenchState.new(shelf)
	bench.choose_casing(plan.casing)
	bench.advance()
	_sweep(bench, plan.tool, plan.layer, plan.kind)
	if plan.inner >= 0:
		_sweep(bench, Catalogue.Tool.POUR, BenchGeometry.Layer.MIDDLE, plan.inner)
	bench.advance()
	bench.pour_charge(plan.charge)
	bench.advance()
	bench.close()
	while bench.wrap():
		pass
	bench.advance()
	bench.cut_fuse(ShellDesign.FUSE_AT_TOP)
	bench.advance()
	return bench


## Moves the hand over the whole opening with the button held.
static func _sweep(
	bench: BenchState, tool: Catalogue.Tool, layer: BenchGeometry.Layer, kind: int
) -> void:
	bench.begin_stroke()
	var ring: float = 0.8
	for circle: int in 9:
		for step: int in 40:
			var point: Vector2 = (
				Vector2.from_angle(TAU * float(step) / 40.0) * float(circle) * 0.115
			)
			bench.lay(tool, layer, point, kind, 1, ring)
	bench.end_stroke()


static func _plans(evening: int) -> Array[Plan]:
	var result: Array[Plan] = []
	var kinds: Array[int] = Catalogue.kinds(evening)
	for tool: int in Catalogue.tools(evening):
		if tool == Catalogue.Tool.HAND:
			continue
		for casing: int in Catalogue.casings(evening):
			for charge: float in CHARGES:
				for kind: int in kinds:
					var plan: Plan = Plan.new()
					plan.casing = casing
					plan.tool = tool as Catalogue.Tool
					plan.layer = BenchGeometry.Layer.OUTER
					if tool == Catalogue.Tool.RING:
						plan.layer = BenchGeometry.Layer.PLATE
					plan.kind = kind
					plan.inner = -1
					plan.charge = charge
					result.append(plan)
	return result
