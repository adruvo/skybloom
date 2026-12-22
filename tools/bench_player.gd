class_name BenchPlayer
extends RefCounted
## Packs the plan of the solver on the bench with real input: buys, chooses, sweeps, pours,
## turns, wraps, cuts. Proves that a hand can make what the solver found.

## Longest answer to a key.
const SOON: float = 4.0
const MOST_KEYS: int = 80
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
	var plan: SolverBot.Plan = SolverBot.best_plan(wish, _story())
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
func _supply(plan: SolverBot.Plan, wish: Wish) -> void:
	var design: ShellDesign = SolverBot.pack(plan, wish).design
	var bags: Dictionary[int, int] = SolverBot.bags_for(design, wish, _story())
	var buys_casing: bool = wish.old_shell == null
	buys_casing = buys_casing and _story().stock.casing_count(plan.casing) == 0
	if bags.is_empty() and not buys_casing:
		return
	await _hands.key(KEY_B)
	await _hands.wait(0.6)
	var store: ShopOverlay = _eyes.game().find_child("ShopOverlay", true, false)
	if store == null:
		_eyes.fail("the store does not answer")
		return
	for kind: int in bags:
		for bag: int in bags[kind]:
			await _buy(store.view.good_of(kind, StoreGood.Shelf.STARS))
	if buys_casing:
		await _buy(store.view.good_of(plan.casing, StoreGood.Shelf.CASINGS))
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


func _take_casing(plan: SolverBot.Plan) -> void:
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


func _fill(plan: SolverBot.Plan) -> void:
	if plan.count > 0:
		await _choose(Catalogue.Tool.HAND, BenchGeometry.Layer.PLATE, plan.kind)
		for index: int in plan.count:
			var place: Vector2 = SolverBot.circle_place(index, plan.count)
			await _hands.click(_eyes.in_bowl(BenchGeometry.Layer.PLATE, place))
	else:
		if plan.inner != SolverBot.NOTHING and not plan.mixed:
			await _choose(Catalogue.Tool.POUR, plan.inner_layer, plan.inner)
			await _sweep(Catalogue.Tool.POUR, plan.inner_layer, SolverBot.NOTHING)
		await _choose(plan.tool, plan.layer, plan.kind)
		var on: BenchGeometry.Layer = BenchGeometry.layer_for(plan.tool, plan.layer)
		await _hands.move_to(_eyes.in_bowl(on, Vector2(0.8, 0.0)))
		await _hands.wait(0.2)
		await _shoot("ghosts")
		await _sweep(plan.tool, plan.layer, 0 if plan.mixed else SolverBot.NOTHING)
	if plan.inner != SolverBot.NOTHING and plan.mixed:
		await _choose(plan.tool, plan.layer, plan.inner)
		await _sweep(plan.tool, plan.layer, 1)
	await _hands.wait(0.2)
	await _shoot("stars")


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
	for turn: int in MOST_KEYS:
		if _view().tool == tool:
			break
		await _hands.key(KEY_T)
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
	for circle: int in range(SolverBot.CIRCLES - 1, -1, -1):
		if tool == Catalogue.Tool.RING and circle != RING_CIRCLE:
			continue
		var away: float = float(circle) * SolverBot.CIRCLE
		var steps: int = maxi(ceili(away * 34.0), 1)
		if slice != SolverBot.NOTHING:
			steps = SolverBot.STEPS
		var at: Vector2 = Vector2.ZERO
		var is_down: bool = false
		for step: int in steps:
			var turn: float = float(step) / float(steps)
			var is_ours: bool = slice == SolverBot.NOTHING or SolverBot.slice_of(turn) == slice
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


func _pour_charge(plan: SolverBot.Plan) -> void:
	await _hands.wait(0.4)
	var middle: Vector2 = _eyes.window_middle()
	await _hands.move_to(middle)
	if plan.charge > 0.0:
		await _hands.mouse(middle, true)
		var poured: Callable = func() -> bool:
			return _view().state.design.charge >= plan.charge - 0.01
		if not await _hands.until(poured, PlayerEyes.PATIENCE):
			_eyes.fail("%s: the charge does not pour" % _name)
		await _shoot("charge")
		await _hands.mouse(middle, false)
	await _hands.key(KEY_ENTER)
	await _step(BenchState.Step.CLOSE)


func _close(plan: SolverBot.Plan) -> void:
	await _hands.wait(0.8)
	if plan.turned and not await _hands.click_button(_eyes.game(), "BENCH_TURN_PLATE"):
		_eyes.fail("%s: the plate cannot be turned" % _name)
	await _shoot("close")
	var closed: Callable = func() -> bool: return _view().state.step != BenchState.Step.CLOSE
	await _hands.hold_key(KEY_SPACE, closed, PlayerEyes.PATIENCE)
	await _step(BenchState.Step.WRAP)


func _wrap() -> void:
	await _hands.wait(0.7)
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
	await _step(BenchState.Step.FUSE)


## The keys make the fuse a little longer or shorter.
func _cut(plan: SolverBot.Plan) -> void:
	await _hands.wait(0.5)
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
