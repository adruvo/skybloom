extends GdUnitTestSuite
## What the bay itself shows: weather, and the place where people turn round.

var _world: World


func before_test() -> void:
	_world = auto_free(World.new())
	add_child(_world)


func after_test() -> void:
	# The material of the town is shared by everything that is drawn after this test.
	_world.bay.set_season(0.0, 0.0)


func test_it_snows_only_when_the_season_says_so() -> void:
	var falling: Snowfall = null
	for child: Node in _world.bay.get_children():
		if child is Snowfall:
			falling = child
	assert_bool(falling.visible).is_false()
	_world.bay.set_season(0.5, 0.0)
	assert_bool(falling.visible).is_true()
	assert_int(falling.multimesh.visible_instance_count).is_equal(roundi(Snowfall.FLAKES * 0.5))
	assert_float(OneSurface.material().get_shader_parameter(&"snow")).is_equal(0.5)
	_world.bay.set_season(0.0, 0.0)
	assert_bool(falling.visible).is_false()


## Three people in a row look back from three sides of the rail.
func test_reactions_after_each_other_have_another_view_behind_them() -> void:
	var seen: PackedStringArray = PackedStringArray()
	for number: int in World.FACES.size():
		var shot: String = World.FACES[number][0]
		assert_bool(CameraRig.OUTSIDE.has(shot)).override_failure_message(shot).is_true()
		assert_array(seen).not_contains([shot])
		seen.append(shot)


func test_two_who_came_together_stay_side_by_side_for_whoever_looks() -> void:
	Juice.reduced_motion = true
	for number: int in World.FACES.size():
		_world.welcome("edvin", "ines")
		_world.take_to_rail()
		var apart: float = _world.customer.position.distance_to(_world.guest.position)
		_world.turn_customer(number)
		await get_tree().create_timer(0.2).timeout
		assert_float(_world.customer.position.distance_to(_world.guest.position)).is_equal_approx(
			apart, 0.02
		)
		var between: Vector3 = (_world.customer.position - _world.guest.position).normalized()
		var degrees: float = World.FACES[number][1]
		var looking: Vector3 = Vector3.BACK.rotated(Vector3.UP, deg_to_rad(degrees))
		assert_float(absf(between.dot(looking))).is_less(0.2)
		_world.send_home()
	Juice.reduced_motion = false
