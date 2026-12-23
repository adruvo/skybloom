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
	_assert_counts_as_the_shader(bloom, data)
	for index: int in bloom.packed_count:
		var path: Vector3 = bloom.velocities[index]
		var room: float = bloom.rooms[index] * bloom.drags[index] * BloomBuffer.SPREAD
		for point: int in points:
			var at: int = (index * points + point) * BloomBuffer.STRIDE
			var way: Vector3 = Vector3(data[at], data[at + 4], data[at + 8])
			var allowed: float = room + path.length() * BloomBuffer.DEPTH if point > 0 else 0.0
			assert_float(way.distance_to(path)).is_less_equal(allowed + 0.001)


## What the sky counts as lights is what the shader lets through: the rank of a point stands behind
## the point of its first colour number.
func _assert_counts_as_the_shader(bloom: Bloom, data: PackedFloat32Array) -> void:
	var companies: Dictionary[int, int] = BloomBuffer.companies(bloom)
	for share: float in [0.0, 0.2, 0.35, 0.7, 1.0]:
		var drawn: int = 0
		for at: int in range(12, data.size(), BloomBuffer.STRIDE):
			drawn += 0 if fmod(data[at], 1.0) > share else 1
		assert_int(drawn).is_equal(bloom.size() + BloomBuffer.added(companies, share))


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


## The sky asks for plain numbers in every frame; they are the light of the bloom.
func test_a_flight_gives_the_light_of_its_bloom() -> void:
	var bloom: Bloom = BloomBuilder.build(
		Shells.design(Shells.plan(Shells.kind(StarFamilies.Id.PEONY)))
	)
	var flight: Flight = Flight.new(bloom, Vector3.ZERO, 2.0)
	flight.glow = Glow.new(bloom)
	assert_float(flight.measure(1.9, false)).is_equal(Flight.DARK)
	for since: float in [0.4, bloom.burst_at + 0.13, bloom.burst_at + 0.77]:
		assert_float(flight.measure(2.0 + since, false)).is_equal_approx(
			bloom.light_at(since).get_luminance(), 0.0005
		)
		assert_float(flight.measure(2.0 + since, true)).is_equal_approx(
			bloom.soft_light_at(since).get_luminance(), 0.0005
		)
		assert_float(flight.steady).is_equal(flight.brightness)
	assert_float(flight.measure(flight.stars_end_at + 0.1, false)).is_equal(Flight.DARK)


func test_only_the_brightest_shells_light_the_air_and_every_sound_is_heard_once() -> void:
	var sky: FireworkSky = auto_free(FireworkSky.new())
	add_child(sky)
	var bloom: Bloom = BloomBuilder.build(
		Shells.design(Shells.plan(Shells.kind(StarFamilies.Id.PEONY)))
	)
	var heard: Array[float] = []
	sky.heard.connect(func(noise: ShellSound, _place: Vector3) -> void: heard.append(noise.at))
	var flights: int = FireworkSky.LIGHTS + 5
	for index: int in flights:
		sky.launch(bloom, Vector3.ZERO, 0.5 + 0.2 * float(index))
	var most: int = 0
	for frame: int in 60 * 30:
		sky.time = float(frame) / 60.0
		var before: float = INF
		for flight: Flight in sky.brightest():
			assert_float(flight.brightness).is_less_equal(before)
			before = flight.brightness
		most = maxi(most, sky.brightest().size())
	assert_int(most).is_equal(FireworkSky.LIGHTS)
	assert_int(heard.size()).is_equal(bloom.noises.size() * flights)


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


func test_a_volley_shares_the_numbers_of_its_shell() -> void:
	var sky: FireworkSky = auto_free(FireworkSky.new())
	add_child(sky)
	var star: int = Shells.kind(StarFamilies.Id.PEONY)
	var bloom: Bloom = BloomBuilder.build(Shells.design(Shells.plan(star)))
	sky.launch(bloom, Vector3(10.0, 0.0, 0.0), 0.0)
	sky.launch(bloom, Vector3.ZERO, 0.2)
	sky.set_time(1.0)
	var clouds: Array[Node] = sky.find_children("*", "StarCloud", true, false)
	assert_int(clouds.size()).is_equal(2)
	var first: StarCloud = clouds[0]
	var second: StarCloud = clouds[1]
	assert_object(first.multimesh).is_same(second.multimesh)
	assert_int(first.multimesh.instance_count).is_equal(BloomBuffer.count(bloom))
	assert_vector(first.position).is_equal(Vector3(10.0, 0.0, 0.0))
	assert_float(second.get_instance_shader_parameter(StarCloud.LAUNCHED)).is_equal_approx(
		0.2, 0.001
	)


func test_a_shell_costs_nothing_before_its_launch_and_after_its_last_spark() -> void:
	var sky: FireworkSky = auto_free(FireworkSky.new())
	add_child(sky)
	var star: int = Shells.kind(StarFamilies.Id.PEONY)
	var bloom: Bloom = BloomBuilder.build(Shells.design(Shells.plan(star)))
	var flight: Flight = sky.launch(bloom, Vector3.ZERO, 6.0)
	var clouds: Array[Node] = sky.find_children("*", "StarCloud", true, false)
	var cloud: StarCloud = clouds[0]
	sky.set_time(5.0)
	assert_bool(cloud.visible).is_false()
	sky.set_time(6.5)
	assert_bool(cloud.visible).is_true()
	sky.set_time(flight.stars_end_at + 0.1)
	assert_int(sky.cloud_count()).is_equal(0)
	assert_int(sky.flights().size()).is_equal(1)
	sky.set_time(flight.ends_at + 0.1)
	assert_array(sky.flights()).is_empty()


func test_the_card_keeps_a_show_of_blooms_and_no_more() -> void:
	var stock: StarStock = StarStock.new()
	var star: int = Shells.kind(StarFamilies.Id.PEONY)
	var design: ShellDesign = Shells.design(Shells.plan(star))
	var flying: Bloom = BloomBuilder.build(design)
	var flights: Array[Flight] = [Flight.new(flying, Vector3.ZERO, 0.0)]
	assert_int(stock.batch(flying).lights(1.0)).is_equal(BloomBuffer.count(flying))
	for number: int in StarStock.MOST_IDLE:
		stock.batch(BloomBuilder.build(design))
	stock.tidy(flights)
	assert_int(stock.size()).is_equal(1)
	assert_object(stock.batch(flying)).is_same(stock.batch(flying))
	stock.close()
	assert_int(stock.size()).is_equal(0)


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
