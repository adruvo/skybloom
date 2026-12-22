extends GdUnitTestSuite
## The town is drawn with one material. These tests hold the imported model to the table.

const TOWN: PackedScene = preload("res://assets/models/town.glb")


func test_the_town_was_imported_with_the_surfaces_of_today() -> void:
	var town: Node = auto_free(TOWN.instantiate())
	(
		assert_int(town.get_meta(OneSurface.FINGERPRINT))
		. override_failure_message(
			"Materials.TABLE changed: delete .godot/imported/town.glb* and import"
		)
		. is_equal(OneSurface.fingerprint(_surfaces(town)))
	)


func test_every_mesh_of_the_town_is_one_surface() -> void:
	var town: Node = auto_free(TOWN.instantiate())
	var meshes: Array[Node] = town.find_children("*", "MeshInstance3D", true, false)
	assert_int(meshes.size()).is_greater(100)
	for node: Node in meshes:
		var instance: MeshInstance3D = node
		assert_int(instance.mesh.get_surface_count()).is_equal(1)


func test_every_surface_of_the_town_has_a_layer_and_fits_into_a_colour() -> void:
	var town: Node = auto_free(TOWN.instantiate())
	for surface: String in _surfaces(town):
		assert_int(OneSurface.layer_of(surface)).is_greater_equal(0)
		var tint: Color = OneSurface.tint_of(surface)
		assert_float(maxf(maxf(tint.r, tint.g), maxf(tint.b, tint.a))).is_less_equal(1.0)
	for layer: String in OneSurface.LAYERS.slice(1):
		assert_bool(ResourceLoader.exists(Materials.FOLDER + layer + "_colour.jpg")).is_true()
	assert_int(OneSurface.layer_of("iron")).is_equal(OneSurface.LAYERS.find("iron"))
	assert_float(OneSurface.metres_of("iron")).is_greater(0.0)


func _surfaces(town: Node) -> PackedStringArray:
	return town.get_meta(OneSurface.SURFACES)
