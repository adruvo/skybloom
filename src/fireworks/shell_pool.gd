class_name ShellPool
extends MultiMeshInstance3D
## One buffer for all shells: stars or smoke of the whole sky in a single draw. A shell adds
## its numbers once and takes them away when it is over; the card gets the new buffer at most
## once per frame. Which of them are seen at a moment is decided in the shader.

## The sky over the bay. Fixed, so nobody has to look through the buffer for its bounds.
const REACH: AABB = AABB(Vector3(-900.0, -60.0, -1000.0), Vector3(1800.0, 900.0, 1100.0))

var _stride: int
var _parts: Dictionary[Flight, PackedFloat32Array] = {}
var _changed: bool = false


func _init(shape: Mesh, material: ShaderMaterial, layer: int, stride: int) -> void:
	_stride = stride
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = stride == BloomBuffer.STRIDE
	multimesh.mesh = shape
	multimesh.custom_aabb = REACH
	custom_aabb = REACH
	material_override = material
	layers = layer
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	visible = false


func add(flight: Flight, numbers: PackedFloat32Array) -> void:
	_parts[flight] = numbers
	_changed = true


func drop(flight: Flight) -> void:
	_changed = _parts.erase(flight) or _changed


func clear() -> void:
	_changed = _changed or not _parts.is_empty()
	_parts.clear()


## Instances on the card.
func count() -> int:
	return multimesh.instance_count


## Hands a changed buffer to the card.
func upload() -> void:
	if not _changed:
		return
	_changed = false
	var all: PackedFloat32Array = PackedFloat32Array()
	for part: PackedFloat32Array in _parts.values():
		all.append_array(part)
	visible = not all.is_empty()
	@warning_ignore("integer_division")
	multimesh.instance_count = all.size() / _stride
	if visible:
		multimesh.buffer = all
