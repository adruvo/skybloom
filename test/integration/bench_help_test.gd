extends GdUnitTestSuite
## Help at the bench that is offered once and gets out of the way.

const GAME: String = "res://src/game/game.tscn"

var _dir: String
var _runner: GdUnitSceneRunner


func before() -> void:
	_dir = create_temp_dir("bench_help")
	Settings.use_path(_dir.path_join("settings.cfg"))
	Settings.set_reduced_motion(true)
	Save.use_path(_dir.path_join("save.json"))


func after() -> void:
	Settings.set_reduced_motion(false)


## The last week, with a bag of every star there is.
func _open(id: String) -> BenchStage:
	var story: Campaign = Campaign.new()
	for evening: int in Calendar.size():
		if Calendar.visits(evening).has(id):
			story.evening = evening
			story.visit = Calendar.visits(evening).find(id)
	for kind: int in Catalogue.kinds(story.evening):
		story.stock.add_stars(kind, Catalogue.BAG)
	BenchSetup.open(story)
	story.phase = Campaign.Phase.BENCH
	Save.data = SaveMigrations.defaults()
	Save.data["story"] = story.to_dict()
	_runner = scene_runner(GAME)
	await _runner.simulate_frames(3)
	return (_runner.scene() as Game).stage


func test_a_full_case_can_be_sieved_by_kind() -> void:
	var stage: BenchStage = await _open("RASMUS_OWN")
	var filter: StarFilter = stage.hud.find_children("*", "StarFilter", true, false)[0]
	stage.campaign.bench.advance()
	await _runner.simulate_frames(2)
	assert_bool(filter.visible).is_true()
	filter._choose(StarFamilies.Id.WILLOW)
	await _runner.simulate_frames(2)
	assert_int(StarKind.family(stage.view.kind)).is_equal(StarFamilies.Id.WILLOW)


func test_a_shell_without_paper_is_asked_about_once() -> void:
	var stage: BenchStage = await _open("RASMUS_OWN")
	var bench: BenchState = stage.campaign.bench
	var kind: int = bench.stock.stars.keys()[0]
	bench.advance()
	for place: Vector2 in PlanPacker.circle_places(9, bench.design.casing):
		bench.lay(Catalogue.Tool.HAND, BenchGeometry.Layer.PLATE, place, kind)
	bench.advance()
	bench.pour_charge(0.4)
	bench.advance()
	bench.close()
	assert_int(bench.step).is_equal(BenchState.Step.WRAP)
	stage.hud._on_next()
	assert_int(bench.step).is_equal(BenchState.Step.WRAP)
	stage.hud._on_next()
	assert_int(bench.step).is_equal(BenchState.Step.FUSE)


func test_the_lamp_goes_after_the_hand_and_is_taken_away_again() -> void:
	var stage: BenchStage = await _open("ANSELM_K")
	var lamps: Array[Node] = stage.view.find_children("*", "HandLamp", false, false)
	assert_array(lamps).has_size(1)
	var lamp: HandLamp = lamps[0]
	assert_bool(stage.view.workshop._lamp.visible).is_false()
	stage.view.pointer.place(stage.get_viewport_rect().size * Vector2(0.9, 0.5))
	lamp._process(10.0)
	var right: float = lamp.position.x
	stage.view.pointer.place(stage.get_viewport_rect().size * Vector2(0.1, 0.5))
	lamp._process(10.0)
	assert_float(lamp.position.x).is_less(right)
	stage.view.remove_child(lamp)
	assert_bool(stage.view.workshop._lamp.visible).is_true()
	lamp.free()
