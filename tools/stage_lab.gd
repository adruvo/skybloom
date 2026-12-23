class_name StageLab
extends Node
## Screens of the running game on a chosen evening, for looking at. Started by the look lab.
##   bench      the bench from the first star to the fuse, first and last evening
##   rooms      workshop and store, first and last       scales    interface at 100 and 150 percent
##   boards     programme board and launch place of every show
##   faces      everybody as they stand after their shell
##   splash     the picture of the first seconds, written to assets/icon
##   ending     slips on the nail, a second try, the last morning and the end

## The commission with the longest slip: a photo lies next to the words.
const PHOTO_EVENING: int = 12
const OUT: String = "res://out/lab"
const SPLASH: String = "res://assets/icon/splash.png"
## The same picture without words and fireworks, which the menu shows until its bay is built.
const STILL: String = "res://assets/menu/menu_still.jpg"
const STILL_QUALITY: float = 0.92
const PEOPLE: PackedStringArray = [
	"marta",
	"twins",
	"edvin",
	"anselm",
	"ines",
	"signe",
	"holm",
	"birgit",
	"rasmus",
	"casimir",
	"torvald",
	"oda",
	"lene",
	"ada"
]

var language: String = "en"


func has(lab: String) -> bool:
	return lab in ["bench", "rooms", "scales", "boards", "ending", "splash", "faces"]


func run(lab: String) -> void:
	match lab:
		"bench":
			await _bench()
		"rooms":
			await _rooms()
		"scales":
			await _scales()
		"boards":
			await _boards()
		"ending":
			await _ending()
		"faces":
			await _faces()
		"splash":
			await _splash()


## The bench on the first evening while the bowl fills, and on the last ones with full shelves.
func _bench() -> void:
	for evening: int in [0, Calendar.size() - 2]:
		var room: Game = await _game_at(evening, Campaign.Phase.BENCH)
		var stage: BenchStage = room.stage
		var state: BenchState = room.campaign.bench
		if evening > 0:
			for kind: int in Catalogue.kinds(evening):
				room.campaign.stock.add_stars(kind, 60 + kind % 90)
			for casing: int in Catalogue.casings(evening):
				room.campaign.stock.add_casings(casing, 1)
			stage.view.restock()
			await _screen("bench_%d_casings" % evening)
			state.choose_casing(Casings.Id.SIX)
		state.advance()
		await get_tree().create_timer(1.0).timeout
		await _screen("bench_%d_empty" % evening)
		var kinds: Array[int] = stage.view.kinds
		for slot: Vector3 in BenchGeometry.slots(
			Catalogue.Tool.POUR, state.design.casing, BenchGeometry.Layer.OUTER, 0.0
		):
			var kind: int = kinds[0]
			if evening > 0:
				kind = kinds[floori(absf(slot.y) * 6.0) * 3 % kinds.size()]
			state.lay(Catalogue.Tool.HAND, BenchGeometry.Layer.OUTER, Vector2(slot.x, slot.z), kind)
		stage.view.choose_kind(kinds[kinds.size() - 1])
		if evening > 0:
			stage.view.choose_tool(Catalogue.Tool.RING)
			stage.view.step_folds(4)
		await get_tree().create_timer(2.0).timeout
		await _screen("bench_%d_stars" % evening)
		for step: String in ["charge", "close", "wrap", "fuse"]:
			if state.step == BenchState.Step.CLOSE:
				state.close()
			else:
				state.advance()
			if state.step == BenchState.Step.CHARGE:
				state.pour_charge(0.5)
			await get_tree().create_timer(1.4).timeout
			await _screen("bench_%d_%s" % [evening, step])
		room.free()


## The rooms that grow: first and last evening of the workshop, the store, the programme.
func _rooms() -> void:
	for evening: int in [0, Calendar.size() - 2]:
		var hatch: Game = await _game_at(evening, Campaign.Phase.VISIT)
		if evening > 0:
			_make_comfortable(hatch)
		await _screen("rooms_hatch_%d" % evening)
		hatch.world.go("room", true)
		hatch.stage.visible = false
		await _screen("rooms_bare_%d" % evening)
		hatch.free()
	for evening: int in [0, Calendar.size() - 2]:
		for phase: Campaign.Phase in [Campaign.Phase.PAGE, Campaign.Phase.SHOP]:
			var room: Game = await _game_at(evening, phase)
			var label: String = "store" if phase == Campaign.Phase.SHOP else "workshop"
			await _screen("rooms_%s_%d" % [label, evening])
			room.free()


