extends GdUnitTestSuite
## Where the jars of the store stand, and whether every one can be reached with keys.


func test_the_wall_holds_everything_that_is_ever_sold() -> void:
	for evening: int in Calendar.size():
		var plan: StorePlan = StorePlan.new(Catalogue.kinds(evening))
		assert_int(plan.kinds.size()).is_equal(Catalogue.kinds(evening).size())
		assert_float(StorePlan.jar_at(plan.cells[-1]).x).is_less(StorePlan.WIDE)
		var low: int = Catalogue.casings(evening).size() + Goods.MOST_ON_SALE
		assert_float(StorePlan.low_at(low - 1).x).is_less(StorePlan.WIDE)


func test_every_family_has_columns_of_its_own() -> void:
	var plan: StorePlan = StorePlan.new(Catalogue.kinds(Calendar.size() - 1))
	var owners: Dictionary[int, int] = {}
	for index: int in plan.kinds.size():
		var column: int = plan.cells[index] / StorePlan.ROWS
		var family: int = StarKind.family(plan.kinds[index])
		assert_int(owners.get(column, family)).is_equal(family)
		owners[column] = family
	assert_int(plan.families.size()).is_equal(StarFamilies.PLAYABLE)


func test_keys_reach_every_jar() -> void:
	for evening: int in [0, 6, 20, Calendar.size() - 1]:
		var plan: StorePlan = StorePlan.new(Catalogue.kinds(evening))
		var reached: Dictionary[int, bool] = {0: true}
		var open: Array[int] = [0]
		while not open.is_empty():
			var jar: int = open.pop_back()
			for way: int in [-1, 1]:
				for next: int in [plan.beside(jar, way), plan.over(jar, way)]:
					if next >= 0 and not reached.has(next):
						reached[next] = true
						open.append(next)
		assert_int(reached.size()).is_equal(plan.kinds.size())


## Two names on the beam never run into each other, on any evening.
func test_every_sign_has_room_until_the_next_one() -> void:
	for evening: int in Calendar.size():
		var plan: StorePlan = StorePlan.new(Catalogue.kinds(evening))
		for family: int in plan.families:
			var from: float = StorePlan.sign_at(plan.families[family]).x
			assert_float(plan.sign_room(family)).is_greater(0.15)
			for other: int in plan.families:
				var there: float = StorePlan.sign_at(plan.families[other]).x
				if there > from:
					assert_float(from + plan.sign_room(family)).is_less(there)
