class_name PictureSlate
extends Node3D
## The small slate at the back of the bench. It shows the bloom that lies in the bowl right
## now, so the hand learns what it does before anything flies.

const DRAWING: Shader = preload("res://src/bench/shaders/chalk.gdshader")
const STONE: Texture2D = preload("res://assets/textures/slate_work_colour.jpg")
const GRAIN: Texture2D = preload("res://assets/textures/slate_work_rough.jpg")
const PLACE: Vector3 = Vector3(0.455, 0.0, -0.345)
const LEAN: Vector3 = Vector3(-0.72, -0.26, 0.0)
const PIXELS: int = 640
## Seconds without a change before the drawing is measured and opens once.
const REST: float = 0.35
## Fewer stars have a colour but no shape that anybody could name.
const FIGURE_FROM: int = 8

## What the sky would show, in words.
var words: String = ""

var _view: BenchView
var _canvas: SubViewport = SubViewport.new()
var _drawing: SlateDrawing = SlateDrawing.new()
var _seen: int = 0
var _waits: float = -1.0


func _init(view: BenchView) -> void:
	_view = view
	position = PLACE
	rotation = LEAN
	_canvas.size = Vector2i(PIXELS, PIXELS)
	_canvas.transparent_bg = true
	_canvas.disable_3d = true
	_canvas.render_target_update_mode = SubViewport.UPDATE_ONCE
	_canvas.add_child(_drawing)
	add_child(_canvas)
	add_child(view.workshop.copy_of("PictureSlate"))
	var face: MeshInstance3D = view.workshop.copy_of("PictureFace")
	var chalk: ShaderMaterial = ShaderMaterial.new()
	chalk.shader = DRAWING
	chalk.set_shader_parameter(&"stone", STONE)
	chalk.set_shader_parameter(&"grain", GRAIN)
	chalk.set_shader_parameter(&"drawing", _canvas.get_texture())
	face.material_override = chalk
	add_child(face)


## Point on the bench below the middle of the slate, for the words that go with it.
func foot() -> Vector3:
	return to_global(Vector3.ZERO)


func refresh() -> void:
	var design: ShellDesign = _view.state.design
	var print_of: int = hash([design.to_dict(), _is_charged()])
	if print_of == _seen:
		return
	_seen = print_of
	_waits = REST
	# Old words next to a new bowl would teach something wrong.
	words = ""
	_draw(false)


func _process(delta: float) -> void:
	if _drawing.is_opening():
		_canvas.render_target_update_mode = SubViewport.UPDATE_ONCE
	if _waits < 0.0:
		return
	_waits -= delta
	if _waits < 0.0:
		_draw(true)
		_measure()


func _draw(opens: bool) -> void:
	_drawing.show_design(_view.state.design, opens, _is_charged())
	_canvas.render_target_update_mode = SubViewport.UPDATE_ONCE


func _measure() -> void:
	var design: ShellDesign = _view.state.design
	words = ""
	if design.is_empty():
		return
	var said: PackedStringArray = TraitWords.words(
		BloomAnalyser.measure(BloomBuilder.build(design))
	)
	if not _is_charged():
		# How large, long and loud it gets is not decided yet.
		said = said.slice(0, 2 if design.positions().size() >= FIGURE_FROM else 1)
	var colours: String = tr(ShellPalette.word(design))
	words = "%s. %s." % [_opened(", ".join(said)), _opened(colours)]


func _is_charged() -> bool:
	return _view.state.step >= BenchState.Step.CHARGE


static func _opened(sentence: String) -> String:
	return sentence.left(1).to_upper() + sentence.substr(1)
