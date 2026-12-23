extends GdUnitTestSuite
## What the bay itself shows: weather, and the place where people turn round.

var _world: World


func before_test() -> void:
	_world = auto_free(World.new())
	add_child(_world)


func after_test() -> void:
	# The material of the town is shared by everything that is drawn after this test.
	_world.bay.set_season(0.0, 0.0)
	_world.bay.set_beacon(1.0)


func test_the_lamp_of_the_lighthouse_can_be_put_out() -> void:
	assert_float(OneSurface.material().get_shader_parameter(&"beacon")).is_equal(1.0)
	_world.bay.set_beacon(0.25)
	assert_float(OneSurface.material().get_shader_parameter(&"beacon")).is_equal(0.25)
	_world.bay.set_season(0.0, 0.0, 0.8)
	assert_float(OneSurface.material().get_shader_parameter(&"green")).is_equal_approx(0.8, 0.001)


func test_chairs_are_on_the_pier_only_when_somebody_brought_them() -> void:
	var few: Node3D = _world.bay.find_child("ChairsFew", true, false)
	var all: Node3D = _world.bay.find_child("ChairsAll", true, false)
	for row: Array in [[0, false, false], [12, true, false], [100, false, true]]:
		var count: int = row[0]
		_world.bay.set_chairs(count)
		assert_array([few.visible, all.visible]).is_equal([row[1], row[2]])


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


func test_every_place_to_launch_from_is_there_only_on_its_night() -> void:
	for place: int in Shows.Place.size():
		_world.travel(place as Shows.Place)
		var seen: PackedStringArray = PackedStringArray()
		for part: String in Bay.SITE_PARTS:
			var site: Node3D = _world.bay.find_child(part, true, false)
			if site.visible:
				seen.append(part)
		assert_array(Array(seen)).is_equal([Bay.SITE_PARTS[place]])
		assert_vector(Bay.mortar(0, 1, place as Shows.Place)).is_equal(Bay.MORTARS[place])


func test_the_boat_has_ice_around_it_only_in_winter() -> void:
	var ice: Node3D = _world.bay.find_child("PlaceBoatIce", true, false)
	for row: Array in [
		[Shows.Place.BOAT, 1.0, true],
		[Shows.Place.BOAT, 0.0, false],
		[Shows.Place.PIER, 1.0, false]
	]:
		var at: Shows.Place = row[0]
		var frozen: float = row[1]
		_world.travel(at)
		_world.bay.set_season(frozen, frozen)
		assert_bool(ice.visible).is_equal(row[2])
	_world.bay.set_season(0.0, 0.0)
	_world.travel(Shows.Place.PIER)


func test_the_town_has_only_what_somebody_paid_for() -> void:
	var fleet: Node3D = _world.bay.find_child("Gift_FLEET", true, false)
	var ride: Node3D = _world.bay.find_child("Gift_CAROUSEL_Ride", true, false)
	assert_bool(fleet.visible or ride.visible).is_false()
	_world.bay.set_gifts(["CAROUSEL"])
	assert_bool(fleet.visible).is_false()
	assert_bool(ride.visible).is_true()
	_world.bay.set_time(Bay.CAROUSEL_TURN * 0.25)
	assert_float(ride.rotation.y).is_equal_approx(PI * 0.5, 0.001)


func test_every_gift_of_the_store_stands_in_the_town() -> void:
	for id: int in Goods.TABLE.size():
		if Goods.group(id) != Goods.Group.GIFT:
			continue
		var part: Node3D = _world.bay.find_child("Gift_" + Goods.name_of(id), true, false)
		assert_object(part).is_not_null()
		assert_bool(part.visible).is_false()
		_world.bay.set_gifts([Goods.name_of(id)])
		assert_bool(part.visible).is_true()
	_world.bay.set_gifts([])


func test_somebody_alone_is_seen_from_nearer_than_two() -> void:
	_world.welcome("marta")
	_world.take_to_rail()
	_world.turn_customer(0)
	assert_str(_world.rig.shot).is_equal("face_near")
	_world.welcome("edvin", "ines")
	_world.take_to_rail()
	_world.turn_customer(0)
	assert_str(_world.rig.shot).is_equal("face")


## Without the smaller copies of a picture, cloth further off shows waves that are not there.
func test_every_surface_has_its_small_pictures() -> void:
	var seen: int = 0
	for file: String in ResourceLoader.list_directory("res://assets/textures"):
		var texture: Texture2D = load("res://assets/textures".path_join(file)) as Texture2D
		if texture == null:
			continue
		seen += 1
		assert_bool(texture.get_image().has_mipmaps()).override_failure_message(file).is_true()
	assert_int(seen).is_greater(20)
