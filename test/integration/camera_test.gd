extends GdUnitTestSuite
## The camera goes where it is sent and then stands still, whatever happens in the sky.

const WATCHED: float = 3.0


func before() -> void:
	Settings.use_path(create_temp_dir("camera").path_join("settings.cfg"))


func before_test() -> void:
	Settings.set_reduced_motion(false)


func after() -> void:
	Settings.set_reduced_motion(false)


func test_the_camera_says_when_it_has_arrived() -> void:
	var rig: CameraRig = auto_free(CameraRig.new())
	add_child(rig)
	rig.cut_to("crowd")
	Settings.set_reduced_motion(true)
	rig.glide_to("pier", 0.1)
	assert_bool(rig.is_gliding()).override_failure_message("reduced motion cuts").is_false()
	Settings.set_reduced_motion(false)
	rig.glide_to("crowd", 0.1)
	assert_bool(rig.is_gliding()).is_true()
	await get_tree().create_timer(0.3).timeout
	assert_bool(rig.is_gliding()).is_false()
	assert_vector(rig.global_position).is_equal_approx(
		CameraRig.place("crowd").origin, Vector3.ONE * 0.01
	)


func test_every_view_over_the_bay_turns_to_the_launch_place() -> void:
	var rig: CameraRig = auto_free(CameraRig.new())
	add_child(rig)
	for view: String in ["pier", "crowd", "tip"]:
		for site: int in range(1, Shows.Place.size()):
			rig.site = site as Shows.Place
			assert_str(rig.at_site(view)).is_equal(view + CameraRig.SITES[site])


func test_after_a_glide_the_picture_stands_still_even_when_a_shell_bursts() -> void:
	var world: World = auto_free(World.new())
	add_child(world)
	world.go("crowd", true)
	world.go("pier")
	assert_bool(world.rig.is_gliding()).is_true()
	await get_tree().create_timer(CameraRig.SECONDS + 0.3).timeout
	assert_bool(world.rig.is_gliding()).is_false()
	var bloom: Bloom = BloomBuilder.build(Finale.sample(StarFamilies.Id.PEONY))
	world.launch(bloom, Bay.mortar(0, 1), -bloom.burst_at + 0.5)
	var stood: Transform3D = world.rig.camera.global_transform
	var view: float = world.rig.camera.fov
	var moved: int = 0
	var end: int = Time.get_ticks_msec() + int(WATCHED * 1000.0)
	while Time.get_ticks_msec() < end:
		await get_tree().process_frame
		if world.rig.camera.global_transform != stood or world.rig.camera.fov != view:
			moved += 1
	assert_int(moved).is_equal(0)
	assert_float(Engine.time_scale).is_equal(1.0)


## Hats and towers of hair belong into the picture of a face.
func test_nobody_loses_their_hat_in_the_reaction() -> void:
	Settings.set_reduced_motion(true)
	var world: World = auto_free(World.new())
	add_child(world)
	await get_tree().process_frame
	for who: String in ["edvin", "torvald", "casimir", "birgit", "oda", "lene", "marta", "twins"]:
		world.welcome(who)
		world.take_to_rail()
		for number: int in World.FACES.size():
			world.turn_customer(number)
			await get_tree().create_timer(0.05).timeout
			var person: Person = world.customer
			var top: Vector3 = Vector3(
				person.global_position.x, person.crown(), person.global_position.z
			)
			var at: Vector2 = world.rig.camera.unproject_position(top)
			(
				assert_float(at.y)
				. override_failure_message("%s in view %d: %.0f" % [who, number, at.y])
				. is_greater(4.0)
			)


func test_narrow_screens_still_see_the_whole_bench() -> void:
	assert_float(CameraRig.fitted(43.0, 16.0 / 9.0)).is_equal(43.0)
	assert_float(CameraRig.fitted(43.0, 21.0 / 9.0)).is_equal(43.0)
	var view: float = deg_to_rad(CameraRig.fitted(43.0, 1.6)) * 0.5
	var wide: float = tan(deg_to_rad(43.0) * 0.5) * 16.0 / 9.0
	assert_float(tan(view) * 1.6).is_equal_approx(wide, 0.0001)


## A mirror that is switched off holds whatever was in the memory of the graphics card.
func test_the_mirror_works_wherever_the_hatch_is_in_the_picture() -> void:
	for shot: String in CameraRig.SHOTS:
		var view: Transform3D = CameraRig.place(shot)
		var top: float = CameraRig.field_of_view(shot) * 0.5
		var highest: float = rad_to_deg(asin(-view.basis.z.y)) + top
		if highest > -12.0:
			assert_array(Array(World.SEES_WATER)).contains([shot])


## Halfway through it is on the way, never beyond the goal.
func test_a_glide_does_not_overshoot() -> void:
	var rig: CameraRig = auto_free(CameraRig.new())
	add_child(rig)
	rig.cut_to("crowd")
	var goal: Vector3 = CameraRig.place("pier").origin
	var before: float = rig.global_position.distance_to(goal)
	rig.glide_to("pier", 0.6)
	while rig.is_gliding():
		await get_tree().process_frame
		var left: float = rig.global_position.distance_to(goal)
		assert_float(left).is_less_equal(before + 0.001)
		before = left
	assert_float(before).is_less(0.01)
