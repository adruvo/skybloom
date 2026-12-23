@tool
extends EditorScenePostImport
## Runs when people.glb is imported: adds the node "Crowd" with everybody who stands on the pier as
## one mesh with one surface, for Spectator. What a surface looks like is not written here, only its
## number, so a new colour in Materials needs no new import.

const LOD_MERGE_ANGLE: float = 25.0
const LOD_SPLIT_ANGLE: float = 60.0
## What people hold, and what townspeople in other clothes leave at home.
const PROPS: PackedStringArray = [
	"Loaf", "Flag", "ToyBoat", "Lantern", "Books", "Watch", "Binoculars", "Chain"
]
const STILL: float = 0.0
const BREATHES: float = 0.5
const PROP: float = 1.0
## The shapes of a face that looks at the sky, as it is and what joy adds. See Person.feel().
const AT_REST: Dictionary[String, float] = {"Smile": 0.35, "Open": 0.45, "Wide": 0.71}
const IN_JOY: Dictionary[String, float] = {"Smile": 0.45, "Wide": 0.29}
const SHUT: Dictionary[String, float] = {"Blink": 1.0}
## How far brows go up and turn, at rest and with joy.
const BROW_LIFT: Vector2 = Vector2(0.0021, 0.0049)
const BROW_TURN: Vector2 = Vector2(0.018, 0.042)
## Eyes look up. As in the shader.
const GAZE: float = 0.3
## Seen through from everywhere, and nothing else of a person is.
const CLEAR: String = "glass"
const NUMBER: float = 255.0


