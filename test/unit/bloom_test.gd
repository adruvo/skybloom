extends GdUnitTestSuite
## From the packed shell to the stars in the sky.


func test_what_is_packed_is_what_blooms() -> void:
	var design: ShellDesign = Shells.design(
		Shells.plan(Shells.kind(StarFamilies.Id.PEONY), Catalogue.Tool.RING)
	)
	var bloom: Bloom = BloomBuilder.build(design)
	assert_int(bloom.packed_count).is_equal(design.positions().size())
	var time: float = bloom.burst_at + 0.8
	for index: int in bloom.packed_count:
		var packed: Vector3 = design.positions()[index].normalized()
		var flown: Vector3 = bloom.position(index, time) - bloom.burst_point
		var back: Vector3 = BloomBuilder.from_sky(flown).normalized()
		assert_float(back.dot(packed)).is_greater(0.9)


func test_the_same_shell_blooms_the_same_twice() -> void:
	var design: ShellDesign = Shells.design(Shells.plan(Shells.kind(StarFamilies.Id.GLITTER)))
	var first: Bloom = BloomBuilder.build(design)
	var second: Bloom = BloomBuilder.build(design.copy())
	assert_array(Array(first.velocities)).is_equal(Array(second.velocities))
	assert_array(Array(BloomBuffer.pack(first))).is_equal(Array(BloomBuffer.pack(second)))


func test_points_of_a_star_stay_around_the_path_that_is_judged() -> void:
	var star: int = Shells.kind(StarFamilies.Id.PEONY)
	var bloom: Bloom = BloomBuilder.build(Shells.design(Shells.plan(star, Catalogue.Tool.HEART)))
	var points: int = roundi(StarFamilies.number(StarFamilies.Id.PEONY, "points"))
	assert_int(points).is_greater(1)
	var data: PackedFloat32Array = BloomBuffer.pack(bloom)
	assert_int(data.size()).is_equal(BloomBuffer.count(bloom) * BloomBuffer.STRIDE)
	assert_int(BloomBuffer.pack(bloom, 0.0).size()).is_equal(bloom.size() * BloomBuffer.STRIDE)
	for index: int in bloom.packed_count:
		var path: Vector3 = bloom.velocities[index]
		var room: float = bloom.rooms[index] * bloom.drags[index] * BloomBuffer.SPREAD
		for point: int in points:
			var at: int = (index * points + point) * BloomBuffer.STRIDE
			var way: Vector3 = Vector3(data[at], data[at + 4], data[at + 8])
			var allowed: float = room + path.length() * BloomBuffer.DEPTH if point > 0 else 0.0
			assert_float(way.distance_to(path)).is_less_equal(allowed + 0.001)


func test_sky_and_bowl_are_the_same_space() -> void:
	for point: Vector3 in [Vector3(0.3, -0.8, 0.1), Vector3(-0.9, 0.0, 0.2)]:
		var back: Vector3 = BloomBuilder.from_sky(BloomBuilder.to_sky(point))
		assert_vector(back).is_equal_approx(point, Vector3.ONE * 0.001)


func test_more_charge_opens_wider_and_wraps_make_it_rounder() -> void:
	var star: int = Shells.kind(StarFamilies.Id.PEONY)
	var gentle: Bloom = BloomBuilder.build(
		Shells.design(Shells.plan(star, Catalogue.Tool.POUR, 0.1))
	)
	var hard: Bloom = BloomBuilder.build(Shells.design(Shells.plan(star, Catalogue.Tool.POUR, 1.0)))
	assert_float(hard.radius).is_greater(gentle.radius * 1.3)
	var design: ShellDesign = Shells.design(Shells.plan(star))
	var round_shell: float = design.roundness()
	design.wraps = 0
	assert_float(design.roundness()).is_less(round_shell)


func test_the_fuse_decides_when_it_opens() -> void:
	var early: float = BloomBuilder.fuse_seconds(Casings.Id.SIX, 0.0)
	var top: float = BloomBuilder.fuse_seconds(Casings.Id.SIX, ShellDesign.FUSE_AT_TOP)
	var late: float = BloomBuilder.fuse_seconds(Casings.Id.SIX, 1.0)
	assert_float(early).is_less(top)
	assert_float(top).is_less(late)


func test_end_effects_add_stars_and_sounds() -> void:
	var plain: Bloom = BloomBuilder.build(
		Shells.design(Shells.plan(Shells.kind(StarFamilies.Id.PEONY)))
	)
	var crackle: Bloom = BloomBuilder.build(
		Shells.design(Shells.plan(Shells.kind(StarFamilies.Id.CRACKLE)))
	)
	var split: Bloom = BloomBuilder.build(
		Shells.design(Shells.plan(Shells.kind(StarFamilies.Id.CROSSETTE)))
	)
	assert_int(crackle.size()).is_greater(plain.size())
	assert_int(split.size()).is_greater(plain.size())
	var kinds: Array[int] = []
	for noise: ShellSound in crackle.noises:
		kinds.append(noise.kind)
	assert_array(kinds).contains(
		[ShellSound.Kind.LIFT, ShellSound.Kind.BREAK, ShellSound.Kind.CRACKLE]
	)


