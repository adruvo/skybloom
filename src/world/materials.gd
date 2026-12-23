class_name Materials
extends RefCounted
## Every surface of the game by name. The model scripts name their surfaces; dress() gives
## each one the real material. A row is [texture, tint, metres per tile, metal, glow].

const FOLDER: String = "res://assets/textures/"
## Colour, relief and roughness of a texture are three files.
const ENDINGS: PackedStringArray = ["_colour.jpg", "_normal.png", "_rough.jpg"]
const EYE: Shader = preload("res://src/world/shaders/eye.gdshader")
const CLOTH: Shader = preload("res://src/world/shaders/cloth.gdshader")
const CREASES: String = "creases"
## Surfaces without a texture are polished, but for these.
const POLISHED: float = 0.18
const ROUGHNESS: Dictionary[String, float] = {
	"leaf": 0.62, "flour": 0.95, "chalk": 0.95, "oilskin": 0.36, "oilskin_rust": 0.42
}
## What people wear begins with one of these.
const WORN: PackedStringArray = ["cloth_", "knit_", "tweed"]
const NO_TEXTURE: String = ""
## What glows is darker by itself, or its light would lie over a bright surface.
const LIT_TINT: float = 0.3
const WHITE: Color = Color(1.0, 1.0, 1.0)

