class_name FuseStep
extends BenchStep
## Cut the fuse to length. Short bursts on the way up, long on the way down.

const LENGTH: float = 0.34
const SIDES: int = 8

var _rope: MeshInstance3D
var _wrapped: ShellBall


func help_key() -> String:
	return "HELP_FUSE"


func is_held() -> bool:
	return true


func shot() -> String:
	return "ball"


func enter() -> void:
	_wrapped = ShellBall.new(view)
	view.add_child(_wrapped)
	view.put("Knife", Vector3.ZERO)
	_rope = MeshInstance3D.new()
	var line: CylinderMesh = CylinderMesh.new()
	line.top_radius = 0.0055
	line.bottom_radius = 0.0055
	line.height = 1.0
	line.radial_segments = SIDES
	_rope.mesh = line
	_rope.material_override = Materials.named("rope")
	view.add_child(_rope)
	refresh()


func leave() -> void:
	_wrapped.queue_free()
	_rope.queue_free()
	view.hide_part("Knife")


func refresh() -> void:
	if _rope == null:
		return
	var long: float = _long(view.state.design.fuse)
	_rope.scale = Vector3(1.0, long, 1.0)
	_rope.rotation.z = PI * 0.5
	_rope.position = _start() + Vector3(long * 0.5, 0.0, 0.0)


func hover(delta: float) -> void:
	var knife: MeshInstance3D = view.workshop.part("Knife")
	var at: Vector3 = _start() + Vector3(_long(_pointed()), 0.03, 0.0)
	knife.position = knife.position.lerp(Workshop.BENCH_TOP + at, 1.0 - exp(-delta * 18.0))
	knife.rotation = Vector3(0.0, PI * 0.5, 0.5)


func press() -> void:
	view.state.begin_stroke()
	_cut()


func hold(_delta: float) -> void:
	_cut()


func release() -> void:
	Audio.play_sfx(&"snip", 0.05)
	view.state.end_stroke()


func handle(event: InputEvent) -> bool:
	for pair: Array in [[&"star_next", 0.05], [&"star_prev", -0.05]]:
		var action: StringName = pair[0]
		var step: float = pair[1]
		if event.is_action_pressed(action):
			view.state.cut_fuse(view.state.design.fuse + step)
			Audio.play_sfx(&"snip", 0.05)
			return true
	return false


func _cut() -> void:
	view.state.cut_fuse(_pointed())


## Length under the hand, 0 to 1. Snaps to the top of the climb.
func _pointed() -> float:
	var x: float = view.on_plane(_start().y).x - _start().x
	var value: float = clampf((x - 0.05) / (LENGTH - 0.05), 0.0, 1.0)
	return ShellDesign.FUSE_AT_TOP if absf(value - ShellDesign.FUSE_AT_TOP) < 0.045 else value


func _start() -> Vector3:
	return view.centre() + Vector3(view.bowl() * 0.55, -view.bowl() * 0.86, 0.17)


static func _long(fuse: float) -> float:
	return lerpf(0.05, LENGTH, fuse)
