class_name BenchPlayer
extends RefCounted
## Packs the plan of the solver on the bench with real input: buys, chooses, sweeps, pours,
## turns, wraps, cuts. Proves that a hand can make what the solver found.

## Longest answer to a key.
const SOON: float = 4.0
const MOST_KEYS: int = 80
## Farther than this between two places the pen is up.
const LIFTED: float = 0.2
## Circle of the sweep on which a ring lies.
const RING_CIRCLE: int = 7

var _eyes: PlayerEyes
var _hands: PlayerHands
var _name: String = ""


func _init(eyes: PlayerEyes) -> void:
	_eyes = eyes
	_hands = eyes.hands


func pack(name: String) -> void:
	_name = name
	await _eyes.expect(Campaign.Phase.BENCH)
	await _hands.wait(1.3)
	var wish: Wish = _story().wish()
	var plan: ShellPlan = SolverBot.best_plan(wish, _story())
	if _story().evening == 1:
		await _look_into_notebook()
	if wish.tin == null:
		await _supply(plan, wish)
	if _view().state.step == BenchState.Step.CASING:
		await _take_casing(plan)
	await _fill(plan)
	await _hands.key(KEY_ENTER)
	await _step(BenchState.Step.CHARGE)
	if not _eyes.is_fine():
		return
	await _pour_charge(plan)
	await _close(plan)
	await _wrap()
	await _cut(plan)
	await _hands.wait(0.6)
	await _shoot("ready")
	await _hands.pad(JOY_BUTTON_A)
	await _hands.wait(0.3)
	await _eyes.flight(_name + "_test")
	await _hands.wait(0.8)
	await _shoot("after_test")
	if _story().evening == 1:
		await _correct()
	if not await _hands.click_button(_eyes.game(), "READY_DELIVER"):
		_eyes.fail("no way to hand the shell over")


## Opens the charge once more from the finished shell and returns with one press.
func _correct() -> void:
	var charge: String = BenchState.STEP_KEYS[BenchState.Step.CHARGE]
	if not await _hands.click_button(_eyes.game(), charge):
		_eyes.fail("%s: the charge cannot be opened again" % _name)
	await _step(BenchState.Step.CHARGE)
	await _hands.wait(0.4)
	await _shoot("again")
	await _hands.key(KEY_ENTER)
	await _step(BenchState.Step.READY)


func _story() -> Campaign:
	return _eyes.campaign()


func _view() -> BenchView:
	return _eyes.view()


func _shoot(what: String) -> void:
	await _eyes.shot.call("%s_%s" % [_name, what])


func _look_into_notebook() -> void:
	await _hands.key(KEY_N)
	await _hands.wait(0.3)
	await _shoot("notebook")
	await _hands.key(KEY_N)
	await _hands.wait(0.3)


## Calls the store when the shelf does not hold what the plan needs.
func _supply(plan: ShellPlan, wish: Wish) -> void:
	var design: ShellDesign = PlanPacker.pack(plan, wish).design
	var bags: Dictionary[int, int] = SolverBot.bags_for(design, wish, _story())
	var buys_casing: bool = wish.old_shell == null
	buys_casing = buys_casing and _story().stock.casing_count(plan.casing) == 0
	if bags.is_empty() and not buys_casing:
		return
	await _hands.key(KEY_B)
	await _hands.wait(StoreView.AT_THE_DOOR + 0.3)
	var store: ShopOverlay = _eyes.game().find_child("ShopOverlay", true, false)
	if store == null:
		_eyes.fail("the store does not answer")
		return
	for kind: int in bags:
		for bag: int in bags[kind]:
			await _buy(store.view.good_of(kind, Till.Shelf.STARS))
	if buys_casing:
		await _buy(store.view.good_of(plan.casing, Till.Shelf.CASINGS))
	await _hands.wait(0.5)
	await _shoot("store")
	await _hands.key(KEY_ESCAPE)
	await _hands.wait(0.3)


func _buy(good: StoreGood) -> void:
	var before: int = _story().money
	good.grab_focus()
	await _hands.wait(0.1)
	await _hands.key(KEY_ENTER)
	if _story().money == before:
		_eyes.fail("%s: cannot afford what the wish needs" % _name)


