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
## How far a hand may miss the mark of the charge: without any harm, and with one part at most that
## is not quite what was asked.
const SMALL_SLIPS: PackedFloat32Array = [-0.02, 0.02]
const SLIPS: PackedFloat32Array = [-0.04, 0.04]
const STILL_GOOD: float = 0.88
## Stands for the first kind in a remembered layout, one more for the second.
const MARK: int = 1

const BALLS: PackedInt32Array = [0, 1, 3, 4, 6, 8]

## Shells packed so far, with marks in place of the kinds.
static var _layouts: Dictionary[String, ShellDesign] = {}


## The best shell found, on a bench that is ready to deliver.
static func solve(wish: Wish, story: Campaign) -> BenchState:
	return PlanPacker.pack(best_plan(wish, story), wish)


## The money and the shelf of the story are all there is. A plan that was found before is taken
## when it still does what the wish asks; only then is the search left out.
static func best_plan(wish: Wish, story: Campaign) -> ShellPlan:
	var known: ShellPlan = KnownPlans.of(wish.id)
	if known != null and is_sure(known, wish, story):
		return known
	return search(wish, story)


static func search(wish: Wish, story: Campaign) -> ShellPlan:
	var best: ShellPlan = null
	var highest: float = -INF
	for start: ShellPlan in _starts(wish, story):
		var plan: ShellPlan = _climb(start, wish, story, judged)
		if judged(plan, wish, story) >= CLEAR_ENOUGH and is_sure(plan, wish, story):
			return plan
		var total: float = steady(plan, wish, story)
		if total > highest:
			highest = total
			best = plan
	return best if is_sure(best, wish, story) else _climb(best, wish, story, steady)


## Changes one thing at a time as long as the measure likes it better.
static func _climb(start: ShellPlan, wish: Wish, story: Campaign, measure: Callable) -> ShellPlan:
	var plan: ShellPlan = start
	var total: float = measure.call(plan, wish, story)
	for turn: int in ROUNDS:
		var before: float = total
		for field: StringName in ShellPlan.FIELDS:
			for value: Variant in _choices(field, wish, story):
				if total >= CLEAR_ENOUGH:
					return plan
				var other: ShellPlan = plan.with(field, value)
				var score: float = measure.call(other, wish, story)
				if score > total + 0.0001:
					total = score
					plan = other
		if total <= before + 0.0001:
			break
	return plan


## The customer is moved, the parts can be paid, and a hand may let go a little early or late.
static func is_sure(plan: ShellPlan, wish: Wish, story: Campaign) -> bool:
	if judged(plan, wish, story) < 1.0 or _worst_of(SMALL_SLIPS, plan, wish, story) < 1.0:
		return false
	return _worst_of(SLIPS, plan, wish, story) >= STILL_GOOD


## The worst of a charge that slips a little to either side.
static func steady(plan: ShellPlan, wish: Wish, story: Campaign) -> float:
	var result: float = judged(plan, wish, story)
	if result > 0.0:
		result = minf(result, _worst_of(SMALL_SLIPS, plan, wish, story))
		result = minf(result, _worst_of(SLIPS, plan, wish, story))
	return result


static func _worst_of(
	slips: PackedFloat32Array, plan: ShellPlan, wish: Wish, story: Campaign
) -> float:
	var result: float = 1.0
	for slip: float in slips:
		result = minf(result, _slipped(plan, slip, wish, story))
	return result


static func _slipped(plan: ShellPlan, slip: float, wish: Wish, story: Campaign) -> float:
	return judged(plan.with(&"charge", clampf(plan.charge + slip, 0.0, 1.0)), wish, story)


## What the customer would say, and less for every crown that is not there.
static func judged(plan: ShellPlan, wish: Wish, story: Campaign) -> float:
	var design: ShellDesign = _guess(plan, wish)
	if design.is_empty():
		return 0.0
	var total: float = (
		WishJudge.judge(wish, BloomAnalyser.measure(BloomBuilder.build(design))).total
	)
	var over: int = price(design, wish, story) - story.money
	return total if over <= 0 else total * 0.5 - float(over) * 0.001


