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

## What the sky would show, in words.
var words: String = ""

var _view: BenchView
var _canvas: SubViewport = SubViewport.new()
var _drawing: SlateDrawing = SlateDrawing.new()
var _seen: int = 0
var _waits: float = -1.0
## Being worked out, one look a frame. The words appear when it is sure.
var _coming: BloomForecast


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
	_coming = null
	_draw(false)


func _process(delta: float) -> void:
	if _drawing.is_opening():
		_canvas.render_target_update_mode = SubViewport.UPDATE_ONCE
	if _coming != null and _coming.look():
		_write()
	if _waits < 0.0:
		return
	_waits -= delta
	if _waits < 0.0 and not _view.state.design.is_empty():
		_draw(true)
		_coming = BloomForecast.new(_view.state.design, _is_charged(), _is_wrapped())


func _draw(opens: bool) -> void:
	var design: ShellDesign = BloomForecast.finished_like(
		_view.state.design, _is_charged(), _is_wrapped()
	)
	_drawing.show_design(design, opens, _is_charged())
	if _is_charged():
		_drawing.hold_hands(_shown_size())
	_canvas.render_target_update_mode = SubViewport.UPDATE_ONCE


## The size somebody shows with their hands, when it may be neither more nor less.
func _shown_size() -> Vector2:
	for wanted: WishTrait in _view.wish().traits:
		if wanted.kind == WishTrait.Kind.SIZE and is_finite(wanted.low) and is_finite(wanted.high):
			return Vector2(wanted.low, wanted.high)
	return Vector2.ZERO


func _write() -> void:
	var said: PackedStringArray = TraitWords.forecast(_coming, _is_charged())
	var colours: String = tr(ShellPalette.word(_view.state.design))
	words = "%s. %s." % [_opened(", ".join(said)), _opened(colours)]
	_coming = null


func _is_wrapped() -> bool:
	return _view.state.step > BenchState.Step.WRAP


func _is_charged() -> bool:
	return _view.state.step >= BenchState.Step.CHARGE


static func _opened(sentence: String) -> String:
	return sentence.left(1).to_upper() + sentence.substr(1)