func _take_casing(plan: ShellPlan) -> void:
	for turn: int in Casings.Id.size():
		if _view().state.design.casing == plan.casing:
			break
		await _hands.key(KEY_C)
	if _view().state.design.casing != plan.casing:
		_eyes.fail("casing %d cannot be chosen" % plan.casing)
	await _hands.wait(0.5)
	await _shoot("casing")
	await _hands.key(KEY_ENTER)
	await _step(BenchState.Step.STARS)
	await _hands.wait(0.5)


func _fill(plan: ShellPlan) -> void:
	var twist: BenchTwist = _view().state.twist
	for stone: int in twist.stones:
		await _choose(Catalogue.Tool.HAND, BenchGeometry.Layer.PLATE, stone)
		await _click_at(PlanPacker.stone_places(plan.tool, twist.stones[stone]))
	if plan.balls > 0:
		await _lay_shells(plan)
	if plan.scattered > 0:
		var kinds: Array[int] = PlanPacker.scattered_kinds(plan, _story().wish())
		for which: int in kinds.size():
			await _choose(Catalogue.Tool.HAND, plan.layer, kinds[which])
			await _click_at(
				PlanPacker.scattered_places(plan.scattered, kinds.size(), which), plan.layer
			)
	elif plan.count > 0:
		await _choose(Catalogue.Tool.HAND, BenchGeometry.Layer.PLATE, plan.kind)
		var missing: int = plan.count - _view().state.old_stars
		var widest: float = PlanPacker.widest_circle(_view().state)
		for again: int in 2:
			if _view().state.design.star_count() < plan.count:
				await _click_at(PlanPacker.circle_places(missing, plan.casing, widest))
	elif plan.petals > 0 or plan.figure > 0:
		await _draw(plan)
	elif plan.halved:
		for side: int in [PlanPacker.LEFT, PlanPacker.RIGHT]:
			var kind: int = plan.kind if side == PlanPacker.LEFT else plan.inner
			await _choose(Catalogue.Tool.HAND, plan.layer, kind)
			await _sweep(Catalogue.Tool.HAND, plan.layer, side)
	elif plan.kind != ShellPlan.NOTHING:
		if plan.inner != ShellPlan.NOTHING and not plan.mixed:
			await _choose(Catalogue.Tool.POUR, plan.inner_layer, plan.inner)
			await _sweep(Catalogue.Tool.POUR, plan.inner_layer, ShellPlan.NOTHING)
		await _choose(plan.tool, plan.layer, plan.kind)
		var on: BenchGeometry.Layer = BenchGeometry.layer_for(plan.tool, plan.layer)
		await _hands.move_to(_eyes.in_bowl(on, Vector2(0.8, 0.0)))
		await _hands.wait(0.2)
		await _shoot("ghosts")
		await _fill_up(plan)
		if plan.tool != Catalogue.Tool.HAND and plan.tool == twist.broken:
			await _choose(Catalogue.Tool.HAND, BenchGeometry.Layer.PLATE, plan.kind)
			await _click_at(PlanPacker.mended_places(plan.tool))
	await _hands.wait(0.2)
	await _shoot("stars")


## Goes over the bowl, and once more when a busy computer let the hand jump over a place: a
## person sees the gap, too.
func _fill_up(plan: ShellPlan) -> void:
	var wanted: float = PlanPacker.pack(plan, _story().wish()).design.star_count()
	for again: int in 3:
		if _view().state.design.star_count() >= wanted * 0.97:
			break
		if not plan.mixed or plan.inner == ShellPlan.NOTHING:
			await _sweep(plan.tool, plan.layer, ShellPlan.NOTHING)
			continue
		for slice: int in [0, 1]:
			await _choose(plan.tool, plan.layer, plan.kind if slice == 0 else plan.inner)
			await _sweep(plan.tool, plan.layer, slice)


func _click_at(
	places: PackedVector2Array, layer: BenchGeometry.Layer = BenchGeometry.Layer.PLATE
) -> void:
	for place: Vector2 in places:
		await _hands.click(_eyes.in_bowl(layer, place))


## Takes the small shell of the plan from the case and lays every one of them.
func _lay_shells(plan: ShellPlan) -> void:
	await _take_tool(Catalogue.Tool.SHELL)
	for turn: int in MOST_KEYS:
		if _view().rack[_view().in_hand].design.fingerprint() == plan.rack.fingerprint():
			break
		await _hands.key(KEY_C)
	await _click_at(PlanPacker.ball_places(plan.balls, plan.casing))
	if _view().state.design.inner_at.size() != plan.balls:
		_eyes.fail("%s: the small shells do not go in" % _name)
	await _shoot("small_shells")