## The vertices of one person while they are put together.
class Clay:
	extends RefCounted
	var vertices: PackedVector3Array = PackedVector3Array()
	var normals: PackedVector3Array = PackedVector3Array()
	var tangents: PackedFloat32Array = PackedFloat32Array()
	var places: PackedVector2Array = PackedVector2Array()
	var colours: PackedColorArray = PackedColorArray()
	var marks: PackedByteArray = PackedByteArray()
	var joys: PackedFloat32Array = PackedFloat32Array()
	var lids: PackedFloat32Array = PackedFloat32Array()
	var indices: PackedInt32Array = PackedInt32Array()
	var surfaces: PackedStringArray = PackedStringArray()

	func mesh() -> ArrayMesh:
		var all: Array = []
		all.resize(Mesh.ARRAY_MAX)
		all[Mesh.ARRAY_VERTEX] = vertices
		all[Mesh.ARRAY_NORMAL] = normals
		all[Mesh.ARRAY_TANGENT] = tangents
		all[Mesh.ARRAY_TEX_UV] = places
		all[Mesh.ARRAY_COLOR] = colours
		all[Mesh.ARRAY_CUSTOM0] = marks
		all[Mesh.ARRAY_CUSTOM1] = joys
		all[Mesh.ARRAY_CUSTOM2] = lids
		all[Mesh.ARRAY_INDEX] = indices
		var flags: int = (
			(Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
			| (Mesh.ARRAY_CUSTOM_RGB_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT)
			| (Mesh.ARRAY_CUSTOM_RGB_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM2_SHIFT)
		)
		var made: ImporterMesh = ImporterMesh.new()
		made.add_surface(Mesh.PRIMITIVE_TRIANGLES, all, [], {}, null, "", flags)
		made.generate_lods(LOD_MERGE_ANGLE, LOD_SPLIT_ANGLE, [])
		return made.get_mesh()


func _post_import(scene: Node) -> Object:
	var crowd: Node3D = Node3D.new()
	crowd.name = Spectator.CROWD
	var needed: PackedStringArray = PackedStringArray()
	for row: Array in Audience.PLACES:
		var who: String = row[2]
		if not needed.has(who):
			needed.append(who)
	scene.add_child(crowd)
	crowd.owner = scene
	for who: String in needed:
		var person: Node3D = scene.get_node(who)
		var one: MeshInstance3D = _stand_still(person)
		one.name = who
		crowd.add_child(one)
		one.owner = scene
	return scene


func _stand_still(person: Node3D) -> MeshInstance3D:
	var clay: Clay = Clay.new()
	var faces: Array[Node3D] = [person]
	if person.has_node("Pim"):
		faces = [person.get_node("Pim"), person.get_node("Tove")]
	var joints: Array = []
	for face: int in faces.size():
		var root: Node3D = faces[face]
		var away: Transform3D = Transform3D.IDENTITY if root == person else root.transform
		_gather(clay, root, away, face * Spectator.JOINTS_OF_A_FACE, false)
		var arm: Node3D = Person.part(root, "ArmFree")
		var fore: Node3D = Person.part(arm, "Fore")
		var hand: Node3D = Person.part(fore, "ArmFreeHand")
		var head: Node3D = Person.part(root, "Head")
		(
			joints
			. append(
				[
					away * head.position,
					away * arm.position,
					fore.position,
					hand.position,
					hand.get_child_count() > 0,
				]
			)
		)
	var result: MeshInstance3D = MeshInstance3D.new()
	result.mesh = clay.mesh()
	result.set_meta(Spectator.SURFACES, clay.surfaces)
	result.set_meta(Spectator.JOINTS, joints)
	return result


func _gather(clay: Clay, parent: Node3D, away: Transform3D, joint: int, is_prop: bool) -> void:
	for child: Node in parent.get_children():
		if not child is Node3D:
			continue
		var node: Node3D = child
		var title: String = String(node.name).rstrip("_0123456789")
		var its_joint: int = joint + _joint_of(title)
		var held: bool = is_prop or PROPS.has(title)
		var place: Transform3D = away * _posed(node, title)
		if node is MeshInstance3D:
			var piece: MeshInstance3D = node
			var way: float = PROP if held else (BREATHES if _breathes(title) else STILL)
			_press(clay, piece, place, its_joint, way)
		_gather(clay, node, place, its_joint, held)


## Joints are numbered from the body outwards, and whatever hangs on one goes with it.
static func _joint_of(title: String) -> int:
	match title:
		"Head":
			return Spectator.Joint.HEAD
		"ArmFree":
			return Spectator.Joint.ARM
		"ForeFree", "ArmFreeHand":
			return 1
	return 0


static func _breathes(title: String) -> bool:
	return Person.BREATHING.has(title)


static func _posed(node: Node3D, title: String) -> Transform3D:
	var result: Transform3D = node.transform
	if title.begins_with("Eye"):
		result.basis = Basis(Vector3.RIGHT, -GAZE)
	elif title.begins_with("Brow"):
		result.origin.y += BROW_LIFT.x
		result.basis = Basis(Vector3.BACK, _side(title) * -BROW_TURN.x)
	return result


static func _side(title: String) -> float:
	return -1.0 if title == "BrowR" else 1.0


func _press(clay: Clay, piece: MeshInstance3D, place: Transform3D, joint: int, way: float) -> void:
	var title: String = String(piece.name).rstrip("_0123456789")
	var mesh: ArrayMesh = piece.mesh
	var crease: float = fposmod(place.origin.dot(Vector3(7.3, 3.1, 5.7)) * 0.13, 1.0)
	for surface: int in mesh.get_surface_count():
		var worn: String = mesh.surface_get_material(surface).resource_name
		if worn == CLEAR:
			continue
		if not clay.surfaces.has(worn):
			clay.surfaces.append(worn)
		var mark: PackedByteArray = [
			clay.surfaces.find(worn), joint, roundi(way * NUMBER), roundi(crease * NUMBER)
		]
		var arrays: Array = mesh.surface_get_arrays(surface)
		var rest: Array[PackedVector3Array] = [arrays[Mesh.ARRAY_VERTEX], arrays[Mesh.ARRAY_NORMAL]]
		var count: int = rest[0].size()
		var none: PackedVector3Array = PackedVector3Array()
		none.resize(count)
		var joy: PackedVector3Array = none
		var shut: PackedVector3Array = none
		if mesh.get_blend_shape_count() > 0:
			joy = _shaped(mesh, surface, IN_JOY, 0)
			shut = _shaped(mesh, surface, SHUT, 0)
			var moved: PackedVector3Array = _shaped(mesh, surface, AT_REST, 0)
			var bent: PackedVector3Array = _shaped(mesh, surface, AT_REST, 1)
			for index: int in count:
				rest[0][index] += moved[index]
				rest[1][index] = (rest[1][index] + bent[index]).normalized()
		var is_eye: bool = Spectator.kind_of(worn) == Spectator.Kind.EYE
		var first: int = clay.vertices.size()
		var tangents: PackedFloat32Array = arrays[Mesh.ARRAY_TANGENT]
		for index: int in count:
			var at: Vector3 = rest[0][index]
			clay.vertices.append(place * at)
			clay.normals.append((place.basis * rest[1][index]).normalized())
			var along: Vector3 = Vector3(
				tangents[index * 4], tangents[index * 4 + 1], tangents[index * 4 + 2]
			)
			along = (place.basis * along).normalized()
			clay.tangents.append_array([along.x, along.y, along.z, tangents[index * 4 + 3]])
			clay.marks.append_array(mark)
			var more: Vector3 = place.basis * joy[index]
			if is_eye:
				more = at.normalized()
			elif title.begins_with("Brow"):
				var turned: Vector3 = at.rotated(Vector3.BACK, _side(title) * -BROW_TURN.y) - at
				more = place.basis * turned + Vector3(0.0, BROW_LIFT.y, 0.0)
			clay.joys.append_array([more.x, more.y, more.z])
			var lid: Vector3 = place.basis * shut[index]
			clay.lids.append_array([lid.x, lid.y, lid.z])
		var places: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
		clay.places.append_array(places)
		var colours: PackedColorArray = PackedColorArray()
		if arrays[Mesh.ARRAY_COLOR] == null:
			colours.resize(count)
			colours.fill(Color.WHITE)
		else:
			colours = arrays[Mesh.ARRAY_COLOR]
		clay.colours.append_array(colours)
		var corners: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		for index: int in corners:
			clay.indices.append(first + index)


## How far these shapes move the vertices (column 0) or the normals (column 1) of a surface.
static func _shaped(
	mesh: ArrayMesh, surface: int, amounts: Dictionary[String, float], column: int
) -> PackedVector3Array:
	var from: PackedVector3Array = mesh.surface_get_arrays(surface)[column]
	var shapes: Array[Array] = mesh.surface_get_blend_shape_arrays(surface)
	var is_whole: bool = mesh.blend_shape_mode == Mesh.BLEND_SHAPE_MODE_NORMALIZED
	var result: PackedVector3Array = PackedVector3Array()
	result.resize(from.size())
	for key: int in mesh.get_blend_shape_count():
		var amount: float = amounts.get(String(mesh.get_blend_shape_name(key)), 0.0)
		if amount == 0.0:
			continue
		var to: PackedVector3Array = shapes[key][column]
		for index: int in from.size():
			result[index] += (to[index] - (from[index] if is_whole else Vector3.ZERO)) * amount
	return result
