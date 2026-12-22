class_name StarIcon
extends ColorRect
## One kind of star as a round icon with its colour and its mark.

const SHADER: Shader = preload("res://src/bench/shaders/star_icon.gdshader")

var _material: ShaderMaterial = ShaderMaterial.new()


func _init(kind: int, wide: float = 44.0) -> void:
	custom_minimum_size = Vector2(wide, wide)
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_material.shader = SHADER
	material = _material
	show_kind(kind)


func show_kind(kind: int) -> void:
	var colour: int = StarKind.colour(kind)
	var second: Color = Color.TRANSPARENT
	var third: Color = Color.TRANSPARENT
	if StarKind.second(kind) != colour:
		second = StarColours.PAINT[StarKind.second(kind)]
	if StarKind.third(kind) != StarKind.second(kind):
		third = StarColours.PAINT[StarKind.third(kind)]
	_material.set_shader_parameter(&"paint", StarColours.PAINT[colour])
	_material.set_shader_parameter(&"second", second)
	_material.set_shader_parameter(&"third", third)
	_material.set_shader_parameter(&"mark", StarColours.mark(colour))
	_material.set_shader_parameter(&"show_marks", 1.0 if Settings.data.star_marks else 0.0)
