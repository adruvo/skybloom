class_name WeekPlayer
extends RefCounted
## Plays the first week from the menu to the end with real input. The shells it packs are
## the ones the solver found, so it also proves that a hand can make them. It cannot say
## whether that is fun.

signal shot_wanted(label: String)

const PATIENCE: float = 40.0
## Longest answer to a key.
const SOON: float = 4.0
const GOLDEN: float = 2.399963

var failures: PackedStringArray = PackedStringArray()

var _hands: PlayerHands
var _tree: SceneTree
var _shot: Callable


func _init(hands: PlayerHands, shot: Callable) -> void:
	_hands = hands
	_tree = hands.get_tree()
	_shot = shot


func play() -> void:
	for evening: int in Week.EVENINGS.size():
		await _expect(Campaign.Phase.PAGE)
		await _hands.wait(1.4)
		await _shot.call("page_%d" % (evening + 1))
		await _hands.key(KEY_ENTER)
		if evening == Week.SHOW_EVENING:
			break
		for visit: int in Week.visits(evening).size():
			await _visit(evening, visit)
			if not failures.is_empty():
				return
		await _shop(evening)
		if not failures.is_empty():
			return
	await _show()


func _visit(evening: int, visit: int) -> void:
	await _expect(Campaign.Phase.VISIT)
	var name: String = _campaign().wish().id.to_lower()
	await _hands.wait(1.6)
	await _shot.call(name + "_visit")
	var turn: int = 0
	while _campaign().phase == Campaign.Phase.VISIT and turn < 20:
		turn += 1
		# Alternate the devices: every one has to work.
		if visit == 0:
			await _hands.key(KEY_ENTER)
		else:
			await _hands.pad(JOY_BUTTON_A)
		await _hands.wait(0.15)
	await _pack(evening, name)
	await _react(name)


func _pack(evening: int, name: String) -> void:
	await _expect(Campaign.Phase.BENCH)
	await _hands.wait(1.3)
	var plan: SolverBot.Plan = SolverBot.best_plan(_campaign().wish(), evening)
	if evening == 1:
		await _hands.key(KEY_N)
		await _hands.wait(0.3)
		await _shot.call(name + "_notebook")
		await _hands.key(KEY_N)
		await _hands.wait(0.3)
	await _supply(plan)
	while _view().state.design.casing != plan.casing:
		var before: int = _view().state.design.casing
		await _hands.key(KEY_C)
		if _view().state.design.casing == before:
			_fail("casing %d cannot be chosen" % plan.casing)
			return
	await _hands.wait(0.5)
	await _shot.call(name + "_casing")
	await _hands.key(KEY_ENTER)
	await _hands.wait(0.5)
	await _choose(plan, evening)
	await _sweep(plan, name)
	await _hands.key(KEY_ENTER)
	await _step(BenchState.Step.CHARGE)
	if not failures.is_empty():
		return
	await _hands.wait(0.4)
	await _hands.move_to(_window_middle())
	await _hands.mouse(_window_middle(), true)
	while failures.is_empty() and _view().state.design.charge < plan.charge:
		await _hands.wait(0.03)
	await _shot.call(name + "_charge")
	await _hands.mouse(_window_middle(), false)
	await _hands.key(KEY_ENTER)
	await _step(BenchState.Step.CLOSE)
	await _hands.wait(0.8)
	await _shot.call(name + "_close")
	var closed: Callable = func() -> bool: return _view().state.step != BenchState.Step.CLOSE
	await _hands.hold_key(KEY_SPACE, closed, PATIENCE)
	await _step(BenchState.Step.WRAP)
	await _wrap(name)
	await _hands.key(KEY_ENTER)
	await _step(BenchState.Step.FUSE)
	await _hands.wait(0.5)
	await _shot.call(name + "_fuse")
	await _hands.key(KEY_ENTER)
	await _step(BenchState.Step.READY)
	await _hands.wait(0.6)
	await _shot.call(name + "_ready")
	await _hands.pad(JOY_BUTTON_A)
	await _hands.wait(0.3)
	await _flight(name + "_test")
	await _hands.wait(0.8)
	await _shot.call(name + "_after_test")
	if not await _hands.click_button(_game(), "READY_DELIVER"):
		_fail("no way to hand the shell over")


## Picks tool and star up from the bench with the mouse on odd evenings, by keys on the others.
func _choose(plan: SolverBot.Plan, evening: int) -> void:
	if evening % 2 == 1:
		var shelf: BenchShelf = _view().shelf
		for place: Vector3 in [shelf.place_of_tool(plan.tool), shelf.place_of_kind(plan.kind)]:
			await _hands.move_to(_seen_at(place))
			await _hands.wait(0.2)
			await _hands.click(_seen_at(place))
		if _view().tool != plan.tool or _view().kind != plan.kind:
			_fail("the shelf did not give what the hand took")
			return
	for turn: int in 40:
		if _view().tool == plan.tool:
			break
		await _hands.key(KEY_T)
	for turn: int in 40:
		if _view().kind == plan.kind:
			break
		await _hands.key(KEY_C)
	for turn: int in 8:
		if BenchState.tool_layer(_view().tool, _view().layer) == plan.layer:
			break
		await _hands.key(KEY_R)


