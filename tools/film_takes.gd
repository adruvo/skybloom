class_name FilmTakes
extends RefCounted
## The takes themselves, see film.gd.

const HEART: String = "ADA_SCHOOL"
## Later in the story there is a casing with more room for the same heart.
const HEART_EVENING: String = "ADA_CLASS"
const HEART_STARS: int = 42
## How much of the picture a single bloom fills in a film, compared with the game.
const CLOSER: float = 0.55
## A shell with several colours and everything the bench has to offer.
const CRAFT: String = "HOLM_MORTAR"
const ASKING: PackedStringArray = ["EDVIN_FLARE", "ANSELM_WILLOW", "CASIMIR_HAND"]
## Stars of the heart that the hand still lays while we look.
const LAST_STARS: int = 14
const HEART_REACH: float = 0.8
## Everything in the store, a little bit of it at home.
const STOCKED: int = 60
const NAME_FROM_ONE: int = 8
const LONGEST: float = 200.0
## Seconds after which the sweep of the bench player has filled half of the bowl.
const SWEPT: float = 3.4
## The shell of the box that flies while we look, and where the replay is watched from.
const FLOWN: int = 28
const FROM_THE_WATER: Array = [Vector3(-70.0, 3.0, -150.0), -28.0, 27.0, 70.0]
const REPLAYED: PackedFloat32Array = [25.0, 52.0, 66.0]
## Seconds of a show that are worth filming. In between the time runs faster.
const WORTH: Dictionary[String, Array] = {
	"MIDSUMMER": [Vector2(26.0, 36.0), Vector2(98.0, 126.0)],
	"LONGEST_NIGHT": [Vector2(30.0, 38.0), Vector2(76.0, 95.0)],
	"FIRST_LIGHT": [Vector2(20.0, 30.0), Vector2(46.0, 66.0)],
}
const HURRY: float = 6.0

var eyes: PlayerEyes

var _hands: PlayerHands
var _mark: Callable
var _still: Callable


func _init(hands: PlayerHands, mark: Callable, still: Callable) -> void:
	_hands = hands
	_mark = mark
	_still = still
	eyes = PlayerEyes.new(hands, _seen)


func play(take: String) -> void:
	match take:
		"heart":
			await _heart()
		"ada":
			await _ada()
		"craft":
			await _craft()
		"people":
			await _people()
		"store":
			await _store()
		"board":
			await _board()
		"show":
			await _show("MIDSUMMER")
		"ice":
			await _show("LONGEST_NIGHT")
		"bay":
			await _bay()
		"demo":
			await _demo()
		"plates":
			await FilmPlates.new(eyes.tree, _still).take(_heart_bloom())


## The bot of the week tells what it sees; here every one of its pictures is a place to cut.
func _seen(what: String) -> void:
	_mark.call(what)
	if what == "craft_ghosts":
		_look_into_the_sweep()
	await _still.call(what)


## The bowl half full, while the hand is still at it.
func _look_into_the_sweep() -> void:
	await _wait(SWEPT)
	await _still.call("craft_sweep")


func _wait(seconds: float) -> void:
	await _hands.wait(seconds)


## The game on the evening of a commission, everybody before it answered as the known plans do.
func _open(id: String, phase: Campaign.Phase) -> Game:
	var story: Campaign = _story_until(id)
	story.phase = phase
	return await _enter(story)


func _story_until(id: String) -> Campaign:
	var story: Campaign = Campaign.new()
	for evening: int in Calendar.size():
		story.evening = evening
		if Calendar.show_of(evening) == id:
			break
		var visits: PackedStringArray = Calendar.visits(evening)
		if visits.has(id):
			story.visit = visits.find(id)
			break
		for before: String in visits:
			var plan: ShellPlan = KnownPlans.of(before)
			var design: ShellDesign = PlanPacker.pack(plan, Wishes.find(before)).design
			story.recipes.append(Recipe.new(before, design, 1.0))
			story.verdicts[before] = Verdict.new()
	story.money = 640
	story.reputation = story.recipes.size() * NAME_FROM_ONE
	for kind: int in Catalogue.kinds(story.evening):
		story.stock.add_stars(kind, STOCKED + (kind % 7) * STOCKED)
	for casing: int in Catalogue.casings(story.evening):
		story.stock.add_casings(casing, 2)
	for good: int in Goods.on_sale(story.evening, story.goods):
		if Till.is_trusted(story, Till.Shelf.GOODS, good):
			story.goods.append(Goods.name_of(good))
	return story