func test_light_rises_with_the_burst_and_ends() -> void:
	var bloom: Bloom = BloomBuilder.build(
		Shells.design(Shells.plan(Shells.kind(StarFamilies.Id.PEONY)))
	)
	assert_float(bloom.light_at(bloom.burst_at + 0.4).get_luminance()).is_greater(
		bloom.light_at(bloom.burst_at - 0.5).get_luminance()
	)
	assert_float(bloom.light_at(bloom.burst_at + bloom.duration + 1.0).get_luminance()).is_equal(
		0.0
	)


func test_the_sky_fills_with_the_shells_that_burn_and_empties_again() -> void:
	var sky: FireworkSky = auto_free(FireworkSky.new())
	add_child(sky)
	sky.keep_flights = true
	var bloom: Bloom = BloomBuilder.build(
		Shells.design(Shells.plan(Shells.kind(StarFamilies.Id.PEONY)))
	)
	for index: int in int(FireworkSky.FULL):
		sky.launch(bloom, Vector3.ZERO, 0.1 * float(index))
	sky.time = bloom.burst_at + 0.05
	assert_float(sky.crowding()).is_equal(0.0)
	sky.time = bloom.burst_at + 0.1 * FireworkSky.FULL
	assert_float(sky.crowding()).is_equal(1.0)
	sky.time = bloom.burst_at + 60.0
	assert_float(sky.crowding()).is_equal(0.0)


## Cards and notebook show a shell at one moment; a ghost is dark when a peony is brightest.
func test_the_picture_of_every_family_has_light() -> void:
	for family: int in StarFamilies.TABLE.size():
		var bloom: Bloom = BloomBuilder.build(Shells.design(Shells.plan(Shells.kind(family))))
		var time: float = bloom.burst_at + BloomPicture.best_moment(bloom)
		var lit: int = 0
		for index: int in bloom.size():
			lit += 1 if bloom.brightness(index, time) > 0.15 else 0
		assert_int(lit).override_failure_message(StarFamilies.name_key(family)).is_greater(12)


func test_star_kinds_survive_packing() -> void:
	for family: int in StarFamilies.PLAYABLE:
		var kind: int = StarKind.pack(family, StarColours.Id.TEAL, StarColours.Id.RED)
		assert_bool(StarKind.is_valid(kind)).is_true()
		assert_int(StarKind.family(kind)).is_equal(family)
		assert_int(StarKind.colour(kind)).is_equal(StarColours.Id.TEAL)
		assert_int(StarKind.second(kind)).is_equal(StarColours.Id.RED)
	var plain: int = StarKind.pack(StarFamilies.Id.PEONY, StarColours.Id.GOLD)
	assert_int(StarKind.second(plain)).is_equal(StarColours.Id.GOLD)
	assert_int(StarKind.third(plain)).is_equal(StarColours.Id.GOLD)
	assert_bool(StarKind.is_valid(31)).is_false()


func test_every_star_colour_has_its_own_mark_and_light() -> void:
	var lights: Dictionary[Color, bool] = {}
	for colour: int in StarColours.COUNT:
		lights[StarColours.light(colour)] = true
		assert_int(StarColours.mark(colour)).is_equal(colour)
	assert_int(lights.size()).is_equal(StarColours.COUNT)


func test_bigger_casings_hold_more_and_fly_higher() -> void:
	for casing: int in range(1, Casings.COUNT):
		assert_int(Casings.capacity(casing)).is_greater(Casings.capacity(casing - 1))
		assert_float(Casings.height(casing)).is_greater(Casings.height(casing - 1))
		assert_int(Casings.price(casing)).is_greater(Casings.price(casing - 1))


func test_a_design_survives_the_save_file() -> void:
	var design: ShellDesign = Shells.design(Shells.plan(Shells.kind(StarFamilies.Id.WILLOW)))
	var text: String = JSON.stringify(design.to_dict())
	var stored: Dictionary = JSON.parse_string(text)
	var back: ShellDesign = ShellDesign.from_dict(stored)
	assert_int(back.fingerprint()).is_equal(design.fingerprint())
	assert_array(Array(back.kinds())).is_equal(Array(design.kinds()))


func test_a_broken_design_never_overfills_a_casing() -> void:
	var data: Dictionary = {"casing": 99, "charge": 7.0, "wraps": -3, "lower": [1, "x", {}]}
	var design: ShellDesign = ShellDesign.from_dict(data)
	assert_int(design.casing).is_less(Casings.COUNT)
	assert_float(design.charge).is_less_equal(1.0)
	assert_int(design.wraps).is_greater_equal(0)
	assert_int(design.positions().size()).is_less_equal(Casings.capacity(design.casing))


