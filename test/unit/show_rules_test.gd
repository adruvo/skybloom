extends GdUnitTestSuite
## Nights with a rule of their own, the word after every press, and the picture that holds a
## whole show.

const LOUD: int = 0
const QUIET: int = 1

var _recipes: Array[Recipe] = []


func before() -> void:
	_recipes = Shells.recipes(6)


func _loudness() -> PackedFloat32Array:
	return PackedFloat32Array([0.9, 0.1])


func test_a_quiet_part_takes_only_quiet_shells() -> void:
	var programme: ShowProgramme = Shows.programme("MIDSUMMER")
	programme.loudness = _loudness()
	assert_object(programme.add(LOUD, 20.0, 0)).is_null()
	assert_object(programme.add(QUIET, 20.0, 0)).is_not_null()
	assert_object(programme.add(LOUD, 70.0, 0)).is_not_null()
	programme = Shows.programme("OLD_PROGRAMME")
	programme.loudness = _loudness()
	assert_object(programme.add(LOUD, 70.0, 0)).is_null()
	assert_object(programme.add(LOUD, 20.0, 0)).is_not_null()


func test_at_the_regatta_every_design_flies_once() -> void:
	var programme: ShowProgramme = Shows.programme("REGATTA")
	assert_object(programme.add(QUIET, 10.0, 0)).is_not_null()
	assert_object(programme.add(QUIET, 20.0, 0)).is_null()
	assert_int(programme.uses(QUIET)).is_equal(1)


func test_the_composer_keeps_the_rule_of_every_night() -> void:
	for id: String in Shows.TABLE:
		var programme: ShowProgramme = Shows.programme(id)
		for recipe: Recipe in _recipes:
			programme.loudness.append(recipe.traits().loudness)
		ShowComposer.compose(programme, _recipes)
		assert_int(programme.cues.size()).is_greater(4)
		for cue: ShowProgramme.Cue in programme.cues:
			assert_bool(programme.may_open(cue.recipe, cue.at)).is_true()
			assert_bool(programme.once and programme.uses(cue.recipe) > 1).is_false()


func test_the_hand_is_told_whether_it_was_early_or_late() -> void:
	for part: float in [-0.7, 0.0, 0.7]:
		var off: float = part * ShowRun.WINDOW
		var programme: ShowProgramme = ShowProgramme.new(60.0, 3, 60, 120)
		programme.add(LOUD, 12.0, 0)
		var run: ShowRun = ShowRun.new(programme, _recipes, true)
		while run.time < run.next().due + off:
			run.step(0.01)
		var shot: ShowRun.Shot = run.fire()
		assert_float(shot.late).is_equal_approx(off, 0.03)
		assert_int(run.hits()).is_equal(1 if is_zero_approx(off) else 0)


func test_the_picture_holds_the_largest_shell_of_a_show() -> void:
	var rig: CameraRig = CameraRig.new()
	add_child(rig)
	rig.cut_to("tip")
	var bloom: Bloom = Shells.recipes(1)[0].bloom()
	var from: Vector3 = Bay.mortar(1, 3)
	rig.frame([CameraRig.Target.new(from, bloom)])
	await await_millis(int(CameraRig.SECONDS * 1000.0) + 300)
	var middle: Vector3 = from + bloom.burst_point
	for side: Vector3 in [Vector3.UP, Vector3.LEFT, Vector3.RIGHT]:
		var place: Vector2 = rig.camera.unproject_position(middle + side * bloom.radius)
		var screen: Rect2 = get_viewport().get_visible_rect()
		(
			assert_bool(screen.has_point(place))
			. override_failure_message("%s of %s" % [place, screen])
			. is_true()
		)
	rig.queue_free()
