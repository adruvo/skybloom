class_name PlanPacker
extends RefCounted
## Packs a planned shell on a real bench, stroke by stroke. The scripted player asks here where
## its hand has to go, so both do the same.

## Parts of the bowl to sweep: every other slice is 0 or 1.
const SLICES: int = 8
const CIRCLES: int = 9
const STEPS: int = 40
## Share of the opening that is swept by one circle.
const CIRCLE: float = 0.115
const LEFT: int = 2
const RIGHT: int = 3
const RAY: PackedFloat32Array = [0.24, 0.92]
const TRACE: int = 260
## Radius of a figure on the plate, and of the widest circle that is counted.
const REACH: float = 0.92
const WIDEST: float = 0.9
const GOLDEN: float = 2.399963
## Room on both sides of the line between two halves.
const SEAM: float = 0.05


## Without a wish the shell starts empty and the shelf is full.
static func pack(plan: ShellPlan, wish: Wish = Wish.new("", "", [], 0)) -> BenchState:
	var bench: BenchState = _bench(plan, wish)
	_lay_stones(bench, plan)
	if plan.balls > 0:
		bench.small_shell = plan.rack
		_lay_balls(bench, plan.balls)
	if plan.scattered > 0:
		_scatter(bench, plan, wish)
	elif plan.count > 0:
		_lay_circle(bench, plan)
	elif plan.petals > 0 or plan.figure > 0:
		_draw(bench, plan)
	elif plan.halved:
		sweep(bench, plan.tool, plan.layer, plan.kind, LEFT)
		sweep(bench, plan.tool, plan.layer, plan.inner, RIGHT)
	elif plan.mixed and plan.inner != ShellPlan.NOTHING:
		sweep(bench, plan.tool, plan.layer, plan.kind, 0)
		sweep(bench, plan.tool, plan.layer, plan.inner, 1)
	else:
		# A full outer bowl leaves no room, so what lies inside goes in first.
		if plan.inner != ShellPlan.NOTHING:
			sweep(bench, Catalogue.Tool.POUR, plan.inner_layer, plan.inner)
		sweep(bench, plan.tool, plan.layer, plan.kind)
		_mend(bench, plan)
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


## Places of a plan that counts its stars: in the middle, round the rim, and in smaller circles
## when the rim is full. An odd one lies in the middle. widest: how far out the first circle may be.
static func circle_places(count: int, casing: int, widest: float = WIDEST) -> PackedVector2Array:
	var result: PackedVector2Array = PackedVector2Array()
	if count % 2 == 1 and count != 7:
		result.append(Vector2.ZERO)
	var gap: float = BenchGeometry.spacing(casing, BenchGeometry.Layer.PLATE) * 1.06
	var away: float = widest
	while result.size() < count and away > gap:
		var room: int = mini(int(TAU * away / gap), count - result.size())
		for index: int in room:
			var turn: float = TAU * float(index) / float(room) - PI * 0.5
			result.append(Vector2.from_angle(turn) * away)
		away -= gap
	return result


## Inside of what a customer has already laid round the rim.
static func widest_circle(bench: BenchState) -> float:
	if bench.old_stars == 0:
		return WIDEST
	var gap: float = BenchGeometry.spacing(bench.design.casing, BenchGeometry.Layer.PLATE)
	return WIDEST - gap * 1.06


## Where stones sit on a figure: in its points, as many as the figure has corners at the top, then
## at the bottom.
static func stone_places(tool: Catalogue.Tool, count: int) -> PackedVector2Array:
	if not Figures.STROKES.has(Catalogue.MOULDS.get(tool, BloomShape.Id.FREE)):
		return circle_places(count, Casings.Id.THREE)
	var line: Array = Figures.STROKES[Catalogue.MOULDS[tool]][0]
	var corners: Array[Vector2] = []
	corners.assign(line.slice(0, line.size() - 1))
	corners.sort_custom(
		func(one: Vector2, other: Vector2) -> bool: return one.length() > other.length()
	)
	var result: PackedVector2Array = PackedVector2Array()
	for corner: Vector2 in corners.slice(0, count):
		result.append(corner * REACH)
	return result


