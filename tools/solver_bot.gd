class_name SolverBot
extends RefCounted
## Finds a shell for a wish with the parts of its evening and packs it on a real bench,
## stroke by stroke, like a patient player. It starts from a plain shell and changes one
## thing at a time as long as the wish likes it better. Proves that every wish can be met.
## It says nothing about fun.

const CHARGES: PackedFloat32Array = [0.0, 0.15, 0.3, 0.45, 0.65, 0.85, 1.0]
const FUSES: PackedFloat32Array = [0.5, 0.0, 0.2, 0.35, 0.65, 0.8, 0.95]
const ROUNDS: int = 3
const CLEAR_ENOUGH: float = 0.985
const NOTHING: int = -1
## Stands for the first kind in a remembered layout, one more for the second.
const MARK: int = 1
const SLICES: int = 8
const CIRCLES: int = 9
const STEPS: int = 40
## Share of the opening that is swept by one circle.
const CIRCLE: float = 0.115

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
	&"casing",
]

## Shells packed so far, with marks in place of the kinds.
static var _layouts: Dictionary[String, ShellDesign] = {}


## One way to pack a shell. kind goes on the first layer, inner on a second one.
class Plan:
	extends RefCounted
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

	func with(field: StringName, value: Variant) -> Plan:
		var result: Plan = Plan.new()
		for own: StringName in FIELDS:
			result.set(own, get(own))
		result.set(field, value)
		return result


## The best shell found, on a bench that is ready to deliver.
static func solve(wish: Wish, story: Campaign) -> BenchState:
	return pack(best_plan(wish, story), wish)


## The money and the shelf of the story are all there is.
static func best_plan(wish: Wish, story: Campaign) -> Plan:
	var evening: int = story.evening
	var best: Plan = null
	var highest: float = -1.0
	for start: Plan in _starts(wish, evening):
		var plan: Plan = start
		var total: float = judged(plan, wish, story)
		if total >= CLEAR_ENOUGH:
			return plan
		for turn: int in ROUNDS:
			var before: float = total
			for field: StringName in FIELDS:
				for value: Variant in _choices(field, wish, evening):
					var other: Plan = plan.with(field, value)
					var score: float = judged(other, wish, story)
					if score > total + 0.0001:
						total = score
						plan = other
					if total >= CLEAR_ENOUGH:
						return plan
			if total <= before + 0.0001:
				break
		if total > highest:
			highest = total
			best = plan
	return best


## What the customer would say, and less for every crown that is not there.
static func judged(plan: Plan, wish: Wish, story: Campaign) -> float:
	var design: ShellDesign = _guess(plan, wish)
	if design.is_empty():
		return 0.0
	var total: float = (
		WishJudge.judge(wish, BloomAnalyser.measure(BloomBuilder.build(design))).total
	)
	var over: int = price(design, wish, story) - story.money
	return total if over <= 0 else total * 0.5 - float(over) * 0.001


## The shell of a plan without packing it again when only colours, charge or fuse differ.
static func _guess(plan: Plan, wish: Wish) -> ShellDesign:
	if plan.turned or wish.tin != null or wish.old_shell != null:
		return pack(plan, wish).design
	var laid: String = str(
		[plan.casing, plan.tool, plan.layer, plan.inner == NOTHING, plan.inner_layer]
	)
	laid += str([plan.mixed, plan.count])
	if not _layouts.has(laid):
		_layouts[laid] = pack(plan.with(&"kind", MARK).with(&"inner", _marked(plan.inner))).design
	var result: ShellDesign = _layouts[laid].copy()
	for index: int in result.lower_kinds.size():
		result.lower_kinds[index] = plan.kind if result.lower_kinds[index] == MARK else plan.inner
	result.charge = plan.charge
	result.fuse = plan.fuse
	return result


static func _marked(inner: int) -> int:
	return NOTHING if inner == NOTHING else MARK + 1


## What has to be paid for the parts that are neither on the shelf nor from the customer.
static func price(design: ShellDesign, wish: Wish, story: Campaign) -> int:
	if wish.tin != null:
		return 0
	var result: int = 0
	if wish.old_shell == null and story.stock.casing_count(design.casing) == 0:
		result += story.price_of_casing(design.casing)
	var bags: Dictionary[int, int] = bags_for(design, wish, story)
	for kind: int in bags:
		result += bags[kind] * story.price_of_stars(kind)
	return result


