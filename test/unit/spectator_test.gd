extends GdUnitTestSuite
## The people of a show night: one draw each, no script, and nobody meets their own double.

const PEOPLE: PackedScene = preload("res://assets/models/people.glb")


func test_everybody_on_the_pier_is_one_mesh_with_one_surface() -> void:
	var everyone: Node = auto_free(PEOPLE.instantiate())
	for row: Array in Audience.PLACES:
		var who: String = row[2]
		var model: MeshInstance3D = everyone.get_node("%s/%s" % [Spectator.CROWD, who])
		assert_int(model.mesh.get_surface_count()).is_equal(1)
		assert_int(model.find_children("*", "", true, false).size()).is_equal(0)


## The import writes only numbers of surfaces; what they look like is read when the game runs.
func test_every_surface_of_the_crowd_can_be_drawn_in_any_clothes() -> void:
	var everyone: Node = auto_free(PEOPLE.instantiate())
	for row: Array in Audience.PLACES:
		var model: Node = everyone.get_node("%s/%s" % [Spectator.CROWD, row[2]])
		var surfaces: PackedStringArray = model.get_meta(Spectator.SURFACES)
		assert_int(surfaces.size()).is_between(5, Spectator.MOST_SURFACES)
		for surface: String in surfaces:
			for clothes: int in 6:
				var worn: String = Spectator.other_clothes(surface, clothes)
				var texture: String = Materials.TABLE[worn][0]
				(
					assert_int(Spectator.LAYERS.find(texture))
					. override_failure_message(worn)
					. is_not_equal(-1)
				)


func test_somebody_in_other_clothes_keeps_the_face() -> void:
	assert_str(Spectator.other_clothes("cloth_red", 0)).is_equal("cloth_red")
	assert_array(Array(Spectator.WARDROBE)).contains([Spectator.other_clothes("cloth_red", 2)])
	assert_array(Array(Spectator.HAIR)).contains([Spectator.other_clothes("hair_white", 2)])
	assert_str(Spectator.other_clothes("skin_tan", 2)).is_equal("skin_tan")
	assert_int(Spectator.kind_of("iris_blue")).is_equal(Spectator.Kind.EYE)
	assert_int(Spectator.kind_of("tweed")).is_equal(Spectator.Kind.CLOTH)
	assert_int(Spectator.kind_of("skin_tan")).is_equal(Spectator.Kind.SKIN)
	assert_int(Spectator.kind_of("brass")).is_equal(Spectator.Kind.PLAIN)


func test_a_crowd_that_has_shown_what_it_feels_costs_no_script() -> void:
	var audience: Audience = auto_free(Audience.new())
	add_child(audience)
	audience.gather(4)
	assert_int(audience.size()).is_equal(4)
	assert_bool(audience.is_processing()).is_false()
	audience.feel(Verdict.Mood.MOVED)
	assert_bool(audience.is_processing()).is_true()
	audience._process(3.0)
	assert_bool(audience.is_processing()).is_false()
	for node: Node in audience.find_children("*", "Spectator", true, false):
		var person: Spectator = node
		var look: ShaderMaterial = person.material_override
		assert_bool(person.is_processing()).is_false()
		assert_float(look.get_shader_parameter(&"joy")).is_equal(1.0)
		assert_float(look.get_shader_parameter(&"wave")).is_equal(1.0)
	audience.disperse()
	assert_int(audience.size()).is_equal(0)


func test_the_whole_town_fits_on_the_pier_without_doubles() -> void:
	var seen: Dictionary[String, bool] = {}
	for row: Array in Audience.PLACES:
		var look: String = "%s %d" % [row[2], row[4]]
		assert_bool(seen.has(look)).override_failure_message(look).is_false()
		seen[look] = true


func test_the_layers_of_a_stack_have_one_size_and_their_small_copies() -> void:
	var stack: Texture2DArray = TextureStack.of(["", "linen", "skin"], "_colour.jpg", true)
	assert_int(stack.get_layers()).is_equal(3)
	assert_int(stack.get_width()).is_equal(512)
	assert_bool(stack.has_mipmaps()).is_true()
	assert_int(TextureStack.files(["", "linen", "skin"], "_colour.jpg").size()).is_equal(2)
