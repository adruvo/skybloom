class_name PhotoCard
extends Control
## An old photograph of a bloom: the shape is there, the colours have gone brown.

const PAPER: Color = Color("d9c7a0")
const DARK: Color = Color("33261a")
const LIGHT: Color = Color("f1dfb4")
const FRAME: float = 0.07

var _bloom: Bloom


func _init(shell: ShellDesign, wide: float) -> void:
	_bloom = BloomBuilder.build(shell)
	custom_minimum_size = Vector2(wide, wide)
	size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var edge: float = size.x * FRAME
	draw_rect(Rect2(Vector2.ZERO, size), PAPER)
	var inside: Rect2 = Rect2(Vector2(edge, edge), size - Vector2(edge, edge) * 2.0)
	draw_rect(inside, DARK)
	BloomPicture.draw_stars(self, _bloom, inside, _brown)
	# A crease where it was folded into a clock case.
	var fold: float = size.x * 0.62
	draw_line(Vector2(fold, 0.0), Vector2(fold + 4.0, size.y), Color(PAPER, 0.7), 2.0)


static func _brown(_colour: int) -> Color:
	return LIGHT