func _enter(story: Campaign) -> Game:
	# A game that is left writes its own story down, so it has to be gone before the next one.
	if eyes.tree.current_scene is Game:
		SceneRouter.go_to_menu()
		await SceneRouter.scene_changed
	Save.data = SaveMigrations.defaults()
	Save.data["story"] = story.to_dict()
	SceneRouter.go_to_game()
	await SceneRouter.scene_changed
	await _wait(1.6)
	return eyes.game()


## The heart with its last stars missing, which the hand then lays one by one.
func _heart() -> void:
	var game: Game = await _open(HEART_EVENING, Campaign.Phase.BENCH)
	var state: BenchState = game.campaign.bench
	state.choose_casing(Casings.Id.SIX)
	state.advance()
	await _wait(1.6)
	var view: BenchView = eyes.view()
	var kind: int = PlanPacker.pack(KnownPlans.of(HEART)).design.lower_kinds[0]
	view.choose_kind(kind)
	view.choose_tool(Catalogue.Tool.HAND)
	view.choose_layer(BenchGeometry.Layer.PLATE)
	(game.stage as BenchStage).hud.modulate.a = 0.0
	var camera: Camera3D = view.get_viewport().get_camera_3d()
	camera.look_at(view.to_global(view.centre()))
	camera.fov = 25.0
	var order: PackedVector2Array = _heart_places()
	var first: int = order.size() - LAST_STARS
	for index: int in first:
		state.lay(Catalogue.Tool.HAND, BenchGeometry.Layer.PLATE, order[index], kind)
	await _hands.move_to(eyes.in_bowl(BenchGeometry.Layer.PLATE, order[first - 1]))
	await _wait(1.0)
	_mark.call("lay")
	for index: int in range(first, order.size()):
		await _glide(order[index - 1], order[index])
		await _hands.click(eyes.in_bowl(BenchGeometry.Layer.PLATE, order[index]))
	_mark.call("laid")
	await _still.call("heart_laid")
	await _wait(1.2)
	await _fly(game, _heart_bloom(), "heart")


func _heart_bloom() -> Bloom:
	var design: ShellDesign = ShellDesign.new()
	design.casing = Casings.Id.SIX
	design.charge = 0.55
	design.wraps = ShellDesign.MAX_WRAPS
	var kind: int = PlanPacker.pack(KnownPlans.of(HEART)).design.lower_kinds[0]
	for place: Vector2 in _heart_places():
		design.lower.append(BenchGeometry.on_layer(BenchGeometry.Layer.PLATE, place))
		design.lower_kinds.append(kind)
	return BloomBuilder.build(design)


## The outline once round from the notch, the stars at the same distance from each other.
func _heart_places() -> PackedVector2Array:
	var line: PackedVector2Array = PackedVector2Array()
	var run: PackedFloat32Array = PackedFloat32Array([0.0])
	for step: int in 801:
		line.append(BloomShape.figure_point(BloomShape.Id.HEART, float(step) / 800.0))
		if step > 0:
			run.append(run[step - 1] + line[step].distance_to(line[step - 1]))
	var result: PackedVector2Array = PackedVector2Array()
	for star: int in HEART_STARS:
		var at: int = run.bsearch(run[-1] * float(star) / float(HEART_STARS))
		result.append(line[at] * HEART_REACH)
	return result