## The shell of a plan without packing it again when only colours, charge or fuse differ.
static func _guess(plan: ShellPlan, wish: Wish) -> ShellDesign:
	if plan.turned or wish.tin != null or wish.old_shell != null or not wish.twist.is_plain():
		return PlanPacker.pack(plan, wish).design
	var laid: String = str(
		[plan.casing, plan.tool, plan.layer, plan.inner == ShellPlan.NOTHING, plan.inner_layer]
	)
	laid += str([plan.mixed, plan.count, plan.petals, plan.figure, plan.halved, plan.balls])
	if plan.balls > 0:
		laid += str(plan.rack.fingerprint())
	if not _layouts.has(laid):
		_layouts[laid] = (
			PlanPacker.pack(plan.with(&"kind", MARK).with(&"inner", _marked(plan.inner))).design
		)
	var result: ShellDesign = _layouts[laid].copy()
	for index: int in result.lower_kinds.size():
		result.lower_kinds[index] = plan.kind if result.lower_kinds[index] == MARK else plan.inner
	result.charge = plan.charge
	result.fuse = plan.fuse
	return result


static func _marked(inner: int) -> int:
	return ShellPlan.NOTHING if inner == ShellPlan.NOTHING else MARK + 1


## What has to be paid for the parts that are neither on the shelf nor from the customer.
static func price(design: ShellDesign, wish: Wish, story: Campaign) -> int:
	if wish.tin != null:
		return 0
	var result: int = 0
	if wish.old_shell == null and story.stock.casing_count(design.casing) == 0:
		result += Till.price(story, Till.Shelf.CASINGS, design.casing)
	var bags: Dictionary[int, int] = bags_for(design, wish, story)
	for kind: int in bags:
		result += bags[kind] * Till.price(story, Till.Shelf.STARS, kind)
	return result


## Bags to buy, by kind.
static func bags_for(design: ShellDesign, wish: Wish, story: Campaign) -> Dictionary[int, int]:
	var given: Dictionary[int, int] = {}
	if wish.old_shell != null:
		given = wish.old_shell.used()
	var result: Dictionary[int, int] = {}
	var used: Dictionary[int, int] = design.used()
	for kind: int in used:
		var old: int = given.get(kind, 0) + wish.twist.stones.get(kind, 0)
		var missing: int = used[kind] - story.stock.star_count(kind) - old
		if missing > 0:
			result[kind] = ceili(float(missing) / float(Catalogue.BAG))
	return result


static func _kinds(wish: Wish, story: Campaign) -> Array[int]:
	var result: Array[int] = []
	if wish.tin != null:
		result.assign(wish.tin.stars.keys())
		return result
	result = Catalogue.kinds(story.evening, story.families)
	result.sort_custom(
		func(one: int, other: int) -> bool:
			return Catalogue.bag_price(one) < Catalogue.bag_price(other)
	)
	return result


static func _tools(wish: Wish, evening: int) -> Array[int]:
	var result: Array[int] = Catalogue.tools(evening).filter(wish.twist.allows)
	result.erase(Catalogue.Tool.HAND)
	result.erase(Catalogue.Tool.SHELL)
	return result


## A plain ball, and the figure the wish names when there is a tool for it.
static func _starts(wish: Wish, story: Campaign) -> Array[ShellPlan]:
	var evening: int = story.evening
	var plain: ShellPlan = ShellPlan.new()
	plain.kind = _kinds(wish, story)[0]
	plain.casing = _casings(wish, evening)[0]
	var result: Array[ShellPlan] = []
	for wanted: WishTrait in wish.traits:
		if wanted.kind == WishTrait.Kind.COUNT:
			if is_inf(wanted.high):
				# As many as possible: only the largest bowl has the room.
				var largest: ShellPlan = plain.with(&"casing", _casings(wish, evening)[-1])
				result.append(largest.with(&"emptied", wish.tin != null))
				continue
			result.append(plain.with(&"count", floori((wanted.low + wanted.high) * 0.5)))
			return result
		if wanted.kind == WishTrait.Kind.PETALS:
			result.append(plain.with(&"petals", int(wanted.low)))
			return result
		if wanted.kind == WishTrait.Kind.OPENINGS:
			return _with_balls(plain, int(wanted.low) - 1, wish, story)
		if wanted.kind in [WishTrait.Kind.HALVES, WishTrait.Kind.TURNS]:
			return _in_two(plain, wanted, wish, story)
		var shape: int = wanted.shape
		if wanted.kind == WishTrait.Kind.LIKENESS:
			shape = wanted.model.shape
		for tool: int in _tools(wish, evening):
			if Catalogue.MOULDS.get(tool, BloomShape.Id.FREE) == shape and shape > 0:
				result.append(plain.with(&"tool", tool))
		if Figures.STROKES.has(shape) and result.is_empty():
			result.append(plain.with(&"figure", shape))
		if shape == BloomShape.Id.RING:
			var ring: ShellPlan = plain.with(&"tool", Catalogue.Tool.RING)
			result.append(ring.with(&"layer", BenchGeometry.Layer.PLATE))
		if shape == BloomShape.Id.DOUBLE:
			var double: ShellPlan = plain.with(&"inner", plain.kind)
			result.append(double.with(&"inner_layer", BenchGeometry.Layer.MIDDLE))
	for casing: int in _casings(wish, evening):
		result.append(plain.with(&"casing", casing))
	result = _in_pairs(result, wish, story) + result
	return _scattered(result, wish) + result