func test_soft_light_never_jumps() -> void:
	var bloom: Bloom = BloomBuilder.build(
		Shells.design(Shells.plan(Shells.kind(StarFamilies.Id.PEONY)))
	)
	assert_float(_steepest(bloom, bloom.soft_light_at)).is_less(
		_steepest(bloom, bloom.light_at) * 0.5
	)


func _steepest(bloom: Bloom, light: Callable) -> float:
	var most: float = 0.0
	var before: float = 0.0
	for step: int in int(bloom.duration * 10.0):
		var colour: Color = light.call(float(step) * 0.1)
		most = maxf(most, absf(colour.get_luminance() - before))
		before = colour.get_luminance()
	return most


func test_a_crowded_sky_adds_no_more_points_than_the_card_can_draw() -> void:
	var sky: FireworkSky = auto_free(FireworkSky.new())
	add_child(sky)
	sky.keep_flights = true
	var star: int = Shells.kind(StarFamilies.Id.PEONY)
	var bloom: Bloom = BloomBuilder.build(Shells.design(Shells.plan(star)))
	var first: Flight = sky.launch(bloom, Vector3.ZERO, 0.0)
	assert_int(first.lights).is_equal(BloomBuffer.count(bloom))
	var last: Flight = first
	var together: int = first.lights
	while together < FireworkSky.MOST_LIGHTS[FireworkSky.Quality.HIGH] - bloom.size() * 2:
		last = sky.launch(bloom, Vector3.ZERO, 0.0)
		together += last.lights
		assert_int(last.lights).is_greater_equal(bloom.size())
		assert_int(sky.flights().size()).is_less(2000)
	assert_int(sky.launch(bloom, Vector3.ZERO, 0.0).lights).is_less(first.lights)
	assert_int(sky.launch(bloom, Vector3.ZERO, 500.0).lights).is_equal(first.lights)


func test_all_shells_share_one_buffer_and_leave_it_when_they_are_over() -> void:
	var sky: FireworkSky = auto_free(FireworkSky.new())
	add_child(sky)
	var star: int = Shells.kind(StarFamilies.Id.PEONY)
	var bloom: Bloom = BloomBuilder.build(Shells.design(Shells.plan(star)))
	var first: Flight = sky.launch(bloom, Vector3(10.0, 0.0, 0.0), 0.0)
	var second: Flight = sky.launch(bloom, Vector3.ZERO, 6.0)
	sky.set_time(0.1)
	var pools: Array[Node] = sky.find_children("*", "ShellPool", true, false)
	var stars: ShellPool = pools[1]
	assert_int(stars.count()).is_equal(first.lights + second.lights)
	sky.set_time(first.stars_end_at() + 0.1)
	assert_int(stars.count()).is_equal(second.lights)
	assert_int(sky.flights().size()).is_equal(2)
	sky.set_time(second.ends_at() + 0.1)
	assert_int(stars.count()).is_equal(0)
	assert_bool(stars.visible).is_false()
	assert_array(sky.flights()).is_empty()


func test_place_and_time_of_the_launch_are_in_the_numbers() -> void:
	var star: int = Shells.kind(StarFamilies.Id.PEONY)
	var bloom: Bloom = BloomBuilder.build(Shells.design(Shells.plan(star)))
	var here: PackedFloat32Array = BloomBuffer.pack(bloom)
	var there: PackedFloat32Array = BloomBuffer.pack(bloom, 1.0, Vector3(3.0, 5.0, 7.0), 11.0)
	var moved: Dictionary[int, float] = {1: 3.0, 2: 11.0, 5: 5.0, 9: 7.0}
	for index: int in BloomBuffer.STRIDE * 2:
		var by: float = moved.get(index % BloomBuffer.STRIDE, 0.0)
		assert_float(there[index]).is_equal_approx(here[index] + by, 0.001)


func test_many_copies_of_a_mesh_become_one_crowd() -> void:
	var root: Node3D = auto_free(Node3D.new())
	var tree: BoxMesh = BoxMesh.new()
	for index: int in MeshCrowd.FEW:
		var copy: MeshInstance3D = MeshInstance3D.new()
		copy.mesh = tree
		copy.position = Vector3(float(index), 2.0, 3.0)
		root.add_child(copy)
	var single: MeshInstance3D = MeshInstance3D.new()
	single.mesh = SphereMesh.new()
	root.add_child(single)
	var inner: Node3D = Node3D.new()
	inner.position = Vector3(0.0, 0.0, 4.0)
	single.add_child(inner)
	single.position = Vector3(1.0, 0.0, 0.0)
	assert_vector(MeshCrowd.place_in(root, inner).origin).is_equal(Vector3(1.0, 0.0, 4.0))
	assert_int(MeshCrowd.gather(root)).is_equal(MeshCrowd.FEW)
	assert_int(root.get_child_count()).is_equal(2)
	var crowds: Array[Node] = root.find_children("*", "MultiMeshInstance3D", true, false)
	var crowd: MultiMeshInstance3D = crowds[0]
	assert_int(crowd.multimesh.instance_count).is_equal(MeshCrowd.FEW)