## Sends one shell up with nothing on the picture and waits until it is gone.
func _fly(game: Game, bloom: Bloom, name: String) -> void:
	game.stage.visible = false
	game.world.go("crowd", true)
	var view: BenchView = eyes.view()
	view.process_mode = Node.PROCESS_MODE_DISABLED
	view.visible = false
	for tool_name: String in Workshop.TOOLS:
		view.hide_part(tool_name)
	await _wait(1.0)
	var burst: float = game.world.launch_wish(game.campaign.wish(), bloom, 0.4)
	_mark.call(name + "_launch")
	await _wait(burst - 0.6)
	var camera: Camera3D = eyes.world().rig.camera
	camera.fov *= CLOSER
	camera.look_at(Bay.mortar(1, 3) + bloom.burst_point)
	await _wait(0.6)
	_mark.call(name + "_burst")
	await _wait(1.1)
	await _still.call(name + "_sky")
	await _wait(bloom.duration + 1.5)


func _glide(from: Vector2, to: Vector2) -> void:
	for step: int in 3:
		var at: Vector2 = from.lerp(to, float(step + 1) / 3.0)
		await _hands.move_to(eyes.in_bowl(BenchGeometry.Layer.PLATE, at))


func _ada() -> void:
	var game: Game = await _open(HEART, Campaign.Phase.VISIT)
	await _listen(game, "ada")
	await eyes.expect(Campaign.Phase.BENCH)
	var wish: Wish = game.campaign.wish()
	game.campaign.bench.load_design(PlanPacker.pack(KnownPlans.of(HEART), wish).design)
	await _wait(2.0)
	await _seen("ada_ready")
	game.campaign.deliver()
	await eyes.expect(Campaign.Phase.REACTION)
	_mark.call("ada_flight")
	await _wait(1.0)
	await eyes.flight("ada_heart")
	await _until_speech(game)
	_mark.call("ada_thanks")
	await _listen(game, "ada_thanks")


## Lets somebody say every line to its end. Every line is a place to cut.
func _listen(game: Game, name: String) -> void:
	var phase: Campaign.Phase = game.campaign.phase
	while game.campaign.phase == phase:
		var speech: SpeechBox = _speech_of(game)
		if speech == null:
			return
		var line: String = speech.current_line()
		_mark.call("%s_says_%s" % [name, line.get_slice("_", line.get_slice_count("_") - 1)])
		while speech.is_speaking():
			await _wait(0.03)
		await _wait(0.8)
		var part: String = line.get_slice("_", line.get_slice_count("_") - 1).to_lower()
		await _still.call("%s_%s" % [name, part])
		await _wait(0.8)
		await _hands.key(KEY_ENTER)
		await _wait(0.12)


func _speech_of(game: Game) -> SpeechBox:
	var found: Array[Node] = game.stage.find_children("*", "SpeechBox", true, false)
	return null if found.is_empty() else found[0] as SpeechBox


func _until_speech(game: Game) -> void:
	var waited: float = 0.0
	while _speech_of(game) == null and waited < LONGEST:
		await _wait(0.05)
		waited += 0.05


func _craft() -> void:
	await _open(CRAFT, Campaign.Phase.BENCH)
	var player: BenchPlayer = BenchPlayer.new(eyes)
	await player.pack("craft")


func _people() -> void:
	for id: String in ASKING:
		var game: Game = await _open(id, Campaign.Phase.VISIT)
		await _listen(game, id.get_slice("_", 0).to_lower())


func _store() -> void:
	await _open("INES_LIGHTS", Campaign.Phase.SHOP)
	_mark.call("store")
	for step: int in 9:
		await _hands.key(KEY_RIGHT)
		await _wait(0.5)
		await _still.call("store_%d" % step)
	_mark.call("store_end")


func _board() -> void:
	var game: Game = await _open("LONGEST_NIGHT", Campaign.Phase.SHOW_PLAN)
	_mark.call("board")
	var player: ShowPlayer = ShowPlayer.new(eyes)
	await player.compose(game.stage as PlanStage)
	_mark.call("board_full")
	await _wait(0.6)
	await _still.call("board")