## What a broken mould leaves to the hand, a little more than is missing.
static func mended_places(tool: Catalogue.Tool) -> PackedVector2Array:
	var result: PackedVector2Array = PackedVector2Array()
	for step: int in TRACE:
		var along: float = float(step) / float(TRACE - 1)
		if along > 1.0 - BenchTwist.BROKEN_OFF - 0.04:
			var shape: BloomShape.Id = Catalogue.MOULDS[tool] as BloomShape.Id
			result.append(BloomShape.figure_point(shape, along) * REACH)
	return result


## Kinds of a scattered plan: the two it mixes, or all that are in the tin.
static func scattered_kinds(plan: ShellPlan, wish: Wish) -> Array[int]:
	var result: Array[int] = [plan.kind]
	if plan.emptied:
		result.assign(wish.tin.stars.keys())
	elif plan.mixed and plan.inner != ShellPlan.NOTHING:
		result.append(plan.inner)
	return result


## Places of one of the kinds. All kinds together lie like the seeds of a sunflower.
static func scattered_places(count: int, kinds: int, which: int) -> PackedVector2Array:
	var result: PackedVector2Array = PackedVector2Array()
	for index: int in range(which, count, kinds):
		var away: float = sqrt((float(index) + 0.5) / float(count)) * 0.84
		result.append(Vector2.from_angle(float(index) * GOLDEN) * away)
	return result


## Where small shells lie: one in the middle, more in a circle.
static func ball_places(count: int, casing: int) -> PackedVector2Array:
	if count == 1:
		return PackedVector2Array([Vector2.ZERO])
	var result: PackedVector2Array = PackedVector2Array()
	var away: float = 0.99 - InnerShells.RADIUS[casing]
	for index: int in count:
		result.append(Vector2.from_angle(TAU * float(index) / float(count)) * away)
	return result


## The way of a free hand over the plate: rays from the middle, or a figure.
static func drawn_places(plan: ShellPlan) -> PackedVector2Array:
	var result: PackedVector2Array = PackedVector2Array()
	if plan.petals > 0:
		for step: int in SLICES * 4:
			var away: float = lerpf(RAY[1], RAY[0], float(step) / float(SLICES * 4 - 1))
			result.append(Vector2(0.0, -away))
		return result
	for step: int in TRACE:
		var along: float = float(step) / float(TRACE - 1)
		result.append(BloomShape.figure_point(plan.figure, along) * REACH)
	return result


static func _bench(plan: ShellPlan, wish: Wish) -> BenchState:
	var shelf: Stock = Stock.new()
	if wish.tin != null:
		shelf = Stock.from_dict(wish.tin.to_dict())
	else:
		shelf.add_casings(plan.casing, 1)
		shelf.add_casings(Casings.Id.THREE, plan.balls)
		for kind: int in [plan.kind, plan.inner]:
			if kind != ShellPlan.NOTHING:
				shelf.add_stars(kind, 2000)
	var bench: BenchState = BenchState.new(shelf)
	bench.twist = wish.twist
	for kind: int in wish.twist.stones:
		shelf.add_stars(kind, wish.twist.stones[kind])
	if wish.old_shell != null:
		for kind: int in wish.old_shell.used():
			shelf.add_stars(kind, 2000)
	bench.open(wish.old_shell)
	if bench.step == BenchState.Step.CASING:
		bench.choose_casing(plan.casing)
		bench.advance()
	return bench


static func _lay_stones(bench: BenchState, plan: ShellPlan) -> void:
	for kind: int in bench.twist.stones:
		for at: Vector2 in stone_places(plan.tool, bench.twist.stones[kind]):
			bench.lay(Catalogue.Tool.HAND, BenchGeometry.Layer.PLATE, at, kind)


