extends GdUnitTestSuite
## The text that becomes shader code and the functions the analyser uses are one formula.


## Evaluates a shader line. Expression knows no vec3() and has its own seed().
func _value(text: String, values: Dictionary[String, Variant]) -> Variant:
	var names: PackedStringArray = PackedStringArray(values.keys())
	var expression: Expression = Expression.new()
	(
		assert_int(
			expression.parse(text.replace("vec3(", "Vector3(").replace("seed", "offset"), names)
		)
		. is_equal(OK)
	)
	return expression.execute(values.values())


func test_reach_text_and_function_agree() -> void:
	for k: float in [0.4, 1.45, 3.0]:
		for t: float in [0.0, 0.3, 2.0, 6.0]:
			var text: Variant = _value(Ballistics.REACH_TEXT, {"k": k, "t": t})
			assert_float(Fields.to_float(text)).is_equal_approx(Ballistics.reach(k, t), 0.0001)


func test_position_and_velocity_text_agree_with_the_functions() -> void:
	var origin: Vector3 = Vector3(3.0, 90.0, -2.0)
	var velocity: Vector3 = Vector3(40.0, 21.0, -13.0)
	for t: float in [0.1, 1.0, 4.0]:
		var values: Dictionary[String, Variant] = {
			"origin": origin,
			"velocity": velocity,
			"k": 1.2,
			"t": t,
			"reach": Ballistics.reach(1.2, t),
			"GRAVITY": Ballistics.GRAVITY,
			"WIND": Ballistics.WIND,
		}
		var place: Vector3 = _value(Ballistics.POSITION_TEXT, values)
		assert_vector(place).is_equal_approx(
			Ballistics.position(origin, velocity, 1.2, t), Vector3.ONE * 0.001
		)
		var speed: Vector3 = _value(Ballistics.VELOCITY_TEXT, values)
		assert_vector(speed).is_equal_approx(
			Ballistics.velocity_at(velocity, 1.2, t), Vector3.ONE * 0.001
		)


func test_sway_text_agrees_with_the_function() -> void:
	for t: float in [0.2, 1.7]:
		var angle: float = Fields.to_float(
			_value(Ballistics.SWAY_ANGLE_TEXT, {"hz": 0.7, "t": t, "offset": 0.3})
		)
		var sway: Vector3 = _value(Ballistics.SWAY_TEXT, {"a": angle, "size": 2.0, "t": t})
		assert_vector(sway).is_equal_approx(Ballistics.sway(2.0, 0.7, 0.3, t), Vector3.ONE * 0.001)


func test_light_text_agrees_with_the_function() -> void:
	for t: float in [0.0, 0.02, 0.5, 1.6, 2.2]:
		var values: Dictionary[String, Variant] = {
			"ignite": 0.0,
			"end": 2.1,
			"t": t,
			"LIGHT_UP": Ballistics.LIGHT_UP,
			"FADE_SHARE": Ballistics.FADE_SHARE,
		}
		assert_float(Fields.to_float(_value(Ballistics.LIGHT_TEXT, values))).is_equal_approx(
			Ballistics.light(0.0, 2.1, t), 0.0001
		)


func test_velocity_is_the_slope_of_the_position() -> void:
	var start: Vector3 = Vector3(30.0, 12.0, 5.0)
	var before: Vector3 = Ballistics.position(Vector3.ZERO, start, 0.9, 1.0)
	var after: Vector3 = Ballistics.position(Vector3.ZERO, start, 0.9, 1.001)
	assert_vector((after - before) / 0.001).is_equal_approx(
		Ballistics.velocity_at(start, 0.9, 1.0), Vector3.ONE * 0.05
	)


func test_a_shell_turns_at_the_wanted_height() -> void:
	var speed: float = Ballistics.climb_speed(138.0, 0.1)
	assert_float(Ballistics.climb_height(speed, 0.1)).is_equal_approx(138.0, 0.05)
	var top: float = Ballistics.climb_seconds(speed, 0.1)
	assert_float(Ballistics.velocity_at(Vector3.UP * speed, 0.1, top).y).is_equal_approx(0.0, 0.01)


func test_the_saved_shader_is_up_to_date() -> void:
	assert_str(FileAccess.get_file_as_string(ShaderSource.PATH)).is_equal(ShaderSource.build())