## The same shells with everything from the tin spread thinly over the bowl.
static func _scattered(plans: Array[ShellPlan], wish: Wish) -> Array[ShellPlan]:
	var result: Array[ShellPlan] = []
	if wish.tin == null:
		return result
	var stars: int = 0
	for kind: int in wish.tin.stars:
		stars += wish.tin.stars[kind]
	for plan: ShellPlan in plans:
		# The other half of the shell takes as many as the bowl.
		result.append(plan.with(&"scattered", floori(float(stars) * 0.5)))
	return result


## Small shells of every kind the rack has, in the smallest casing with room for them.
static func _with_balls(
	plain: ShellPlan, count: int, wish: Wish, story: Campaign
) -> Array[ShellPlan]:
	var result: Array[ShellPlan] = []
	for casing: int in _casings(wish, story.evening):
		if InnerShells.MOST[casing] >= count:
			var known: Dictionary[int, bool] = {}
			for recipe: Recipe in story.small_shells():
				var print_of: int = recipe.design.fingerprint()
				if not known.has(print_of):
					known[print_of] = true
					var plan: ShellPlan = plain.with(&"casing", casing).with(&"balls", count)
					result.append(plan.with(&"rack", recipe.design))
			break
	return result


## Two colours, one per side or one after the other. Burn decides what is seen last, so every
## family of both colours is tried.
static func _in_two(
	plain: ShellPlan, wanted: WishTrait, wish: Wish, story: Campaign
) -> Array[ShellPlan]:
	var result: Array[ShellPlan] = []
	var is_halved: bool = wanted.kind == WishTrait.Kind.HALVES
	for one: int in _kinds(wish, story):
		if StarKind.colour(one) != wanted.colours[0]:
			continue
		if StarKind.second(one) == wanted.colours[1]:
			result.push_front(plain.with(&"kind", one))
		for other: int in _kinds(wish, story):
			if StarKind.colour(other) == wanted.colours[1]:
				var both: ShellPlan = plain.with(&"kind", one).with(&"inner", other)
				result.append(both.with(&"halved" if is_halved else &"mixed", true))
	return result


## The same shells with the two colours the wish needs, or the two that quarrel most.
## One change at a time never gets there: half of a pair is worth nothing.
static func _in_pairs(plans: Array[ShellPlan], wish: Wish, story: Campaign) -> Array[ShellPlan]:
	var pair: Array[int] = []
	for wanted: WishTrait in wish.traits:
		if wanted.kind == WishTrait.Kind.COLOURS and wanted.colours.size() == 2:
			for colour: int in wanted.colours:
				pair.append(_kind_in(colour, wish, story))
		elif wanted.kind == WishTrait.Kind.CONTRAST and pair.is_empty():
			pair = _far_apart(_kinds(wish, story))
	var result: Array[ShellPlan] = []
	if pair.size() == 2 and not pair.has(ShellPlan.NOTHING):
		for plan: ShellPlan in plans:
			for mixed: bool in [true, false]:
				if mixed and plan.inner != ShellPlan.NOTHING:
					# Slices of one bowl are no bloom inside another.
					continue
				var both: ShellPlan = plan.with(&"kind", pair[0]).with(&"inner", pair[1])
				result.append(both.with(&"mixed", mixed))
	return result


static func _kind_in(colour: int, wish: Wish, story: Campaign) -> int:
	for kind: int in _kinds(wish, story):
		if StarKind.colour(kind) == colour and StarKind.second(kind) == colour:
			return kind
	return ShellPlan.NOTHING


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


static func _choices(field: StringName, wish: Wish, story: Campaign) -> Array:
	var evening: int = story.evening
	match field:
		&"casing":
			return _casings(wish, evening)
		&"tool":
			return _tools(wish, evening)
		&"kind":
			return _kinds(wish, story)
		&"inner":
			return _kinds(wish, story) + [ShellPlan.NOTHING]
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
