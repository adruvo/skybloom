extends GdUnitTestSuite
## Where stars and small shells find a place, and why they sometimes do not.

const PLATE: BenchGeometry.Layer = BenchGeometry.Layer.PLATE

var _bench: BenchState


func before_test() -> void:
	var shelf: Stock = Stock.new()
	shelf.refill()
	shelf.add_casings(Casings.Id.EIGHT, 1)
	_bench = BenchState.new(shelf)
	_bench.design.casing = Casings.Id.EIGHT
	_bench.advance()


func _small() -> ShellDesign:
	var result: ShellDesign = ShellDesign.new()
	result.casing = Casings.Id.THREE
	return result


func _put(tool: Catalogue.Tool, at: Vector2, kind: int) -> int:
	return Laying.stars(_bench, tool, PLATE, at, kind, 1, 1.0)


func test_a_mould_lays_nothing_beside_its_figure() -> void:
	var kind: int = Shells.kind(StarFamilies.Id.PEONY)
	var slots: PackedVector3Array = Laying.slots(_bench, Catalogue.Tool.HEART, PLATE, 1.0)
	var on_it: Vector2 = Vector2(slots[0].x, slots[0].z)
	assert_int(_put(Catalogue.Tool.HEART, on_it, kind)).is_greater(0)
	assert_int(_put(Catalogue.Tool.HEART, Vector2(5.0, 5.0), kind)).is_equal(0)
	assert_int(_bench.refused).is_equal(BenchState.Refusal.BESIDE)


func test_small_shells_need_a_casing_each() -> void:
	assert_int(Laying.shells(_bench, Vector3.ZERO, 1)).is_equal(0)
	assert_int(_bench.refused).is_equal(BenchState.Refusal.NO_STOCK)
	_bench.small_shell = _small()
	var there: int = Laying.shells_left(_bench)
	_bench.stock.add_casings(Casings.Id.THREE, 1 - there)
	assert_int(Laying.shells(_bench, _in_the_middle(-0.4), 1)).is_equal(1)
	assert_int(Laying.shells_left(_bench)).is_equal(0)
	assert_int(Laying.shells(_bench, _in_the_middle(0.4), 1)).is_equal(0)
	assert_int(_bench.refused).is_equal(BenchState.Refusal.NO_CASING)


func _in_the_middle(across: float) -> Vector3:
	return BenchGeometry.on_layer(BenchGeometry.Layer.MIDDLE, Vector2(across, 0.0))
