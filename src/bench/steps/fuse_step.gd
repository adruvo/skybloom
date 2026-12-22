class_name FuseStep
extends BenchStep
## Cut the fuse to length along the rule. Short bursts on the way up, long on the way down; the
## brass mark on the rule is the top of the climb.

const LENGTH: float = 0.34
const SIDES: int = 8

## Where the fuse comes out of the shell, on a ball of radius 1.
const OUT: Vector3 = Vector3(0.36, -0.74, 0.57)

var _rope: MeshInstance3D
## The part between the shell and the bench.
var _root: MeshInstance3D
var _wrapped: ShellBall
var _is_at_top: bool = false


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
	_rope = _cord()
	_root = _cord()
	var from: Vector3 = view.centre() + OUT * view.bowl()
	var way: Vector3 = _start() - from
	_root.basis = Basis(Quaternion(Vector3.UP, way.normalized())).scaled_local(
		Vector3(1.0, way.length() + 0.01, 1.0)
	)
	_root.position = from + way * 0.5
	var top: float = _long(ShellDesign.FUSE_AT_TOP)
	view.put("Rule", _start() + Vector3(0.0, -0.006, 0.027))
	view.put("RuleMark", _start() + Vector3(top, -0.006, 0.027))
	refresh()


func leave() -> void:
	_wrapped.queue_free()
	_rope.queue_free()
	_root.queue_free()
	view.workshop.part("RuleMark").material_overlay = null
	for part: String in ["Knife", "Rule", "RuleMark"]:
		view.hide_part(part)


func refresh() -> void:
	if _rope == null:
		return
	var long: float = _long(view.state.design.fuse)
	_rope.scale = Vector3(1.0, long, 1.0)
	_rope.rotation.z = PI * 0.5
	_rope.position = _start() + Vector3(long * 0.5, 0.0, 0.0)


func reads() -> String:
	var fuse: float = view.state.design.fuse
	if is_equal_approx(fuse, ShellDesign.FUSE_AT_TOP):
		return view.tr("FUSE_TOP")
	return view.tr("FUSE_EARLY" if fuse < ShellDesign.FUSE_AT_TOP else "FUSE_LATE")


func hover(delta: float) -> void:
	_show_click(delta)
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
	view.coach.did(BenchCoach.Lesson.FUSE)


func handle(event: InputEvent) -> bool:
	for pair: Array in [[&"star_next", 0.05], [&"star_prev", -0.05]]:
		var action: StringName = pair[0]
		var step: float = pair[1]
		if event.is_action_pressed(action):
			view.state.cut_fuse(view.state.design.fuse + step)
			Audio.play_sfx(&"snip", 0.05)
			return true
	return false


## The brass mark lights up and rises when the cut sits on the top of the climb.
func _show_click(delta: float) -> void:
	var is_there: bool = is_equal_approx(view.state.design.fuse, ShellDesign.FUSE_AT_TOP)
	var mark: MeshInstance3D = view.workshop.part("RuleMark")
	if is_there != _is_at_top:
		_is_at_top = is_there
		mark.material_overlay = Materials.named("chosen") if is_there else null
		if is_there:
			Audio.play_sfx(&"wood_tap", 0.02)
	var goal: float = 1.7 if is_there else 1.0
	mark.scale = mark.scale.lerp(Vector3.ONE * goal, 1.0 - exp(-delta * 18.0))


func _cut() -> void:
	view.state.cut_fuse(_pointed())


## Length under the hand, 0 to 1. Snaps to the top of the climb.
func _pointed() -> float:
	var x: float = view.on_plane(_start().y).x - _start().x
	var value: float = clampf((x - 0.05) / (LENGTH - 0.05), 0.0, 1.0)
	return ShellDesign.FUSE_AT_TOP if absf(value - ShellDesign.FUSE_AT_TOP) < 0.045 else value


func _start() -> Vector3:
	return Vector3(view.bowl() * 0.6, 0.019, 0.17)


func _cord() -> MeshInstance3D:
	var line: CylinderMesh = CylinderMesh.new()
	line.top_radius = 0.0078
	line.bottom_radius = 0.0078
	line.height = 1.0
	line.radial_segments = SIDES
	var cord: MeshInstance3D = MeshInstance3D.new()
	cord.mesh = line
	cord.material_override = Materials.named("fuse_cord")
	view.add_child(cord)
	return cord


static func _long(fuse: float) -> float:
	return lerpf(0.05, LENGTH, fuse)
