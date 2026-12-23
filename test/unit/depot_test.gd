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