func _show(id: String) -> void:
	var story: Campaign = _story_until(id)
	story.phase = Campaign.Phase.SHOW_PLAN
	story.programme = story.new_programme()
	ShowComposer.compose(story.programme, story.show_recipes())
	var game: Game = await _enter(story)
	while game.campaign.phase == Campaign.Phase.SHOW_PLAN:
		await _hands.click_button(game, "PLAN_FIRE")
		await _wait(1.0)
	await eyes.expect(Campaign.Phase.SHOW_RUN)
	_mark.call("show")
	var stage: ShowStage = game.stage
	var pictures: int = 0
	while game.campaign.phase == Campaign.Phase.SHOW_RUN:
		var now: float = stage.run.time
		var is_worth: bool = WORTH[id].any(func(part: Vector2) -> bool: return _is_in(part, now))
		Engine.time_scale = 1.0 if is_worth else HURRY
		var next: ShowRun.Shot = stage.run.next()
		if next != null and now >= next.due - 0.01 * Engine.time_scale:
			_press_fire()
		if is_worth and now >= float(pictures) * 2.0:
			pictures = floori(now * 0.5)
			_mark.call("at_%d" % (pictures * 2))
			await _still.call("%s_%03d" % [id.to_lower(), pictures * 2])
			pictures += 1
		await eyes.tree.process_frame
	Engine.time_scale = 1.0


static func _is_in(part: Vector2, moment: float) -> bool:
	return moment >= part.x and moment <= part.y


func _press_fire() -> void:
	for down: bool in [true, false]:
		var event: InputEventKey = InputEventKey.new()
		event.keycode = KEY_SPACE
		event.physical_keycode = KEY_SPACE
		event.pressed = down
		Input.parse_input_event(event)


## Only what the demo has: its first week and the night at the end of it.
func _demo() -> void:
	await _open("ANSELM_WILLOW", Campaign.Phase.BENCH)
	await BenchPlayer.new(eyes).pack("demo")
	await _open("INES_FERRY", Campaign.Phase.SHOP)
	await _still.call("demo_store")
	var game: Game = await _open("FIRST_LIGHT", Campaign.Phase.SHOW_PLAN)
	await ShowPlayer.new(eyes).compose(game.stage as PlanStage)
	_mark.call("demo_board")
	await _wait(0.6)
	await _still.call("demo_board")
	await _show("FIRST_LIGHT")


## The bay after the story: the box of shells, one of them in the air, a night from the water.
func _bay() -> void:
	var story: Campaign = LastShow.story()
	Save.data = SaveMigrations.defaults()
	Save.data["story"] = story.to_dict()
	Save.data["bay"] = OpenBay.opened_by(story, {})
	SceneRouter.go_to_bay()
	await SceneRouter.scene_changed
	await _wait(2.0)
	var stage: BayStage = eyes.game().stage
	_mark.call("bay")
	stage.box.cards.picked.emit(FLOWN)
	await _wait(4.4)
	await _still.call("bay_box")
	var bay: OpenBay = eyes.game().campaign
	bay.change_night(Shows.Place.PIER, 1, 5, 3)
	ShowComposer.compose(bay.programme, bay.show_recipes())
	bay.keep_night()
	var replay: Replay = Replay.new(eyes.world(), ShowTape.of_night(bay.book.nights[0]))
	eyes.game().open_overlay(replay)
	var camera: FreeCamera = replay.camera
	camera.place = FROM_THE_WATER[0]
	camera.turn = FROM_THE_WATER[1]
	camera.tilt = FROM_THE_WATER[2]
	camera.view = FROM_THE_WATER[3]
	for moment: float in REPLAYED:
		replay._go_to(moment)
		_mark.call("replay_%d" % int(moment))
		await _wait(3.0)
		await _still.call("replay_%d" % int(moment))
	_mark.call("replay_end")
