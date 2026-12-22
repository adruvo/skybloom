class_name Snowfall
extends MultiMeshInstance3D
## Snow in the air around the camera. A pure function of time like the fireworks: the shader
## keeps every flake inside a box that moves with the eye.

const SHADER: Shader = preload("res://src/world/shaders/snowfall.gdshader")
const FLAKES: int = 4200
const BOX: Vector3 = Vector3(26.0, 14.0, 26.0)


func _init() -> void:
	var quad: QuadMesh = QuadMesh.new()
	quad.size = Vector2(2.0, 2.0)
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = quad
	multimesh.instance_count = FLAKES
	var rng: SimRng = SimRng.new(24)
	for index: int in FLAKES:
		var place: Vector3 = Vector3(rng.next_float(), rng.next_float(), rng.next_float())
		multimesh.set_instance_transform(index, Transform3D(Basis.IDENTITY, place * BOX))
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = SHADER
	material.render_priority = 3
	material.set_shader_parameter(&"box", BOX)
	material.set_shader_parameter(&"lamps", Bay.PIER_LAMPS)
	material_override = material
	# It is everywhere the camera is.
	custom_aabb = AABB(Vector3.ONE * -2000.0, Vector3.ONE * 4000.0)
	# The mirror leaves this layer out: nobody finds flakes in the waves.
	layers = FireworkSky.SMOKE_LAYER
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	set_amount(0.0)


func set_amount(share: float) -> void:
	visible = share > 0.0
	multimesh.visible_instance_count = roundi(float(FLAKES) * share)
