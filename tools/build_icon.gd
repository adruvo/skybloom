extends SceneTree
## Draws the app icon and the start picture in code and writes them to assets/icon.
## The picture itself is tools/icon_art.gd. Needs a real window: tools\build_icon.cmd

const ART: String = "res://tools/icon_art.gd"
const OUT: String = "res://assets/icon"
const SIDE: int = 1536
const ICON: int = 512
const SPLASH: int = 768
## Corner of the icon as a share of its side.
const CORNER: float = 0.2

var _frame: int = 0
var _canvas: SubViewport


func _init() -> void:
	var script: GDScript = load(ART)
	var art: Control = script.new()
	art.size = Vector2(SIDE, SIDE)
	_canvas = SubViewport.new()
	_canvas.size = Vector2i(SIDE, SIDE)
	_canvas.transparent_bg = true
	_canvas.msaa_2d = Viewport.MSAA_8X
	_canvas.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_canvas.add_child(art)
	root.add_child(_canvas)


func _process(_delta: float) -> bool:
	_frame += 1
	if _frame < 8:
		return false
	var picture: Image = _canvas.get_texture().get_image()
	picture.convert(Image.FORMAT_RGBA8)
	_round(picture)
	_save(picture, ICON, "icon")
	_save(picture, SPLASH, "splash")
	print("Icons written to %s" % OUT)
	return true


func _round(picture: Image) -> void:
	var radius: float = CORNER * float(SIDE)
	var half: float = float(SIDE) * 0.5
	for y: int in SIDE:
		for x: int in SIDE:
			var off: Vector2 = (Vector2(x, y) + Vector2(0.5, 0.5) - Vector2(half, half)).abs()
			var corner: Vector2 = (off - Vector2.ONE * (half - radius)).max(Vector2.ZERO)
			if corner.length() > radius:
				picture.set_pixel(x, y, Color(0.0, 0.0, 0.0, 0.0))


func _save(source: Image, side: int, file: String) -> void:
	var copy: Image = source.duplicate()
	copy.resize(side, side, Image.INTERPOLATE_LANCZOS)
	var error: Error = copy.save_png(ProjectSettings.globalize_path("%s/%s.png" % [OUT, file]))
	if error != OK:
		printerr("Cannot save %s: %s" % [file, error_string(error)])
