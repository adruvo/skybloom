class_name Materials
extends RefCounted
## Every surface of the game by name. The model scripts name their surfaces; dress() gives
## each one the real material. A row is [texture, tint, metres per tile, metal, glow].

const FOLDER: String = "res://assets/textures/"
const EYE: Shader = preload("res://src/world/shaders/eye.gdshader")
const NO_TEXTURE: String = ""
const WHITE: Color = Color(1.0, 1.0, 1.0)

const TABLE: Dictionary[String, Array] = {
	"ground": ["ground", Color(0.42, 0.5, 0.46), 60.0, 0.0, 0.0],
	"needles": ["ground", Color(0.3, 0.44, 0.38), 1.5, 0.0, 0.0],
	"stone": ["stone", WHITE, 2.6, 0.0, 0.0],
	"plaster": ["plaster", WHITE, 3.0, 0.0, 0.0],
	"whitewash": ["whitewash", WHITE, 3.0, 0.0, 0.0],
	"boards_white": ["boards", Color(0.95, 0.94, 0.9), 1.7, 0.0, 0.0],
	"boards_red": ["boards", Color(0.62, 0.2, 0.15), 1.7, 0.0, 0.0],
	"boards_ochre": ["boards", Color(0.85, 0.58, 0.22), 1.7, 0.0, 0.0],
	"boards_blue": ["boards", Color(0.3, 0.46, 0.58), 1.7, 0.0, 0.0],
	"boards_green": ["boards", Color(0.36, 0.5, 0.38), 1.7, 0.0, 0.0],
	"trim": ["boards", Color(0.96, 0.93, 0.85), 1.7, 0.0, 0.0],
	"door": ["dark_oak", Color(1.3, 1.1, 0.9), 1.6, 0.0, 0.0],
	"slate": ["slate", WHITE, 3.0, 0.0, 0.0],
	"shingles": ["shingles", WHITE, 3.0, 0.0, 0.0],
	"deck": ["deck", WHITE, 1.8, 0.0, 0.0],
	"oak": ["oak", Color(0.8, 0.8, 0.84), 1.0, 0.0, 0.0],
	"dark_oak": ["dark_oak", WHITE, 1.6, 0.0, 0.0],
	"bench": ["bench", Color(0.62, 0.62, 0.66), 0.8, 0.0, 0.0],
	"brass": ["brass", Color(0.62, 0.6, 0.58), 0.5, 0.95, 0.0],
	"iron": ["iron", WHITE, 0.8, 0.8, 0.0],
	"paper": ["paper", Color(0.66, 0.63, 0.58), 0.5, 0.0, 0.0],
	"lining": ["paper", Color(0.36, 0.33, 0.31), 0.5, 0.0, 0.0],
	"kraft": ["kraft", WHITE, 0.4, 0.0, 0.0],
	"rope": ["cloth", Color(0.62, 0.48, 0.3), 0.1, 0.0, 0.0],
	"paint_red": ["boards", Color(0.6, 0.16, 0.12), 1.7, 0.0, 0.0],
	"paint_blue": ["boards", Color(0.16, 0.36, 0.5), 1.7, 0.0, 0.0],
	"paint_green": ["boards", Color(0.16, 0.38, 0.32), 1.7, 0.0, 0.0],
	"paint_teal": ["boards", Color(0.12, 0.27, 0.31), 1.7, 0.0, 0.0],
	"sand": ["ground", Color(1.5, 1.2, 0.86), 2.6, 0.0, 0.0],
	"ice": ["whitewash", Color(0.5, 0.66, 0.76), 5.0, 0.0, 0.0],
	"cork": ["kraft", Color(0.8, 0.62, 0.42), 0.2, 0.0, 0.0],
	"leather": ["kraft", Color(0.36, 0.17, 0.1), 0.25, 0.0, 0.0],
	"hull": ["kraft", Color(0.62, 0.45, 0.25), 1.0, 0.0, 0.0],
	"steel": ["iron", Color(2.2, 2.2, 2.2), 0.6, 0.9, 0.0],
	"glaze": [NO_TEXTURE, Color(0.12, 0.3, 0.33), 1.0, 0.0, 0.0],
	"glass": [NO_TEXTURE, Color(0.75, 0.9, 0.9, 0.16), 1.0, 0.0, 0.0],
	"star_red": ["cloth", Color("a8352c"), 0.12, 0.0, 0.0],
	"star_amber": ["cloth", Color("c98a35"), 0.12, 0.0, 0.0],
	"star_gold": ["cloth", Color("b79a52"), 0.12, 0.0, 0.0],
	"star_green": ["cloth", Color("4f8a52"), 0.12, 0.0, 0.0],
	"star_blue": ["cloth", Color("3c5fa8"), 0.12, 0.0, 0.0],
	"star_violet": ["cloth", Color("6d4f9c"), 0.12, 0.0, 0.0],
	"star_pink": ["cloth", Color("bf6486"), 0.12, 0.0, 0.0],
	"star_silver": ["cloth", Color("9fa8b0"), 0.12, 0.0, 0.0],
	"star_white": ["cloth", Color("ddd6c6"), 0.12, 0.0, 0.0],
	"cloth_rust": ["cloth", Color("9a4a2c"), 0.12, 0.0, 0.0],
	"cloth_cream": ["cloth", Color("e6d8ba"), 0.12, 0.0, 0.0],
	"cloth_red": ["cloth", Color("a23327"), 0.12, 0.0, 0.0],
	"cloth_navy": ["cloth", Color("22384f"), 0.12, 0.0, 0.0],
	"cloth_mustard": ["cloth", Color("c08a34"), 0.12, 0.0, 0.0],
	"cloth_teal": ["cloth", Color("2f7672"), 0.12, 0.0, 0.0],
	"cloth_grey": ["cloth", Color("5b6166"), 0.12, 0.0, 0.0],
	"cloth_plum": ["cloth", Color("6a3550"), 0.12, 0.0, 0.0],
	"cloth_white": ["cloth", Color("d9d6cc"), 0.12, 0.0, 0.0],
	"cloth_denim": ["cloth", Color("3f5a78"), 0.1, 0.0, 0.0],
	"cloth_wool": ["cloth", Color("d8c7a2"), 0.2, 0.0, 0.0],
	"cloth_green": ["cloth", Color("2f8a4c"), 0.12, 0.0, 0.0],
	"cloth_captain": ["cloth", Color("2b4a6b"), 0.1, 0.0, 0.0],
	"cloth_moss": ["cloth", Color("55663c"), 0.12, 0.0, 0.0],
	"cloth_ochre": ["cloth", Color("a8752e"), 0.16, 0.0, 0.0],
	"cloth_coal": ["cloth", Color("25242a"), 0.1, 0.0, 0.0],
	"cloth_wine": ["cloth", Color("5c1f2e"), 0.1, 0.0, 0.0],
	"cloth_dust": ["cloth", Color("7c8894"), 0.12, 0.0, 0.0],
	"fur": ["hair", Color("4a3a30"), 0.08, 0.0, 0.0],
	"cat": ["cloth", Color("c98246"), 0.05, 0.0, 0.0],
	"tweed": ["cloth", Color("7d6a4c"), 0.16, 0.0, 0.0],
	"oilskin": [NO_TEXTURE, Color("d29a22"), 1.0, 0.0, 0.0],
	"book_blue": ["kraft", Color("33597a"), 0.3, 0.0, 0.0],
	"book_red": ["kraft", Color("8a3226"), 0.3, 0.0, 0.0],
	"crust": ["kraft", Color(1.25, 1.12, 0.92), 0.18, 0.0, 0.0],
	"hair_grey": ["hair", Color("968d86"), 0.12, 0.0, 0.0],
	"hair_white": ["hair", Color("e4ddd0"), 0.12, 0.0, 0.0],
	"hair_copper": ["hair", Color("b8562c"), 0.12, 0.0, 0.0],
	"hair_black": ["hair", Color("352722"), 0.12, 0.0, 0.0],
	"hair_silver": ["hair", Color("b4b3b0"), 0.12, 0.0, 0.0],
	"hair_sand": ["hair", Color("b08a56"), 0.12, 0.0, 0.0],
	"hair_brown": ["hair", Color("5c3a26"), 0.12, 0.0, 0.0],
	"skin_rosy": [NO_TEXTURE, Color("e3a083"), 1.0, 0.0, 0.0],
	"skin_fair": [NO_TEXTURE, Color("efb797"), 1.0, 0.0, 0.0],
	"skin_tan": [NO_TEXTURE, Color("c98a63"), 1.0, 0.0, 0.0],
	"skin_deep": [NO_TEXTURE, Color("8a5539"), 1.0, 0.0, 0.0],
	"skin_pale": [NO_TEXTURE, Color("e8bfa4"), 1.0, 0.0, 0.0],
	"skin_olive": [NO_TEXTURE, Color("c98d66"), 1.0, 0.0, 0.0],
	"lip_rose": [NO_TEXTURE, Color("a8493f"), 1.0, 0.0, 0.0],
	"lip_dark": [NO_TEXTURE, Color("7d4034"), 1.0, 0.0, 0.0],
	"lip_plum": [NO_TEXTURE, Color("6b2f34"), 1.0, 0.0, 0.0],
	"iris_brown": [NO_TEXTURE, Color("5a3218"), 1.0, 0.0, 0.0],
	"iris_green": [NO_TEXTURE, Color("4d7a45"), 1.0, 0.0, 0.0],
	"iris_grey": [NO_TEXTURE, Color("7f8c94"), 1.0, 0.0, 0.0],
	"iris_blue": [NO_TEXTURE, Color("4a7f9e"), 1.0, 0.0, 0.0],
	"lash": [NO_TEXTURE, Color("20120d"), 1.0, 0.0, 0.0],
	"teeth": [NO_TEXTURE, Color("efe6d4"), 1.0, 0.0, 0.0],
	"flame": [NO_TEXTURE, Color("ffc777"), 1.0, 0.0, 5.0],
	"enamel_blue": [NO_TEXTURE, Color("2c566c"), 1.0, 0.0, 0.0],
	"crockery": [NO_TEXTURE, Color("b9b09c"), 1.0, 0.0, 0.0],
	"leaf": [NO_TEXTURE, Color("4c7434"), 1.0, 0.0, 0.0],
	"enamel": [NO_TEXTURE, Color("f2ece0"), 1.0, 0.0, 0.0],
	"ink": [NO_TEXTURE, Color("0b0806"), 1.0, 0.0, 0.0],
	"tongue": [NO_TEXTURE, Color("a04a48"), 1.0, 0.0, 0.0],
	"mouth_dark": [NO_TEXTURE, Color("3a0f10"), 1.0, 0.0, 0.0],
	"boot": ["kraft", Color("2d211a"), 0.3, 0.0, 0.0],
	"window_lit": [NO_TEXTURE, Color(1.0, 0.66, 0.3), 1.0, 0.0, 1.9],
	"window_dark": [NO_TEXTURE, Color(0.05, 0.08, 0.1), 1.0, 0.0, 0.0],
	"lamp": [NO_TEXTURE, Color(1.0, 0.68, 0.32), 1.0, 0.0, 7.0],
	"paper_lamp": [NO_TEXTURE, Color(1.0, 0.56, 0.26), 1.0, 0.0, 3.2],
	"chosen": [NO_TEXTURE, Color(1.0, 0.7, 0.32, 0.42), 1.0, 0.0, 1.1],
	"chosen_bead": [NO_TEXTURE, Color(1.0, 0.62, 0.24), 1.0, 0.0, 1.6],
	"beacon": [NO_TEXTURE, Color(1.0, 0.9, 0.7), 1.0, 0.0, 12.0],
}

