@tool
extends EditorScenePostImport
## Runs when town.glb is imported: gives every mesh a single surface for OneSurface. Repeated
## meshes become MultiMeshes only when the game loads (MeshCrowd), because an import without a
## graphics card, as on the build server, does not keep their places.

const LOD_MERGE_ANGLE: float = 25.0
const LOD_SPLIT_ANGLE: float = 60.0


func _post_import(scene: Node) -> Object:
	var joined: Dictionary[Mesh, ArrayMesh] = {}
	var surfaces: PackedStringArray = PackedStringArray()
	for node: Node in scene.find_children("*", "MeshInstance3D", true, false):
		var instance: MeshInstance3D = node
		if not joined.has(instance.mesh):
			for surface: int in instance.mesh.get_surface_count():
				var used: String = instance.mesh.surface_get_material(surface).resource_name
				if not surfaces.has(used):
					surfaces.append(used)
			joined[instance.mesh] = join(instance.mesh)
		instance.mesh = joined[instance.mesh]
	scene.set_meta(OneSurface.SURFACES, surfaces)
	scene.set_meta(OneSurface.FINGERPRINT, OneSurface.fingerprint(surfaces))
	return scene


## All surfaces of a mesh in one, their look written into the vertices.
static func join(mesh: Mesh) -> ArrayMesh:
	var vertices: PackedVector3Array = PackedVector3Array()
	var normals: PackedVector3Array = PackedVector3Array()
	var tangents: PackedFloat32Array = PackedFloat32Array()
	var places: PackedVector2Array = PackedVector2Array()
	var colours: PackedColorArray = PackedColorArray()
	var looks: PackedVector2Array = PackedVector2Array()
	var indices: PackedInt32Array = PackedInt32Array()
	for surface: int in mesh.get_surface_count():
		var arrays: Array = mesh.surface_get_arrays(surface)
		var name: String = mesh.surface_get_material(surface).resource_name
		var more: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var first: int = vertices.size()
		vertices.append_array(more)
		var more_normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		normals.append_array(more_normals)
		var more_tangents: PackedFloat32Array = arrays[Mesh.ARRAY_TANGENT]
		tangents.append_array(more_tangents)
		var more_places: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
		places.append_array(more_places)
		var tint: PackedColorArray = PackedColorArray()
		tint.resize(more.size())
		tint.fill(OneSurface.tint_of(name))
		colours.append_array(tint)
		var look: PackedVector2Array = PackedVector2Array()
		look.resize(more.size())
		look.fill(Vector2(OneSurface.layer_of(name), OneSurface.metres_of(name)))
		looks.append_array(look)
		var more_indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		for index: int in more_indices:
			indices.append(first + index)
	var all: Array = []
	all.resize(Mesh.ARRAY_MAX)
	all[Mesh.ARRAY_VERTEX] = vertices
	all[Mesh.ARRAY_NORMAL] = normals
	all[Mesh.ARRAY_TANGENT] = tangents
	all[Mesh.ARRAY_TEX_UV] = places
	all[Mesh.ARRAY_COLOR] = colours
	all[Mesh.ARRAY_TEX_UV2] = looks
	all[Mesh.ARRAY_INDEX] = indices
	var made: ImporterMesh = ImporterMesh.new()
	made.add_surface(Mesh.PRIMITIVE_TRIANGLES, all)
	made.generate_lods(LOD_MERGE_ANGLE, LOD_SPLIT_ANGLE, [])
	return made.get_mesh()
