extends GdUnitTestSuite
## The check that guards calm mode has to see a flash when there is one, and must not see one in a
## place that is full of steady sparks.

const FlashCheck: GDScript = preload("res://tools/flash_check.gd")
const SIZE: Vector2i = Vector2i(384, 216)


func test_a_strobe_is_counted() -> void:
	# On and off six times in a second, over the whole picture.
	(
		assert_int(_most_flashes(func(frame: int) -> Image: return _plain(frame / 3 % 2)))
		. is_between(5, 6)
	)


func test_a_slow_swell_is_no_flash() -> void:
	assert_int(_most_flashes(func(frame: int) -> Image: return _plain(frame / 45 % 2))).is_less(2)


## A tenth of the points shines, each frame others: to the eye that is an even glow.
func test_steady_sparks_are_no_flash() -> void:
	assert_int(_most_flashes(_sparks)).is_equal(0)


func _most_flashes(picture_at: Callable) -> int:
	var check: Node = auto_free(FlashCheck.new())
	check.call("_prepare")
	for frame: int in 60:
		check.set("_frame", frame)
		var picture: Image = picture_at.call(frame)
		check.call("_look", picture)
	return check.get("_worst_count")


func _plain(light: int) -> Image:
	var picture: Image = Image.create(SIZE.x, SIZE.y, false, Image.FORMAT_RGB8)
	picture.fill(Color.WHITE if light == 1 else Color.BLACK)
	return picture


func _sparks(frame: int) -> Image:
	var picture: Image = _plain(0)
	for spark: int in SIZE.x * SIZE.y / 10:
		var place: int = spark * 10 + (spark * 7 + frame * 3) % 10
		picture.set_pixel(place % SIZE.x, place / SIZE.x, Color.WHITE)
	return picture