static var _made: Dictionary[String, Material] = {}


static func named(surface: String) -> Material:
	if not _made.has(surface):
		_made[surface] = _eye(surface) if surface.begins_with("iris_") else _make(surface)
	return _made[surface]


## Gives every surface below a node its material.
static func dress(root: Node) -> void:
	for node: Node in root.find_children("*", "MeshInstance3D", true, false):
		var instance: MeshInstance3D = node
		for surface: int in instance.mesh.get_surface_count():
			var stub: Material = instance.mesh.surface_get_material(surface)
			if stub != null and TABLE.has(stub.resource_name):
				instance.mesh.surface_set_material(surface, named(stub.resource_name))


static func _make(surface: String) -> StandardMaterial3D:
	var row: Array = TABLE[surface]
	var texture: String = row[0]
	var tint: Color = row[1]
	var metres: float = row[2]
	var glow: float = row[4]
	var result: StandardMaterial3D = StandardMaterial3D.new()
	result.resource_name = surface
	result.albedo_color = tint
	# People carry their contact shadows and blush in the vertex colours.
	result.vertex_color_use_as_albedo = true
	result.metallic = row[3]
	result.roughness = 0.18 if texture == NO_TEXTURE else 1.0
	result.uv1_scale = Vector3.ONE / metres
	result.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	if texture != NO_TEXTURE:
		result.albedo_texture = _load(texture + "_colour.jpg")
		result.normal_enabled = true
		result.normal_texture = _load(texture + "_normal.png")
		result.roughness_texture = _load(texture + "_rough.jpg")
	if surface.begins_with("hair_"):
		result.anisotropy_enabled = true
		result.anisotropy = 0.65
	if surface.begins_with("skin_"):
		result.roughness = 0.64
		result.subsurf_scatter_enabled = true
		result.subsurf_scatter_strength = 0.35
		result.subsurf_scatter_skin_mode = true
	if tint.a < 1.0:
		result.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		result.roughness = 0.06
	if glow > 0.0:
		result.albedo_color = tint * 0.3
		result.emission_enabled = true
		result.emission = tint
		result.emission_energy_multiplier = glow
	return result


static func _eye(surface: String) -> ShaderMaterial:
	var result: ShaderMaterial = ShaderMaterial.new()
	result.resource_name = surface
	result.shader = EYE
	result.set_shader_parameter(&"iris", TABLE[surface][1])
	return result


static func _load(file: String) -> Texture2D:
	var texture: Texture2D = load(FOLDER + file)
	return texture
