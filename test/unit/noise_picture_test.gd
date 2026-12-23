extends GdUnitTestSuite
## Clouds, waves and smoke are drawn once and shared by everything that needs them.


func test_every_picture_is_made_once_and_has_its_small_copies() -> void:
	NoisePicture.prepare()
	for kind: NoisePicture.Kind in NoisePicture.TABLE:
		var picture: Texture2D = NoisePicture.of(kind)
		var side: int = NoisePicture.TABLE[kind][0]
		assert_int(picture.get_width()).is_equal(side)
		assert_bool(picture.get_image().has_mipmaps()).is_true()
		assert_object(NoisePicture.of(kind)).is_same(picture)
	NoisePicture.collect()
	assert_bool(NoisePicture.is_quiet()).is_true()
