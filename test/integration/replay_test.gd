extends GdUnitTestSuite
## The parts of the replay on their own: the line of time, the sky at any moment, and the two
## sheets of a long exposure.

var _sought: float = -INF


func test_a_press_on_the_line_goes_to_that_moment() -> void:
	var tape: ShowTape = _tape()
	var line: TimeLine = auto_free(TimeLine.new(tape))
	add_child(line)
	line.size = Vector2(1000.0, TimeLine.HIGH)
	line.sought.connect(func(moment: float) -> void: _sought = moment)
	_press(line, 0.0)
	assert_float(_sought).is_equal_approx(tape.starts_at(), 0.01)
	_press(line, 1000.0)
	assert_float(_sought).is_equal_approx(tape.ends_at(), 0.01)
	_press(line, 500.0)
	assert_float(_sought).is_equal_approx((tape.starts_at() + tape.ends_at()) * 0.5, 0.01)


func test_only_what_is_near_the_moment_is_in_the_sky() -> void:
	var world: World = auto_free(World.new())
	add_child(world)
	var tape: ShowTape = _tape()
	var sky: ReplaySky = ReplaySky.new(world, tape)
	assert_int(sky.targets().size()).is_equal(4)
	sky.show_at(6.0)
	assert_int(world.bay.sky.flights().size()).is_equal(1)
	sky.show_at(50.0)
	assert_int(world.bay.sky.flights().size()).is_equal(3)
	sky.show_at(6.0)
	assert_int(world.bay.sky.flights().size()).is_equal(1)
	sky.show_at(tape.ends_at() + 60.0)
	assert_int(world.bay.sky.flights().size()).is_equal(0)
	sky.show_at(50.0)
	assert_int(world.bay.sky.flights().size()).is_equal(3)
	sky.close()
	assert_int(world.bay.sky.flights().size()).is_equal(0)
	assert_bool(world.bay.sky.keep_flights).is_false()


func test_the_lighthouse_of_a_replay_does_what_it_did_and_is_given_back() -> void:
	var world: World = auto_free(World.new())
	add_child(world)
	var tape: ShowTape = _tape()
	tape.beacon = Beacon.new(Beacon.Rule.SILENT)
	tape.beacon.note(6.0, 9.0, 1.0)
	var sky: ReplaySky = ReplaySky.new(world, tape)
	for moment: Vector2 in [Vector2(5.0, 1.0), Vector2(8.5, 0.0), Vector2(20.0, 1.0)]:
		sky.show_at(moment.x)
		assert_float(world.bay.beacon).is_equal(moment.y)
	sky.show_at(8.5)
	sky.close()
	assert_float(world.bay.beacon).is_equal(1.0)


func test_the_sheets_of_a_long_exposure_take_turns() -> void:
	var exposure: LongExposure = auto_free(LongExposure.new())
	add_child(exposure)
	var sheets: Array[Node] = exposure.get_children()
	assert_int(sheets.size()).is_equal(2)
	for frame: int in 4:
		for sheet: SubViewport in sheets:
			sheet.render_target_update_mode = SubViewport.UPDATE_DISABLED
		exposure.add_frame()
		var painted: SubViewport = sheets[frame % 2]
		assert_int(painted.render_target_update_mode).is_equal(SubViewport.UPDATE_ONCE)


func _press(line: TimeLine, x: float) -> void:
	for down: bool in [true, false]:
		var press: InputEventMouseButton = InputEventMouseButton.new()
		press.button_index = MOUSE_BUTTON_LEFT
		press.pressed = down
		press.position = Vector2(x, 10.0)
		line._gui_input(press)


## One shell early in the night and a volley late.
func _tape() -> ShowTape:
	var night: OpenNight = OpenNight.new()
	var board: ShowProgramme = night.programme()
	board.add(0, 6.0, 0, 1)
	board.add(1, 50.0, 2, 3)
	night.take(board, Shells.recipes(2))
	return ShowTape.of_night(night)