## Draws with the button held. Repeats round the bowl come from the wheel.
func _draw(plan: ShellPlan) -> void:
	var twist: BenchTwist = _view().state.twist
	await _choose(Catalogue.Tool.HAND, BenchGeometry.Layer.PLATE, plan.kind)
	for turn: int in BenchState.ALL_FOLDS.size():
		if _view().folds == PlanPacker.folds_of(plan, twist):
			break
		await _hands.key(KEY_E)
	for turn: int in PlanPacker.turns_of(plan, twist):
		await _trace(plan, TAU * float(turn) / float(maxi(plan.petals, 1)))
	while _view().folds > 1:
		await _hands.key(KEY_Q)


func _trace(plan: ShellPlan, turned: float) -> void:
	var places: PackedVector2Array = PackedVector2Array()
	for place: Vector2 in PlanPacker.drawn_places(plan):
		places.append(place.rotated(turned))
	var at: Vector2 = _eyes.in_bowl(BenchGeometry.Layer.PLATE, places[0])
	await _hands.move_to(at)
	await _hands.mouse(at, true)
	for index: int in places.size():
		var lifts: bool = index > 0 and places[index].distance_to(places[index - 1]) > LIFTED
		if lifts:
			await _hands.mouse(at, false)
		at = _eyes.in_bowl(BenchGeometry.Layer.PLATE, places[index])
		await _hands.move_to(at, not lifts)
		if lifts:
			await _hands.mouse(at, true)
	await _hands.mouse(at, false)


func _take_tool(tool: Catalogue.Tool) -> void:
	for turn: int in MOST_KEYS:
		if _view().tool == tool:
			break
		await _hands.key(KEY_T)


## Picks tool and star up from the bench with the mouse on the second evening, by keys on
## the others.
func _choose(tool: Catalogue.Tool, layer: BenchGeometry.Layer, kind: int) -> void:
	if _story().evening == 1:
		var shelf: BenchShelf = _view().shelf
		for place: Vector3 in [shelf.place_of_tool(tool), shelf.place_of_kind(kind)]:
			await _hands.move_to(_eyes.on_bench(place))
			await _hands.wait(0.2)
			await _hands.click(_eyes.on_bench(place))
		if _view().tool != tool or _view().kind != kind:
			_eyes.fail("%s: the shelf did not give what the hand took" % _name)
	await _take_tool(tool)
	for turn: int in MOST_KEYS:
		if _view().kind == kind:
			break
		await _hands.key(KEY_C)
	for turn: int in BenchGeometry.LAYERS:
		if BenchGeometry.layer_for(_view().tool, _view().layer) == layer:
			break
		await _hands.key(KEY_R)
	if _view().tool != tool or _view().kind != kind:
		_eyes.fail("%s: the hand does not hold what it took" % _name)


## Goes round with the button held until the bowl takes no more, or only over its slices.
func _sweep(tool: Catalogue.Tool, layer: BenchGeometry.Layer, slice: int) -> void:
	# Moulds lie on the plate, above the layer that the plan names.
	var on: BenchGeometry.Layer = BenchGeometry.layer_for(tool, layer)
	for circle: int in range(PlanPacker.CIRCLES - 1, -1, -1):
		if tool == Catalogue.Tool.RING and circle != RING_CIRCLE:
			continue
		var away: float = float(circle) * PlanPacker.CIRCLE
		var steps: int = maxi(ceili(away * 34.0), 1)
		if slice != ShellPlan.NOTHING:
			steps = PlanPacker.STEPS
		var at: Vector2 = Vector2.ZERO
		var is_down: bool = false
		for step: int in steps:
			var turn: float = float(step) / float(steps)
			var is_ours: bool = PlanPacker.is_swept(turn, away, slice)
			if is_down and not is_ours:
				await _hands.mouse(at, false)
			at = _eyes.in_bowl(on, Vector2.from_angle(TAU * turn) * away)
			await _hands.move_to(at, is_down and is_ours)
			if is_ours and not is_down:
				await _hands.mouse(at, true)
			is_down = is_ours
		if is_down:
			await _hands.mouse(at, false)
		if circle == 5:
			await _shoot("laying")