## Everything the store sells for the room.
func _make_comfortable(room: Game) -> void:
	for comfort: int in Goods.TABLE.size():
		room.campaign.goods.append(Goods.name_of(comfort))
	room.world.workshop.furnishing.show_story(room.campaign)


func _faces() -> void:
	var world: World = World.new()
	add_child(world)
	for who: int in PEOPLE.size():
		world.welcome(PEOPLE[who])
		world.take_to_rail()
		world.customers_feel(Verdict.Mood.MOVED)
		world.turn_customer(who)
		await get_tree().create_timer(2.6).timeout
		await _screen("face_%s" % PEOPLE[who])


## The menu with nothing but its title, so that the game seems to be there at once, and the bay
## behind it alone.
func _splash() -> void:
	Settings.data.light_notice_seen = true
	Save.data = SaveMigrations.defaults()
	var scene: PackedScene = load("res://src/ui/main_menu/main_menu.tscn")
	var menu: Control = scene.instantiate()
	add_child(menu)
	var footer: CanvasItem = menu.find_child("Footer")
	footer.modulate.a = 0.0
	for part: CanvasItem in menu.find_child("Column").get_children():
		part.modulate.a = 1.0 if part.name == &"Title" else 0.0
	var skies: Array[Node] = menu.find_children("*", "MenuSky", true, false)
	var sky: MenuSky = skies[0]
	await sky.opened
	await get_tree().create_timer(1.0).timeout
	(await _picture()).save_png(ProjectSettings.globalize_path(SPLASH))
	menu.hide()
	var stars: Array[Node] = menu.find_children("*", "FireworkSky", true, false)
	var fireworks: FireworkSky = stars[0]
	fireworks.clear()
	(await _picture()).save_jpg(ProjectSettings.globalize_path(STILL), STILL_QUALITY)


func _picture() -> Image:
	for frame: int in 2:
		await RenderingServer.frame_post_draw
	var picture: Image = get_viewport().get_texture().get_image()
	picture.convert(Image.FORMAT_RGB8)
	return picture


## The programme board and the bay of every launch place, with a composed show.
func _boards() -> void:
	for evening: int in Calendar.size():
		if Calendar.show_of(evening).is_empty():
			continue
		var room: Game = await _game_at(evening, Campaign.Phase.SHOW_PLAN)
		var label: String = Calendar.show_of(evening).to_lower()
		await _screen("board_%s_empty" % label)
		ShowComposer.compose(room.campaign.programme, room.campaign.show_recipes())
		var stage: PlanStage = room.stage
		stage.board.changed.emit()
		await _screen("board_%s" % label)
		stage.visible = false
		for shot: String in ["pier", "crowd", "tip"]:
			room.world.go(shot, true)
			await _screen("place_%s_%s" % [label, shot])
		room.free()


## The screens with the most text, at the normal and at the biggest size of the interface.
func _scales() -> void:
	var last: int = Calendar.size() - 1
	var others: Dictionary[String, Campaign.Phase] = {
		"page": Campaign.Phase.PAGE,
		"show_plan": Campaign.Phase.SHOW_PLAN,
		"shop": Campaign.Phase.SHOP,
	}
	for scale: float in [1.0, SettingsData.UI_SCALE_MAX]:
		get_tree().root.content_scale_factor = scale
		var label: String = "scale_%d_" % roundi(scale * 100.0)
		var room: Game = await _game_at(last, Campaign.Phase.WEEK_END)
		await _screen(label + "last_morning")
		room.open_notebook()
		await _screen(label + "notebook")
		room.free()
		get_tree().paused = false
		await _scaled_bench(label)
		for screen: String in others:
			room = await _game_at(last, others[screen])
			await _screen(label + screen)
			room.free()
	get_tree().root.content_scale_factor = 1.0


## The bench with the longest slip, one with a photo, while stars are laid and at the end.
func _scaled_bench(label: String) -> void:
	for easy: bool in [false, true]:
		Settings.set_easy_font(easy)
		var letters: String = "easy_" if easy else ""
		var room: Game = await _game_at(PHOTO_EVENING, Campaign.Phase.BENCH)
		var state: BenchState = room.campaign.bench
		for kind: int in Catalogue.kinds(PHOTO_EVENING):
			room.campaign.stock.add_stars(kind, 60)
		(room.stage as BenchStage).view.restock()
		while state.step < BenchState.Step.STARS:
			state.advance()
		for index: int in 24:
			var place: Vector2 = Vector2.from_angle(float(index) * 2.4) * 0.85
			state.lay(
				Catalogue.Tool.HAND,
				BenchGeometry.Layer.OUTER,
				place,
				StarKind.pack(StarFamilies.Id.PEONY, StarColours.Id.WHITE)
			)
		await get_tree().create_timer(1.2).timeout
		await _screen(label + letters + "bench")
		state.advance()
		state.advance()
		await get_tree().create_timer(1.2).timeout
		await _screen(label + letters + "close")
		state.close()
		state.advance()
		state.advance()
		await get_tree().create_timer(1.2).timeout
		await _screen(label + letters + "ready")
		room.free()
	Settings.set_easy_font(false)