## Goes round with the button held until the bowl takes no more.
func _sweep(plan: SolverBot.Plan, name: String) -> void:
	var start: Vector2 = _on_screen(plan.layer, Vector2(0.8, 0.0))
	await _hands.move_to(start)
	await _hands.wait(0.2)
	await _shot.call(name + "_ghosts")
	await _hands.mouse(start, true)
	for circle: int in range(8, -1, -1):
		var away: float = float(circle) * 0.115
		if plan.tool == Catalogue.Tool.RING and circle != 7:
			continue
		var steps: int = maxi(ceili(away * 34.0), 1)
		for step: int in steps + 1:
			var way: Vector2 = Vector2.from_angle(TAU * float(step) / float(steps)) * away
			await _hands.move_to(_on_screen(plan.layer, way), true)
		if circle == 5:
			await _shot.call(name + "_laying")
	await _hands.mouse(_on_screen(plan.layer, Vector2.ZERO), false)
	await _hands.wait(0.2)
	await _shot.call(name + "_stars")


func _wrap(name: String) -> void:
	await _hands.wait(0.7)
	var middle: Vector2 = _window_middle()
	await _hands.mouse(middle, true)
	var side: float = 1.0
	for turn: int in 400:
		if _view().state.design.wraps >= ShellDesign.MAX_WRAPS:
			break
		await _hands.move_to(middle + Vector2(side * middle.x * 0.25, 0.0), true)
		side = -side
		if turn == 12:
			await _shot.call(name + "_wrap")
	await _hands.mouse(middle, false)


## Waits for the burst and takes pictures of the bloom.
func _flight(label: String) -> void:
	var flights: Array[Flight] = _world().bay.sky.flights()
	if flights.is_empty():
		_fail("nothing flies in %s" % label)
		return
	var burst: float = flights[-1].launched + flights[-1].bloom.burst_at
	var family: int = StarKind.family(flights[-1].bloom.kinds[0])
	var share: float = 0.32 * StarFamilies.number(family, "burn")
	while _world().now() < burst + maxf(share, 0.9):
		await _hands.wait(0.03)
	await _shot.call(label)
	var stage: BenchStage = _game().stage as BenchStage
	while stage != null and stage.is_flying():
		await _hands.wait(0.05)


func _react(name: String) -> void:
	await _expect(Campaign.Phase.REACTION)
	await _hands.wait(0.3)
	await _flight(name + "_flight")
	var speech: SpeechBox = null
	var waited: float = 0.0
	while speech == null and waited < PATIENCE:
		await _hands.wait(0.1)
		waited += 0.1
		speech = _find_speech()
	await _hands.wait(1.7)
	await _shot.call(name + "_reaction")
	var verdict: Verdict = _campaign().verdicts[_campaign().wish().id]
	print("PLAYED %s: %.2f %s" % [name, verdict.total, Verdict.Mood.keys()[verdict.mood()]])
	if verdict.mood() != Verdict.Mood.MOVED:
		_fail("%s was only %.2f" % [name, verdict.total])
	var turn: int = 0
	while _campaign().phase == Campaign.Phase.REACTION and turn < 40:
		turn += 1
		if speech.current_line().ends_with("LEAVE") and not speech.is_speaking():
			await _shot.call(name + "_verdict")
		await _hands.key(KEY_ENTER)
		await _hands.wait(0.1)


func _shop(evening: int) -> void:
	await _expect(Campaign.Phase.SHOP)
	await _hands.wait(1.5)
	await _hands.key(KEY_UP)
	await _shot.call("shop_%d" % (evening + 1))
	await _hands.click_button(_game(), "SHOP_LEAVE")


## Calls the store when the shelf does not hold what the plan needs.
func _supply(plan: SolverBot.Plan) -> void:
	var stock: Stock = _campaign().stock
	var need: int = Casings.capacity(plan.casing)
	if stock.casing_count(plan.casing) > 0 and stock.star_count(plan.kind) >= need:
		return
	await _hands.key(KEY_B)
	await _hands.wait(0.4)
	var store: ShopOverlay = _game().find_child("ShopOverlay", true, false)
	if store == null:
		_fail("the store does not answer")
		return
	await _shot.call("store_%s" % _campaign().wish().id.to_lower())
	while stock.star_count(plan.kind) < need:
		if not await _buy(store.panel.row_of(plan.kind, false)):
			break
	if stock.casing_count(plan.casing) == 0:
		await _buy(store.panel.row_of(plan.casing, true))
	await _hands.key(KEY_ESCAPE)
	await _hands.wait(0.3)