static func _mend(bench: BenchState, plan: ShellPlan) -> void:
	if plan.tool == Catalogue.Tool.HAND or plan.tool != bench.twist.broken:
		return
	for at: Vector2 in mended_places(plan.tool):
		bench.lay(Catalogue.Tool.HAND, BenchGeometry.Layer.PLATE, at, plan.kind)


## Once more when something is missing afterwards: not every customer keeps still.
static func _lay_circle(bench: BenchState, plan: ShellPlan) -> void:
	var missing: int = plan.count - bench.old_stars
	for again: int in 2:
		bench.begin_stroke()
		for at: Vector2 in circle_places(missing, plan.casing, widest_circle(bench)):
			bench.lay(Catalogue.Tool.HAND, BenchGeometry.Layer.PLATE, at, plan.kind)
		bench.end_stroke()


static func _scatter(bench: BenchState, plan: ShellPlan, wish: Wish) -> void:
	var kinds: Array[int] = scattered_kinds(plan, wish)
	bench.begin_stroke()
	for which: int in kinds.size():
		for at: Vector2 in scattered_places(plan.scattered, kinds.size(), which):
			bench.lay(Catalogue.Tool.HAND, plan.layer, at, kinds[which])
	bench.end_stroke()


static func _lay_balls(bench: BenchState, count: int) -> void:
	for at: Vector2 in ball_places(count, bench.design.casing):
		bench.lay(Catalogue.Tool.SHELL, BenchGeometry.Layer.PLATE, at, 0)


static func _draw(bench: BenchState, plan: ShellPlan) -> void:
	for turn: int in turns_of(plan, bench.twist):
		bench.begin_stroke()
		for at: Vector2 in drawn_places(plan):
			var place: Vector2 = at.rotated(TAU * float(turn) / float(maxi(plan.petals, 1)))
			var folds: int = folds_of(plan, bench.twist)
			bench.lay(Catalogue.Tool.HAND, BenchGeometry.Layer.PLATE, place, plan.kind, folds)
		bench.end_stroke()


## The mark for the arms of a flower. One the wheel has lost is made of two halves.
static func folds_of(plan: ShellPlan, twist: BenchTwist) -> int:
	var arms: int = maxi(plan.petals, 1)
	@warning_ignore("integer_division")
	return arms / 2 if twist.lost_fold == arms else arms


## How often the flower is drawn, each time one arm farther.
static func turns_of(plan: ShellPlan, twist: BenchTwist) -> int:
	return 2 if twist.lost_fold == plan.petals and plan.petals > 0 else 1


## True where the button is down: everywhere, in every other slice, or on one side of the seam.
static func is_swept(turn: float, away: float, slice: int) -> bool:
	if slice in [0, 1]:
		return slice_of(turn) == slice
	if slice == ShellPlan.NOTHING:
		return true
	var across: float = cos(TAU * turn) * away
	return -across > SEAM if slice == LEFT else across > SEAM


## Moves the hand over the whole opening with the button held, or over every other slice. From
## the rim inwards like BenchPlayer, because the order decides where the room runs out.
static func sweep(
	bench: BenchState,
	tool: Catalogue.Tool,
	layer: BenchGeometry.Layer,
	kind: int,
	slice: int = ShellPlan.NOTHING
) -> void:
	bench.begin_stroke()
	for circle: int in range(CIRCLES - 1, -1, -1):
		for step: int in STEPS:
			if not is_swept(float(step) / float(STEPS), float(circle) * CIRCLE, slice):
				continue
			var way: Vector2 = Vector2.from_angle(TAU * float(step) / float(STEPS))
			var at: Vector2 = way * float(circle) * CIRCLE
			if slice >= LEFT:
				# The scoop is wide, so near the seam only single stars are safe.
				bench.lay(Catalogue.Tool.HAND, layer, at, kind)
				continue
			bench.lay(tool, layer, at, kind, 1, 0.8)
	bench.end_stroke()


## 0 or 1: whose slice a part of the turn belongs to.
static func slice_of(turn: float) -> int:
	return int(turn * float(SLICES)) % 2
