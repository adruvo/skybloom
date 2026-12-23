extends GdUnitTestSuite
## Large files are read once, on another thread when there is time.


func test_everything_the_depot_may_be_asked_for_exists() -> void:
	for path: String in Depot.for_the_bay() + Depot.for_the_game():
		assert_bool(ResourceLoader.exists(path)).override_failure_message(path).is_true()


func test_a_file_that_was_asked_for_is_the_one_that_is_kept() -> void:
	var path: String = Materials.files()[0]
	Depot.ask_for([path])
	var first: Texture2D = Depot.texture(path)
	assert_object(first).is_not_null()
	assert_object(Depot.texture(path)).is_same(first)
	assert_bool(Depot.is_quiet()).is_true()
	# Asked for again it is still the same, and nobody reads it twice.
	Depot.ask_for([path])
	assert_object(Depot.texture(path)).is_same(first)
	Depot.let_go([path])
	assert_object(Depot.texture(path)).is_not_null()


func test_every_model_gives_a_new_copy() -> void:
	var first: Node3D = auto_free(Depot.model(Depot.STORE))
	var second: Node3D = auto_free(Depot.model(Depot.STORE))
	assert_object(first).is_not_same(second)


func test_scripts_are_read_a_few_at_a_time_until_none_is_left() -> void:
	var left: PackedStringArray = Depot.scripts()
	assert_array(Array(left)).contains(["res://src/game/game.gd", "res://src/world/depot.gd"])
	var rounds: int = 0
	while not left.is_empty():
		var before: int = left.size()
		left = Depot.read_some(left)
		assert_int(left.size()).is_less(before)
		rounds += 1
	assert_int(rounds).is_greater(0)


func test_what_was_asked_for_is_taken_over_at_the_end() -> void:
	var path: String = Materials.files()[1]
	Depot.let_go([path])
	Depot.ask_for([path])
	Depot.collect()
	assert_bool(Depot.is_quiet()).is_true()
	assert_object(Depot.texture(path)).is_not_null()


## The slow surfaces are ready before the menu shows the bay, the others follow one by one.
func test_the_card_meets_every_surface_in_the_menu() -> void:
	var warm_up: WarmUp = auto_free(WarmUp.new())
	add_child(warm_up)
	assert_int(warm_up.get_child_count()).is_equal(WarmUp.SLOW.size())
	await warm_up.go_on()
	assert_int(warm_up.get_child_count()).is_equal(Materials.TABLE.size())
	for file: String in WarmUp.files():
		assert_array(Array(Depot.for_the_bay())).contains([file])
