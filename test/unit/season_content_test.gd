extends GdUnitTestSuite
## What the tables of the four seasons promise each other.


func test_every_commission_is_in_the_calendar_once() -> void:
	var asked: PackedStringArray = PackedStringArray()
	for evening: int in Calendar.size():
		asked.append_array(Calendar.visits(evening))
	var seasons: Array[PackedStringArray] = [
		WishesAutumn.ids(), WishesWinter.ids(), WishesSpring.ids(), WishesSummer.ids()
	]
	var all: PackedStringArray = PackedStringArray()
	for season: PackedStringArray in seasons:
		assert_int(season.size()).is_greater(15)
		all.append_array(season)
	assert_int(asked.size()).is_equal(all.size())
	for id: String in all:
		assert_int(asked.count(id)).override_failure_message(id).is_equal(1)


func test_old_shells_have_gaps_that_can_be_filled() -> void:
	for shell: ShellDesign in [
		OldShells.eaten_loaf(), OldShells.last_willow(), OldShells.apprentice_half()
	]:
		assert_bool(shell.is_empty()).is_false()
		assert_int(shell.lower.size()).is_less(shell.half_capacity())


func test_every_launch_place_has_its_own_mortars_and_view() -> void:
	var seen: Array[Vector3] = []
	for place: int in Shows.Place.size():
		var middle: Vector3 = Bay.mortar(1, 3, place as Shows.Place)
		assert_array(seen).not_contains([middle])
		seen.append(middle)
		assert_float(Bay.mortar(0, 3, place as Shows.Place).x).is_less(middle.x)
		if place != Shows.Place.PIER:
			assert_bool(CameraRig.OUTSIDE.has("pier" + CameraRig.SITES[place])).is_true()
			assert_bool(CameraRig.OUTSIDE.has("crowd" + CameraRig.SITES[place])).is_true()


## Without this somebody who has spent everything could not answer the last visitor.
func test_the_free_basics_are_enough_for_the_longest_evening() -> void:
	var most: int = 0
	for evening: int in Calendar.size():
		most = maxi(most, Calendar.visits(evening).size())
	assert_int(Catalogue.FREE_CASINGS).is_greater_equal(most)
	var stars: int = Casings.capacity(Casings.Id.THREE) * most
	assert_int(Catalogue.FREE_STARS * Catalogue.FREE_KINDS.size()).is_greater_equal(stars)