## Bags to buy, by kind.
static func bags_for(design: ShellDesign, wish: Wish, story: Campaign) -> Dictionary[int, int]:
	var given: Dictionary[int, int] = {}
	if wish.old_shell != null:
		given = wish.old_shell.used()
	var result: Dictionary[int, int] = {}
	var used: Dictionary[int, int] = design.used()
	for kind: int in used:
		var old: int = given.get(kind, 0)
		var missing: int = used[kind] - story.stock.star_count(kind) - old
		if missing > 0:
			result[kind] = ceili(float(missing) / float(Catalogue.BAG))
	return result


## Without a wish the shell starts empty and the shelf is full.
static func pack(plan: Plan, wish: Wish = Wish.new("", "", [], 0)) -> BenchState:
	var bench: BenchState = _bench(plan, wish)
	if plan.count > 0:
		_lay_circle(bench, plan.kind, plan.count)
	elif plan.mixed and plan.inner != NOTHING:
		sweep(bench, plan.tool, plan.layer, plan.kind, 0)
		sweep(bench, plan.tool, plan.layer, plan.inner, 1)
	else:
		# A full outer bowl leaves no room, so what lies inside goes in first.
		if plan.inner != NOTHING:
			sweep(bench, Catalogue.Tool.POUR, plan.inner_layer, plan.inner)
		sweep(bench, plan.tool, plan.layer, plan.kind)
	bench.advance()
	bench.pour_charge(plan.charge)
	bench.advance()
	if plan.turned:
		bench.turn_plate()
	bench.close()
	while bench.wrap():
		pass
	bench.advance()
	bench.cut_fuse(plan.fuse)
	bench.advance()
	return bench


## Places of a plan that counts its stars.
static func circle_place(index: int, count: int) -> Vector2:
	return Vector2.from_angle(TAU * float(index) / float(count) - PI * 0.5) * 0.9


static func _bench(plan: Plan, wish: Wish) -> BenchState:
	var shelf: Stock = Stock.new()
	if wish.tin != null:
		shelf = Stock.from_dict(wish.tin.to_dict())
	else:
		shelf.add_casings(plan.casing, 1)
		for kind: int in [plan.kind, plan.inner]:
			if kind != NOTHING:
				shelf.add_stars(kind, 2000)
	var bench: BenchState = BenchState.new(shelf)
	if wish.old_shell != null:
		for kind: int in wish.old_shell.used():
			shelf.add_stars(kind, 2000)
		bench.open_old(wish.old_shell)
	else:
		bench.choose_casing(plan.casing)
		bench.advance()
	return bench


static func _lay_circle(bench: BenchState, kind: int, count: int) -> void:
	bench.begin_stroke()
	for index: int in count:
		var at: Vector2 = circle_place(index, count)
		bench.lay(Catalogue.Tool.HAND, BenchGeometry.Layer.PLATE, at, kind)
	bench.end_stroke()


## Moves the hand over the whole opening with the button held, or over every other slice. From
## the rim inwards like BenchPlayer, because the order decides where the room runs out.
static func sweep(
	bench: BenchState,
	tool: Catalogue.Tool,
	layer: BenchGeometry.Layer,
	kind: int,
	slice: int = NOTHING
) -> void:
	bench.begin_stroke()
	for circle: int in range(CIRCLES - 1, -1, -1):
		for step: int in STEPS:
			if slice != NOTHING and slice_of(float(step) / float(STEPS)) != slice:
				continue
			var way: Vector2 = Vector2.from_angle(TAU * float(step) / float(STEPS))
			bench.lay(tool, layer, way * float(circle) * CIRCLE, kind, 1, 0.8)
	bench.end_stroke()


## 0 or 1: whose slice a part of the turn belongs to.
static func slice_of(turn: float) -> int:
	return int(turn * float(SLICES)) % 2


static func _kinds(wish: Wish, evening: int) -> Array[int]:
	var result: Array[int] = []
	if wish.tin != null:
		result.assign(wish.tin.stars.keys())
		return result
	result = Catalogue.kinds(evening)
	result.sort_custom(
		func(one: int, other: int) -> bool:
			return Catalogue.bag_price(one) < Catalogue.bag_price(other)
	)
	return result