const TABLE: Dictionary[String, Array] = {
	"ground": ["ground", Color(0.24, 0.48, 0.47), 60.0, 0.0, 0.0],
	"needles": ["ground", Color(0.17, 0.4, 0.36), 1.5, 0.0, 0.0],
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
	"benchtop": ["benchtop", WHITE, 1.0, 0.0, 0.0],
	"work_slate": ["slate_work", WHITE, 1.0, 0.0, 0.0],
	"work_slate_edge": ["slate_work", Color(0.7, 0.75, 0.8), 1.0, 0.0, 0.0],
	"papers": ["papers", Color(0.74, 0.74, 0.76), 1.0, 0.0, 0.0],
	"case": ["bench", Color(0.42, 0.36, 0.34), 0.8, 0.0, 0.0],
	"dust_sheet": ["cloth", Color("8f979c"), 0.3, 0.0, 0.0],
	"fuse_cord": ["cloth", Color("5f6a3e"), 0.05, 0.0, 0.0],
	"bristle": ["hair", Color("6b5236"), 0.05, 0.0, 0.0],
	"tin": ["iron", Color(1.7, 1.75, 1.85), 0.5, 0.75, 0.0],
	"brass": ["brass", Color(0.74, 0.72, 0.7), 0.5, 0.8, 0.0],
	"iron": ["iron", WHITE, 0.8, 0.8, 0.0],
	"paper": ["paper", Color(0.66, 0.63, 0.58), 0.5, 0.0, 0.0],
	"lining": ["paper", Color(0.36, 0.33, 0.31), 0.5, 0.0, 0.0],
	"kraft": ["kraft", Color(0.8, 0.84, 0.92), 0.4, 0.0, 0.0],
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
	"glass": [NO_TEXTURE, Color(0.75, 0.9, 0.9, 0.1), 1.0, 0.0, 0.0],
	"star_red": ["cloth", Color("a8352c"), 0.12, 0.0, 0.0],
	"star_amber": ["cloth", Color("c98a35"), 0.12, 0.0, 0.0],
	"star_gold": ["cloth", Color("b79a52"), 0.12, 0.0, 0.0],
	"star_green": ["cloth", Color("4f8a52"), 0.12, 0.0, 0.0],
	"star_blue": ["cloth", Color("3c5fa8"), 0.12, 0.0, 0.0],
	"star_violet": ["cloth", Color("6d4f9c"), 0.12, 0.0, 0.0],
	"star_pink": ["cloth", Color("bf6486"), 0.12, 0.0, 0.0],
	"star_silver": ["cloth", Color("9fa8b0"), 0.12, 0.0, 0.0],
	"star_white": ["cloth", Color("ddd6c6"), 0.12, 0.0, 0.0],
	"cloth_rust": ["linen", Color("9a4a2c"), 0.13, 0.0, 0.0],
	"cloth_cream": ["linen", Color("e6d8ba"), 0.13, 0.0, 0.0],
	"cloth_red": ["linen", Color("a23327"), 0.13, 0.0, 0.0],
	"cloth_navy": ["twill", Color("22384f"), 0.2, 0.0, 0.0],
	"cloth_mustard": ["knit", Color("c08a34"), 0.13, 0.0, 0.0],
	"cloth_teal": ["twill", Color("2f7672"), 0.2, 0.0, 0.0],
	"cloth_grey": ["twill", Color("5b6166"), 0.2, 0.0, 0.0],
	"cloth_plum": ["twill", Color("6a3550"), 0.2, 0.0, 0.0],
	"cloth_white": ["linen", Color("d9d6cc"), 0.13, 0.0, 0.0],
	"cloth_denim": ["twill", Color("3f5a78"), 0.2, 0.0, 0.0],
	"cloth_wool": ["knit", Color("d8c7a2"), 0.13, 0.0, 0.0],
	"cloth_green": ["linen", Color("2f8a4c"), 0.13, 0.0, 0.0],
	"cloth_captain": ["twill", Color("2b4a6b"), 0.2, 0.0, 0.0],
	"cloth_moss": ["linen", Color("55663c"), 0.13, 0.0, 0.0],
	"cloth_ochre": ["linen", Color("a8752e"), 0.13, 0.0, 0.0],
	"cloth_coal": ["twill", Color("25242a"), 0.2, 0.0, 0.0],
	"cloth_wine": ["twill", Color("5c1f2e"), 0.2, 0.0, 0.0],
	"cloth_dust": ["twill", Color("7c8894"), 0.2, 0.0, 0.0],
	"fur": ["hair", Color("4a3a30"), 0.08, 0.0, 0.0],
	"cat": ["cloth", Color("c98246"), 0.05, 0.0, 0.0],
	"knit_red": ["knit", Color("a23327"), 0.12, 0.0, 0.0],
	"knit_cream": ["knit", Color("e6d8ba"), 0.12, 0.0, 0.0],
	"knit_slate": ["knit", Color("56636f"), 0.13, 0.0, 0.0],
	"knit_navy": ["knit", Color("26364f"), 0.12, 0.0, 0.0],
	"cloth_signal": ["twill", Color("a8382a"), 0.2, 0.0, 0.0],
	"tweed": ["twill", Color("7d6a4c"), 0.2, 0.0, 0.0],
	"oilskin": [NO_TEXTURE, Color("d29a22"), 1.0, 0.0, 0.0],
	"oilskin_rust": [NO_TEXTURE, Color("a34a24"), 1.0, 0.0, 0.0],
	"broth": [NO_TEXTURE, Color("b98a3e"), 1.0, 0.0, 0.0],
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
	"skin_rosy": ["skin", Color("e3a083"), 0.14, 0.0, 0.0],
	"skin_fair": ["skin", Color("efb797"), 0.14, 0.0, 0.0],
	"skin_tan": ["skin", Color("c98a63"), 0.14, 0.0, 0.0],
	"skin_deep": ["skin", Color("8a5539"), 0.14, 0.0, 0.0],
	"skin_pale": ["skin", Color("e8bfa4"), 0.14, 0.0, 0.0],
	"skin_olive": ["skin", Color("c98d66"), 0.14, 0.0, 0.0],
	"lip_rose": ["lips", Color("a8493f"), 0.05, 0.0, 0.0],
	"lip_dark": ["lips", Color("7d4034"), 0.05, 0.0, 0.0],
	"lip_plum": ["lips", Color("6b2f34"), 0.05, 0.0, 0.0],
	"iris_brown": [NO_TEXTURE, Color("5a3218"), 1.0, 0.0, 0.0],
	"iris_green": [NO_TEXTURE, Color("4d7a45"), 1.0, 0.0, 0.0],
	"iris_grey": [NO_TEXTURE, Color("7f8c94"), 1.0, 0.0, 0.0],
	"iris_blue": [NO_TEXTURE, Color("4a7f9e"), 1.0, 0.0, 0.0],
	"lash": [NO_TEXTURE, Color("20120d"), 1.0, 0.0, 0.0],
	"teeth": [NO_TEXTURE, Color("efe6d4"), 1.0, 0.0, 0.0],
	"flame": [NO_TEXTURE, Color("ffc777"), 1.0, 0.0, 5.0],
	"enamel_blue": [NO_TEXTURE, Color("2c566c"), 1.0, 0.0, 0.0],
	"crockery": [NO_TEXTURE, Color("b9b09c"), 1.0, 0.0, 0.0],
	"bakelite": [NO_TEXTURE, Color("120f10"), 1.0, 0.0, 0.0],
	"chalk": [NO_TEXTURE, Color("dcdcd2"), 1.0, 0.0, 0.0],
	"flour": [NO_TEXTURE, Color("d8c7a4"), 1.0, 0.0, 0.0],
	"tea": [NO_TEXTURE, Color("2e1408"), 1.0, 0.0, 0.0],
	"glass_brown": [NO_TEXTURE, Color("3a1c0b"), 1.0, 0.0, 0.0],
	"wet": [NO_TEXTURE, Color("0b1418"), 1.0, 0.0, 0.0],
	"stove_fire": [NO_TEXTURE, Color("ff7a2a"), 1.0, 0.0, 3.0],
	"leaf": [NO_TEXTURE, Color("4c7434"), 1.0, 0.0, 0.0],
	"enamel": [NO_TEXTURE, Color("f2ece0"), 1.0, 0.0, 0.0],
	"ink": [NO_TEXTURE, Color("0b0806"), 1.0, 0.0, 0.0],
	"tongue": [NO_TEXTURE, Color("a04a48"), 1.0, 0.0, 0.0],
	"mouth_dark": [NO_TEXTURE, Color("3a0f10"), 1.0, 0.0, 0.0],
	"boot": ["kraft", Color("2d211a"), 0.3, 0.0, 0.0],
	"window_lit": [NO_TEXTURE, Color(1.0, 0.66, 0.3), 1.0, 0.0, 1.9],
	"window_dark": [NO_TEXTURE, Color(0.05, 0.08, 0.1), 1.0, 0.0, 0.0],
	"lamp": [NO_TEXTURE, Color(1.0, 0.68, 0.32), 1.0, 0.0, 7.0],
	"paper_lamp": [NO_TEXTURE, Color(1.0, 0.5, 0.2), 1.0, 0.0, 1.5],
	"chosen": [NO_TEXTURE, Color(1.0, 0.7, 0.32, 0.42), 1.0, 0.0, 1.1],
	"chosen_bead": [NO_TEXTURE, Color(1.0, 0.62, 0.24), 1.0, 0.0, 1.6],
	"beacon": [NO_TEXTURE, Color(1.0, 0.9, 0.7), 1.0, 0.0, 12.0],
}

