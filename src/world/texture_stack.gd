class_name TextureStack
extends RefCounted
## Pictures of several surfaces as the layers of one texture, so that one material can draw them
## all.


## The layers in this order. The first one has no picture of its own (plain surfaces) and gets the
## second one's. halved: half as wide and high, for what nobody sees from close by.
static func of(names: PackedStringArray, ending: String, halved: bool = false) -> Texture2DArray:
	var images: Array[Image] = []
	for file: String in _all(names, ending):
		var image: Image = Depot.texture(file).get_image()
		images.append(_smaller(image) if halved else image)
	var result: Texture2DArray = Texture2DArray.new()
	result.create_from_images(images)
	return result


## The files behind the layers, for Depot.
static func files(names: PackedStringArray, ending: String) -> PackedStringArray:
	return _all(names, ending).slice(1)


static func _all(names: PackedStringArray, ending: String) -> PackedStringArray:
	var result: PackedStringArray = PackedStringArray()
	for layer: int in names.size():
		result.append(Materials.FOLDER + names[maxi(layer, 1)] + ending)
	return result


## Without its largest copy. The smaller ones are in the file already, packed as the card wants
## them.
static func _smaller(image: Image) -> Image:
	@warning_ignore("integer_division")
	var side: int = image.get_width() / 2
	var rest: PackedByteArray = image.get_data().slice(image.get_mipmap_offset(1))
	return Image.create_from_data(side, side, true, image.get_format(), rest)
