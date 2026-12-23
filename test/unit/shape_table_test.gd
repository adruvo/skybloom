extends GdUnitTestSuite
## A figure is the same figure in every casing, at every charge, in every mix of stars and with a
## little less paper. And what is not one is never called one.

enum Mix { PLAIN, INSIDE_OUT, EVERY_OTHER }

const CHARGES: PackedFloat32Array = [0.1, 0.5, 1.0]
const WRAPS: PackedInt32Array = [10, 7]
const POINTS: int = 2000


func test_every_mould_reads_in_every_casing_and_every_mix() -> void:
	var wrong: PackedStringArray = PackedStringArray()
	var tools: Dictionary[int, BloomShape.Id] = {Catalogue.Tool.RING: BloomShape.Id.RING}
	tools.merge(Catalogue.MOULDS)
	for tool: int in tools:
		for casing: int in Casings.Id.size():
			for mix: Mix in Mix.values() as Array[Mix]:
				var design: ShellDesign = _moulded(tool as Catalogue.Tool, casing, mix)
				for charge: float in CHARGES:
					for wraps: int in WRAPS:
						design.charge = charge
						design.wraps = wraps
						var seen: BloomShape.Id = _measured(design).shape
						if seen != tools[tool]:
							(
								wrong
								. append(
									(
										"%s, casing %d, mix %d, charge %.1f, %d sheets: %s"
										% [
											Catalogue.TOOL_KEYS[tool],
											casing,
											mix,
											charge,
											wraps,
											BloomShape.KEYS[seen],
										]
									)
								)
							)
	assert_array(Array(wrong)).is_empty()


func test_a_part_of_a_bowl_is_no_ball() -> void:
	for casing: int in Casings.Id.size():
		var whole: BloomTraits = _measured(_bowl(casing, func(_at: Vector2) -> bool: return true))
		assert_int(whole.shape).is_equal(BloomShape.Id.BALL)
		for part: Callable in [
			func(at: Vector2) -> bool: return at.x < 0.0,
			func(at: Vector2) -> bool: return at.y < 0.0,
			func(at: Vector2) -> bool: return at.x + at.y < 0.35,
		]:
			var traits: BloomTraits = _measured(_bowl(casing, part))
			assert_float(traits.shape_fits[BloomShape.Id.BALL]).is_less(BloomShape.READ)
			assert_int(traits.shape).is_not_equal(BloomShape.Id.BALL)
			assert_int(traits.shape).is_not_equal(BloomShape.Id.DOUBLE)


func test_two_rings_are_no_spiral_and_a_disc_is_only_flat() -> void:
	var rings: PackedVector2Array = PackedVector2Array()
	var disc: PackedVector2Array = PackedVector2Array()
	for index: int in 400:
		var way: Vector2 = Vector2.from_angle(TAU * float(index) / 400.0)
		rings.append(way * 0.9)
		rings.append(way * 0.45)
	for index: int in POINTS:
		disc.append(_seed_place(index))
	for casing: int in [Casings.Id.THREE, Casings.Id.SIX, Casings.Id.TWELVE]:
		assert_int(_measured(_plate(casing, rings)).shape).is_equal(BloomShape.Id.DOUBLE)
		assert_int(_measured(_plate(casing, disc)).shape).is_equal(BloomShape.Id.FLAT)


func test_the_spiral_needs_the_whole_way_out() -> void:
	var line: PackedVector2Array = PackedVector2Array()
	for index: int in 60:
		var along: float = float(index) / 59.0
		line.append(Vector2.from_angle(along * TAU * 2.0) * along)
	assert_float(BloomSpiral.fit(line)).is_greater(BloomShape.READ)
	assert_float(BloomSpiral.fit(PackedVector2Array([Vector2.ZERO]))).is_equal(0.0)
	assert_float(BloomSpiral.fit(line.slice(45))).is_less(BloomShape.READ)


## Before the paper is on and the powder is in, the slate only says what will stay true.
func test_the_forecast_names_a_figure_only_when_it_is_sure() -> void:
	var ring: ShellDesign = _moulded(Catalogue.Tool.RING, Casings.Id.FOUR, Mix.PLAIN)
	ring.wraps = 0
	ring.charge = 0.0
	assert_int(BloomForecast.of(ring, false, false).shape).is_equal(BloomShape.Id.RING)
	(
		assert_str(", ".join(TraitWords.forecast(BloomForecast.of(ring, false, false), false)))
		. contains(tr("SHAPE_RING"))
	)
	ring.lower.resize(floori(float(ring.lower.size()) * 0.5))
	ring.lower_kinds.resize(ring.lower.size())
	var unfinished: BloomForecast = BloomForecast.of(ring, false, false)
	assert_bool(unfinished.names_shape()).is_false()
	assert_int(TraitWords.forecast(unfinished, false).size()).is_equal(1)


func _measured(design: ShellDesign) -> BloomTraits:
	return BloomAnalyser.measure(BloomBuilder.build(design))


func _empty(casing: int) -> ShellDesign:
	var design: ShellDesign = ShellDesign.new()
	design.casing = casing
	design.charge = 0.5
	design.wraps = ShellDesign.MAX_WRAPS
	return design


func _moulded(tool: Catalogue.Tool, casing: int, mix: Mix) -> ShellDesign:
	var design: ShellDesign = _empty(casing)
	var one: int = Shells.kind(StarFamilies.Id.PEONY, StarColours.Id.BLUE)
	var other: int = Shells.kind(StarFamilies.Id.WILLOW, StarColours.Id.GOLD)
	var slots: PackedVector3Array = BenchGeometry.slots(
		tool, casing, BenchGeometry.Layer.PLATE, 0.88
	)
	for index: int in slots.size():
		var is_other: bool = mix == Mix.EVERY_OTHER and index % 2 == 1
		if mix == Mix.INSIDE_OUT:
			is_other = Vector2(slots[index].x, slots[index].z).length() > 0.55
		design.lower.append(ShellDesign.on_grain(slots[index]))
		design.lower_kinds.append(other if is_other else one)
	return design


func _bowl(casing: int, keeps: Callable) -> ShellDesign:
	var design: ShellDesign = _empty(casing)
	var bowl: OpenHalf = OpenHalf.new(design, false)
	for index: int in POINTS:
		var at: Vector2 = _seed_place(index)
		if keeps.call(at):
			var place: Vector3 = BenchGeometry.on_layer(BenchGeometry.Layer.OUTER, at)
			bowl.lay(
				place, BenchGeometry.Layer.OUTER, Shells.kind(StarFamilies.Id.PEONY), 1, POINTS
			)
	return design


func _plate(casing: int, places: PackedVector2Array) -> ShellDesign:
	var design: ShellDesign = _empty(casing)
	var plate: OpenHalf = OpenHalf.new(design, false)
	for at: Vector2 in places:
		var place: Vector3 = Vector3(at.x, 0.0, at.y)
		plate.lay(place, BenchGeometry.Layer.PLATE, Shells.kind(StarFamilies.Id.PEONY), 1, POINTS)
	return design


func _seed_place(index: int) -> Vector2:
	return Vector2.from_angle(float(index) * 2.399963) * sqrt(float(index) / float(POINTS)) * 0.92