func _buy(row: ShopRow) -> bool:
	var before: int = _campaign().money
	row.buy_button().grab_focus()
	await _hands.wait(0.1)
	await _hands.key(KEY_ENTER)
	if _campaign().money == before:
		_fail("cannot afford what the wish needs")
		return false
	return true


func _show() -> void:
	await _expect(Campaign.Phase.SHOW_PLAN)
	await _hands.wait(1.2)
	await _shot.call("plan_empty")
	var stage: PlanStage = _game().stage
	await _compose(stage.board)
	await _shot.call("plan_full")
	await _hands.key(KEY_HOME)
	if not await _hands.click_button(_game(), "PLAN_FIRE"):
		_fail("the show does not start")
		return
	await _expect(Campaign.Phase.SHOW_RUN)
	await _fire()
	await _expect(Campaign.Phase.SHOW_RESULT)
	await _hands.wait(1.5)
	await _shot.call("show_result")
	print("SHOW: %d of 100, paid %d" % [_campaign().show_score, _campaign().show_money])
	await _hands.key(KEY_ENTER)
	await _expect(Campaign.Phase.WEEK_END)
	await _hands.wait(1.4)
	await _shot.call("week_end")


## Clicks a programme onto the board: slow start, two themes, a pause, a finale.
func _compose(board: PlanBoard) -> void:
	var rows: Array[Array] = [
		[4.0, 0],
		[8.5, 3],
		[13.0, 1],
		[17.0, 4],
		[21.0, 2],
		[25.0, 5],
		[29.0, 0],
		[33.0, 3],
		[37.0, 1],
		[41.0, 5],
		[49.0, 4],
		[51.0, 2],
		[52.5, 5],
		[54.0, 4],
		[55.0, 2],
		[56.0, 5],
		[57.0, 4],
		[57.5, 2],
		[58.0, 3],
	]
	var mortar: int = 0
	for row: Array in rows:
		var at: float = row[0]
		var recipe: int = row[1]
		for turn: int in 8:
			if board.chosen == recipe:
				break
			await _hands.key(KEY_C)
		var screen: Transform2D = board.get_viewport().get_screen_transform()
		var spot: Vector2 = board.spot(at, mortar % 3)
		await _hands.click(screen * board.get_global_transform_with_canvas() * spot)
		mortar += 1
	print("PLANNED %d shells" % _campaign().programme.cues.size())


## Presses the button when a shell reaches the mark.
func _fire() -> void:
	var stage: ShowStage = _game().stage
	var pictures: Array[float] = [10.5, 26.5, 42.2, 53.5, 56.5, 58.4, 59.4]
	while _campaign().phase == Campaign.Phase.SHOW_RUN:
		var next: ShowRun.Shot = stage.run.next()
		if next != null and stage.run.time >= next.due - 0.03:
			await _hands.key(KEY_SPACE)
		if not pictures.is_empty() and stage.run.time >= pictures[0]:
			await _shot.call("show_%d" % int(pictures[0]))
			pictures.remove_at(0)
		await _tree.process_frame


func _game() -> Game:
	return _tree.current_scene as Game


func _campaign() -> Campaign:
	return _game().campaign


func _world() -> World:
	return _game().world


func _view() -> BenchView:
	var stage: BenchStage = _game().stage
	return stage.view


func _find_speech() -> SpeechBox:
	var found: Array[Node] = _game().stage.find_children("*", "SpeechBox", true, false)
	return null if found.is_empty() else found[0] as SpeechBox


func _window_middle() -> Vector2:
	return Vector2(DisplayServer.window_get_size()) * 0.5


## Window pixel over a place in the open bowl.
func _on_screen(layer: BenchGeometry.Layer, point: Vector2) -> Vector2:
	var view: BenchView = _view()
	return _seen_at(view.centre() + BenchGeometry.on_layer(layer, point) * view.bowl())


## A place on the bench in window pixels.
func _seen_at(place: Vector3) -> Vector2:
	var view: BenchView = _view()
	var at: Vector2 = view.get_viewport().get_camera_3d().unproject_position(view.to_global(place))
	return view.get_viewport().get_screen_transform() * at


func _expect(phase: Campaign.Phase) -> void:
	var there: Callable = func() -> bool:
		return _game() != null and _campaign().phase == phase and not SceneRouter.is_transitioning
	if not await _hands.until(there, PATIENCE):
		_fail("never reached %s" % Campaign.Phase.keys()[phase])


func _step(step: BenchState.Step) -> void:
	var there: Callable = func() -> bool: return _view().state.step == step
	if not await _hands.until(there, SOON):
		_fail("bench is at %d, wanted %d" % [_view().state.step, step])


func _fail(message: String) -> void:
	failures.append(message)
	printerr("WEEK FAIL: ", message)