static func _tools(evening: int) -> Array[int]:
	var result: Array[int] = []
	result.assign(Catalogue.tools(evening))
	result.erase(Catalogue.Tool.HAND)
	return result


## A plain ball, and the figure the wish names when there is a tool for it.
static func _starts(wish: Wish, evening: int) -> Array[Plan]:
	var plain: Plan = Plan.new()
	plain.kind = _kinds(wish, evening)[0]
	plain.casing = _casings(wish, evening)[0]
	var result: Array[Plan] = []
	for wanted: WishTrait in wish.traits:
		if wanted.kind == WishTrait.Kind.COUNT:
			result.append(plain.with(&"count", int(wanted.low)))
			return result
		var shape: int = wanted.shape
		if wanted.kind == WishTrait.Kind.LIKENESS:
			shape = wanted.model.shape
		for tool: int in _tools(evening):
			if Catalogue.MOULDS.get(tool, BloomShape.Id.FREE) == shape and shape > 0:
				result.append(plain.with(&"tool", tool))
		if shape == BloomShape.Id.RING:
			var ring: Plan = plain.with(&"tool", Catalogue.Tool.RING)
			result.append(ring.with(&"layer", BenchGeometry.Layer.PLATE))
		if shape == BloomShape.Id.DOUBLE:
			var double: Plan = plain.with(&"inner", plain.kind)
			result.append(double.with(&"inner_layer", BenchGeometry.Layer.MIDDLE))
	result.append(plain)
	return _in_pairs(result, wish, evening) + result


## The same shells with the two colours the wish needs, or the two that quarrel most.
## One change at a time never gets there: half of a pair is worth nothing.
static func _in_pairs(plans: Array[Plan], wish: Wish, evening: int) -> Array[Plan]:
	var pair: Array[int] = []
	for wanted: WishTrait in wish.traits:
		if wanted.kind == WishTrait.Kind.COLOURS and wanted.colours.size() == 2:
			for colour: int in wanted.colours:
				pair.append(_kind_in(colour, wish, evening))
		elif wanted.kind == WishTrait.Kind.CONTRAST and pair.is_empty():
			pair = _far_apart(_kinds(wish, evening))
	var result: Array[Plan] = []
	if pair.size() == 2 and not pair.has(NOTHING):
		for plan: Plan in plans:
			for mixed: bool in [true, false]:
				if mixed and plan.inner != NOTHING:
					# Slices of one bowl are no bloom inside another.
					continue
				var both: Plan = plan.with(&"kind", pair[0]).with(&"inner", pair[1])
				result.append(both.with(&"mixed", mixed))
	return result


static func _kind_in(colour: int, wish: Wish, evening: int) -> int:
	for kind: int in _kinds(wish, evening):
		if StarKind.colour(kind) == colour and StarKind.second(kind) == colour:
			return kind
	return NOTHING


static func _far_apart(kinds: Array[int]) -> Array[int]:
	var best: Array[int] = []
	var widest: float = -1.0
	for one: int in kinds:
		for other: int in kinds:
			var palette: PackedFloat32Array = PackedFloat32Array()
			palette.resize(StarColours.COUNT)
			palette[StarKind.colour(one)] += 0.5
			palette[StarKind.colour(other)] += 0.5
			var contrast: float = BloomAnalyser.contrast_of(palette)
			if contrast > widest:
				widest = contrast
				best = [one, other]
	return best


static func _casings(wish: Wish, evening: int) -> Array[int]:
	var result: Array[int] = []
	if wish.tin != null:
		result.assign(wish.tin.casings.keys())
	elif wish.old_shell != null:
		result.append(wish.old_shell.casing)
	else:
		result.assign(Catalogue.casings(evening))
	return result


static func _choices(field: StringName, wish: Wish, evening: int) -> Array:
	match field:
		&"casing":
			return _casings(wish, evening)
		&"tool":
			return _tools(evening)
		&"kind":
			return _kinds(wish, evening)
		&"inner":
			return _kinds(wish, evening) + [NOTHING]
		&"charge":
			return Array(CHARGES)
		&"fuse":
			return Array(FUSES)
		&"turned", &"mixed":
			return [false, true]
	if field == &"layer":
		return [BenchGeometry.Layer.OUTER, BenchGeometry.Layer.PLATE]
	if field == &"inner_layer":
		return [BenchGeometry.Layer.MIDDLE, BenchGeometry.Layer.CORE]
	return []
