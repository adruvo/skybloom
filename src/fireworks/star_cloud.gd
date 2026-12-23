class_name StarCloud
extends MultiMeshInstance3D
## The stars of one launched shell. The card gets nothing new for it: where and when it was
## launched and how many of its points are drawn are three numbers for the shader, and before the
## launch and after the last spark it costs nothing at all.

const LAUNCHED: StringName = &"launched"
const SHARE: StringName = &"share"
## So long a shell may climb before its stars have to be on the card. Nobody sees one that has
## just left the mortar.
const GRACE: float = 0.12

var _flight: Flight
var _batch: StarStock.Batch
var _shape: Mesh


func _init(
	flight: Flight, batch: StarStock.Batch, share: float, shape: Mesh, material: Material
) -> void:
	_flight = flight
	_batch = batch
	_shape = shape
	position = flight.mortar
	custom_aabb = AABB(ShellPool.REACH.position - flight.mortar, ShellPool.REACH.size)
	material_override = material
	layers = FireworkSky.SKY_LAYER
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	visible = false
	set_instance_shader_parameter(LAUNCHED, flight.launched)
	set_instance_shader_parameter(SHARE, share)


## True when something of it is in the picture.
func show_at(time: float) -> bool:
	visible = _flight.is_alight_at(time) and _is_on_card(time)
	return visible


func _is_on_card(time: float) -> bool:
	if multimesh == null and (_batch.is_ready() or time > _flight.launched + GRACE):
		multimesh = _batch.drawn_with(_shape)
	return multimesh != null