## The running game on an evening, with everything bought and everybody answered until then.
func _game_at(evening: int, phase: Campaign.Phase) -> Game:
	var story: Campaign = Campaign.new()
	story.money = 240
	for before: int in evening:
		for id: String in Calendar.visits(before):
			var number: int = story.recipes.size()
			story.verdicts[id] = Verdict.new()
			story.recipes.append(Recipe.new(id, _any_shell(number, before), 1.0))
	for kind: int in Catalogue.kinds(evening - 1):
		story.stock.add_stars(kind, Catalogue.BAG * (1 + kind % 3))
	for casing: int in Catalogue.casings(evening - 1):
		story.stock.add_casings(casing, 1)
	story.evening = evening
	story.phase = phase
	if phase == Campaign.Phase.WEEK_END:
		story.shows[story.show_id()] = 87
	Save.use_path("user://look_lab_save.json")
	Settings.set_language(language)
	Save.data["story"] = story.to_dict()
	var game: PackedScene = load("res://src/game/game.tscn")
	var room: Game = game.instantiate()
	add_child(room)
	await get_tree().create_timer(2.6).timeout
	return room


## Not what the commission asked for: one of every kind that is sold, for looking at.
func _any_shell(number: int, evening: int) -> ShellDesign:
	var kinds: Array[int] = Catalogue.kinds(evening)
	var tools: Array[int] = Catalogue.tools(evening)
	tools.erase(Catalogue.Tool.HAND)
	var plan: ShellPlan = ShellPlan.new()
	plan.kind = kinds[(number * 7) % kinds.size()]
	plan.tool = tools[number % tools.size()] as Catalogue.Tool
	return PlanPacker.pack(plan).design


## The screen as it is, without turning the clock of the sky.
func _screen(label: String) -> void:
	await get_tree().create_timer(0.7).timeout
	await RenderingServer.frame_post_draw
	keep(get_viewport(), label)


## Writes what a view shows to the folder of the lab.
static func keep(view: Viewport, label: String) -> void:
	var image: Image = view.get_texture().get_image()
	image.save_png(ProjectSettings.globalize_path("%s/%s.png" % [OUT, label]))


## Somebody comes back, and then everybody does.
func _ending() -> void:
	var room: Game = await _game_at(9, Campaign.Phase.PAGE)
	for id: String in ["MARTA_OVEN", "EDVIN_HARBOUR", "SIGNE_SHELTER"]:
		room.campaign.verdicts[id].total = 0.2
	room.campaign.moved.emit()
	await get_tree().create_timer(2.6).timeout
	await _screen("ending_nail")
	room.campaign.try_again("EDVIN_HARBOUR")
	await get_tree().create_timer(1.5).timeout
	await _screen("ending_second_try")
	room.free()
	var last: int = Calendar.size() - 1
	room = await _game_at(last, Campaign.Phase.WEEK_END)
	await _screen("ending_morning")
	room.campaign.go_on()
	await get_tree().create_timer(3.0).timeout
	await _screen("ending_page")
	for picture: int in 9:
		await _press(&"ui_accept")
		await get_tree().create_timer(1.6).timeout
		await _screen("ending_visit_%d" % picture)
	for picture: int in 16:
		await get_tree().create_timer(3.0).timeout
		await _screen("ending_credits_%02d" % picture)
	_make_comfortable(room)
	room.world.bay.set_gifts(room.campaign.goods)
	(room.stage as CreditsStage)._close()
	room.stage.set_process(false)
	await get_tree().create_timer(9.0).timeout
	await _screen("ending_card")
	room.free()


func _press(action: StringName) -> void:
	for down: bool in [true, false]:
		var press: InputEventAction = InputEventAction.new()
		press.action = action
		press.pressed = down
		Input.parse_input_event(press)
		await get_tree().create_timer(0.1).timeout