static var _made: Dictionary[String, Material] = {}


static func named(surface: String) -> Material:
	if not _made.has(surface):
		if surface.begins_with("iris_"):
			_made[surface] = _eye(surface)
		elif is_worn(surface):
			_made[surface] = _cloth(surface)
		else:
			_made[surface] = _make(surface)
	return _made[surface]


static func is_worn(surface: String) -> bool:
	for begins: String in WORN:
		if surface.begins_with(begins):
			return true
	return false


## Every picture file of these surfaces, or of the whole table, for Depot.
static func files(surfaces: PackedStringArray = PackedStringArray()) -> PackedStringArray:
	var result: PackedStringArray = PackedStringArray()
	for surface: String in TABLE if surfaces.is_empty() else surfaces:
		var texture: String = TABLE[surface][0]
		if texture != NO_TEXTURE:
			for ending: String in ENDINGS:
				if not result.has(FOLDER + texture + ending):
					result.append(FOLDER + texture + ending)
	return result


## Gives every surface below a node its material.
static func dress(root: Node) -> void:
	for node: Node in root.find_children("*", "MeshInstance3D", true, false):
		var instance: MeshInstance3D = node
		for surface: int in instance.mesh.get_surface_count():
			var stub: Material = instance.mesh.surface_get_material(surface)
			if stub != null and TABLE.has(stub.resource_name):
				instance.mesh.surface_set_material(surface, named(stub.resource_name))


static func roughness_of(surface: String) -> float:
	var texture: String = TABLE[surface][0]
	return ROUGHNESS.get(surface, POLISHED if texture == NO_TEXTURE else 1.0)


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
	result.roughness = roughness_of(surface)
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
	if surface.begins_with("lip_"):
		result.normal_scale = 0.7
	if surface.begins_with("skin_"):
		result.normal_scale = 0.8
		result.subsurf_scatter_enabled = true
		result.subsurf_scatter_strength = 0.35
		result.subsurf_scatter_skin_mode = true
	if tint.a < 1.0:
		result.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		result.roughness = 0.06
	if glow > 0.0:
		result.albedo_color = tint * LIT_TINT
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


static func _cloth(surface: String) -> ShaderMaterial:
	var row: Array = TABLE[surface]
	var texture: String = row[0]
	var result: ShaderMaterial = ShaderMaterial.new()
	result.resource_name = surface
	result.shader = CLOTH
	result.set_shader_parameter(&"weave", _load(texture + "_colour.jpg"))
	result.set_shader_parameter(&"weave_normal", _load(texture + "_normal.png"))
	result.set_shader_parameter(&"creases", _load(CREASES + "_colour.jpg"))
	result.set_shader_parameter(&"creases_normal", _load(CREASES + "_normal.png"))
	result.set_shader_parameter(&"tint", row[1])
	result.set_shader_parameter(&"weave_size", row[2])
	return result


static func _load(file: String) -> Texture2D:
	return Depot.texture(FOLDER + file)
