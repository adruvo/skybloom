extends GdUnitTestSuite


func test_the_mouse_places_the_hand() -> void:
	var pointer: Pointer = Pointer.new()
	pointer.place(Vector2(120.0, 40.0))
	assert_vector(pointer.position).is_equal(Vector2(120.0, 40.0))


func test_a_stick_starts_slowly_and_stays_on_the_screen() -> void:
	var pointer: Pointer = Pointer.new()
	var screen: Vector2 = Vector2(1920.0, 1080.0)
	pointer.push(Vector2.RIGHT, 0.05, screen)
	var first: float = pointer.position.x
	for step: int in 20:
		pointer.push(Vector2.RIGHT, 0.05, screen)
	var before: float = pointer.position.x
	pointer.push(Vector2.RIGHT, 0.05, screen)
	assert_float(pointer.position.x - before).is_greater(first)
	for step: int in 200:
		pointer.push(Vector2(1.0, 1.0), 0.05, screen)
	assert_vector(pointer.position).is_equal(screen)


func test_bangs_arrive_after_the_light() -> void:
	assert_float(FireworkSound.delay(343.0)).is_equal_approx(1.0, 0.001)
	assert_float(FireworkSound.gain_at(800.0, 1.0)).is_less(FireworkSound.gain_at(300.0, 1.0))
	assert_float(FireworkSound.gain_at(1.0, 1.0)).is_less_equal(1.0)
	var sound: FireworkSound = auto_free(FireworkSound.new())
	add_child(sound)
	sound.hear(ShellSound.new(ShellSound.Kind.BREAK, 0.0, 1.0), 3430.0)
	assert_int(sound.waiting_count()).is_equal(1)
	sound.silence()
	assert_int(sound.waiting_count()).is_equal(0)
