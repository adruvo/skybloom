class_name LongExposure
extends Node
## Leaves the shutter open: adds up the pictures of the screen so that every spark draws its
## whole way. Two sheets take turns, each is painted with the brightest of the other and of the
## new picture.

const SHADER: Shader = preload("res://src/replay/shaders/brightest.gdshader")

var _sheets: Array[SubViewport] = []
var _paint: Array[ShaderMaterial] = []
var _count: int = 0


func _ready() -> void:
	var screen: Texture2D = get_viewport().get_texture()
	for index: int in 2:
		var sheet: SubViewport = SubViewport.new()
		sheet.size = Vector2i(screen.get_size())
		sheet.disable_3d = true
		sheet.render_target_update_mode = SubViewport.UPDATE_DISABLED
		var brush: ColorRect = ColorRect.new()
		brush.size = Vector2(sheet.size)
		var paint: ShaderMaterial = ShaderMaterial.new()
		paint.shader = SHADER
		paint.set_shader_parameter(&"frame", screen)
		brush.material = paint
		sheet.add_child(brush)
		add_child(sheet)
		_sheets.append(sheet)
		_paint.append(paint)
	for index: int in 2:
		_paint[index].set_shader_parameter(&"so_far", _sheets[1 - index].get_texture())


## Adds what is on the screen. Call once a frame.
func add_frame() -> void:
	var sheet: int = _count % 2
	if _count == 0:
		# The other sheet has not been painted yet.
		_paint[0].set_shader_parameter(&"so_far", _black())
	elif _count == 2:
		_paint[0].set_shader_parameter(&"so_far", _sheets[1].get_texture())
	_sheets[sheet].render_target_update_mode = SubViewport.UPDATE_ONCE
	_count += 1


static func _black() -> Texture2D:
	var dark: Image = Image.create_empty(4, 4, false, Image.FORMAT_RGB8)
	return ImageTexture.create_from_image(dark)


## The finished picture. Wait for the end of the frame after the last add_frame().
func develop() -> Image:
	return _sheets[(_count - 1) % 2].get_texture().get_image()
