class_name OneSurface
extends RefCounted
## One material for everything in the bay that never moves. A house has eight materials; drawn
## one by one the town alone was over a thousand draws a frame. Here the textures lie in arrays
## and every vertex says which layer it wants, so a whole house is a single draw.
##
## tools/import/town_import.gd writes the numbers into the mesh when the model is imported:
## colour = tint and glow, second texture coordinate = layer and metres per tile.

const SHADER: Shader = preload("res://src/world/shaders/one_surface.gdshader")
## Order of the texture layers. The first one is plain: windows, lamps, paper lanterns.
const LAYERS: PackedStringArray = [
	"",
	"ground",
	"stone",
	"plaster",
	"whitewash",
	"boards",
	"dark_oak",
	"slate",
	"shingles",
	"deck",
	"oak",
	"iron",
	"cloth",
	"kraft",
]
const MAPS: Dictionary[StringName, String] = {
	&"colours": "_colour.jpg",
	&"normals": "_normal.png",
	&"roughs": "_rough.jpg",
}
## Tints and glows above 1 have to fit into a colour.
const MOST_TINT: float = 2.0
const MOST_GLOW: float = 16.0
## Names under which the import leaves the surfaces it met and the fingerprint of their numbers.
const SURFACES: StringName = &"surfaces"
const FINGERPRINT: StringName = &"fingerprint"

static var _made: ShaderMaterial


static func material() -> ShaderMaterial:
	if _made == null:
		_made = ShaderMaterial.new()
		_made.shader = SHADER
		for map: StringName in MAPS:
			_made.set_shader_parameter(map, _stack(MAPS[map]))
		Depot.let_go(files())
	return _made


static func layer_of(surface: String) -> int:
	var texture: String = Materials.TABLE[surface][0]
	return LAYERS.find(texture)


static func tint_of(surface: String) -> Color:
	var tint: Color = Materials.TABLE[surface][1]
	var glow: float = Materials.TABLE[surface][4]
	return Color(tint.r / MOST_TINT, tint.g / MOST_TINT, tint.b / MOST_TINT, glow / MOST_GLOW)


static func metres_of(surface: String) -> float:
	return Materials.TABLE[surface][2]


## Changes when one of these surfaces changes, so a test can tell that the model must be
## imported again.
static func fingerprint(surfaces: PackedStringArray) -> int:
	var rows: Array = []
	for surface: String in surfaces:
		rows.append(Materials.TABLE[surface])
	return hash([rows, LAYERS, MOST_TINT, MOST_GLOW])


## The pictures of all layers, for Depot.
static func files() -> PackedStringArray:
	var result: PackedStringArray = PackedStringArray()
	for ending: String in MAPS.values():
		for layer: int in range(1, LAYERS.size()):
			result.append(_file(layer, ending))
	return result


static func _file(layer: int, ending: String) -> String:
	return Materials.FOLDER + LAYERS[maxi(layer, 1)] + ending


static func _stack(ending: String) -> Texture2DArray:
	var images: Array[Image] = []
	for layer: int in LAYERS.size():
		images.append(Depot.texture(_file(layer, ending)).get_image())
	var result: Texture2DArray = Texture2DArray.new()
	result.create_from_images(images)
	return result