func _pour_charge(plan: ShellPlan) -> void:
	await _hands.wait(0.4)
	await _pour_to(plan.charge)
	if _view().state.helped > 0 and _view().state.design.charge > plan.charge + 0.03:
		await _take_out(plan.charge)
	await _shoot("charge")
	await _hands.key(KEY_ENTER)
	await _step(BenchState.Step.CLOSE)


## Holds the button until the bowl has it. The brass scale stops the scoop at every mark, then it
## takes another press.
func _pour_to(wanted: float) -> void:
	var middle: Vector2 = _eyes.window_middle()
	await _hands.move_to(middle)
	var is_enough: Callable = func() -> bool: return _view().state.design.charge >= wanted - 0.01
	for press: int in ChargeStep.MARKS.size() + 1:
		if is_enough.call():
			return
		await _hands.mouse(middle, true)
		var from: float = _view().state.design.charge
		var stopped: Callable = func() -> bool: return is_enough.call() or _stands_on_mark(from)
		if not await _hands.until(stopped, PlayerEyes.PATIENCE):
			break
		await _hands.mouse(middle, false)
	if not is_enough.call():
		_eyes.fail("%s: the charge does not pour" % _name)


## Somebody has added a scoop. By handfuls below the mark, and then up to it again.
func _take_out(wanted: float) -> void:
	await _shoot("too_much")
	for handful: int in 12:
		if _view().state.design.charge <= wanted:
			break
		await _hands.key(KEY_X)
	await _pour_to(wanted)


## from: what was in the bowl when the scoop began.
func _stands_on_mark(from: float) -> bool:
	var charge: float = _view().state.design.charge
	return _view().has_scale() and ChargeStep.mark_between(from, charge + 0.001) > 0.0


func _close(plan: ShellPlan) -> void:
	await _hands.wait(0.8)
	if plan.turned and not await _hands.click_button(_eyes.game(), "BENCH_TURN_PLATE"):
		_eyes.fail("%s: the plate cannot be turned" % _name)
	await _shoot("close")
	var closed: Callable = func() -> bool: return _view().state.step != BenchState.Step.CLOSE
	await _hands.hold_key(KEY_SPACE, closed, PlayerEyes.PATIENCE)
	if not _view().state.has_belt:
		await _step(BenchState.Step.WRAP)


func _wrap() -> void:
	await _hands.wait(0.7)
	if _view().state.step != BenchState.Step.WRAP:
		return
	var middle: Vector2 = _eyes.window_middle()
	await _hands.mouse(middle, true)
	var side: float = 1.0
	for turn: int in 400:
		if _view().state.design.wraps >= ShellDesign.MAX_WRAPS:
			break
		await _hands.move_to(middle + Vector2(side * middle.x * 0.25, 0.0), true)
		side = -side
		if turn == 12:
			await _shoot("wrap")
	await _hands.mouse(middle, false)
	await _hands.key(KEY_ENTER)
	if _view().state.has_clock or _view().state.twist.has_cut_fuse():
		return
	await _step(BenchState.Step.FUSE)


## The keys make the fuse a little longer or shorter.
func _cut(plan: ShellPlan) -> void:
	await _hands.wait(0.5)
	if _view().state.step == BenchState.Step.READY and not _view().state.twist.has_cut_fuse():
		if absf(plan.fuse - _view().state.design.fuse) < 0.03:
			return
		if not await _hands.click_button(_eyes.game(), BenchState.STEP_KEYS[BenchState.Step.FUSE]):
			_eyes.fail("%s: the fuse cannot be opened again" % _name)
	if _view().state.twist.has_cut_fuse():
		await _step(BenchState.Step.READY)
		return
	for turn: int in MOST_KEYS:
		var off: float = plan.fuse - _view().state.design.fuse
		if absf(off) < 0.03:
			break
		await _hands.key(KEY_C if off > 0.0 else KEY_V)
	await _shoot("fuse")
	await _hands.key(KEY_ENTER)
	await _step(BenchState.Step.READY)


func _step(step: BenchState.Step) -> void:
	var there: Callable = func() -> bool: return _view().state.step == step
	if not await _hands.until(there, SOON):
		_eyes.fail("%s: bench is at %d, wanted %d" % [_name, _view().state.step, step])
