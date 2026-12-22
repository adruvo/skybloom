class_name WrapStep
extends BenchStep
## Turn the shell; each half turn lays another strip of paper. More strips, rounder bloom.

const TURN_PER_STRIP: float = PI
## A held button turns by itself, slower than a good pull with the mouse.
const STEADY: float = 3.4

var _turned: float = 0.0
var _last: Vector2 = Vector2.ZERO
var _strips: Array[MeshInstance3D] = []


func help_key() -> String:
	return "HELP_WRAP"


func is_held() -> bool:
	return true


func shot() -> String:
	return "ball"


func enter() -> void:
	_turned = 0.0
	view.stars.visible = false
	view.put("Ball", view.centre(), view.bowl())
	view.put("Brush", view.centre() + Vector3(view.bowl() * 0.9, 0.05, view.bowl() * 0.75))
	refresh()


func leave() -> void:
	_clear()
	view.hide_part("Brush")
	view.hide_part("Ball")


func refresh() -> void:
	if _strips.size() > view.state.design.wraps:
		_clear()
	while _strips.size() < view.state.design.wraps:
		_add_strip(_strips.size())


func reads() -> String:
	if _is_done():
		return view.tr("WRAP_DONE")
	return view.tr("WRAP_COUNT") % [view.state.design.wraps, ShellDesign.MAX_WRAPS]


func press() -> void:
	_last = view.pointer.position


func hold(delta: float) -> void:
	var pulled: Vector2 = view.pointer.position - _last
	_last = view.pointer.position
	if _is_done():
		return
	var screen: float = view.get_viewport().get_visible_rect().size.y
	var turn: float = maxf(STEADY * delta, pulled.length() / screen * 9.0)
	_turned += turn
	var ball: MeshInstance3D = view.workshop.part("Ball")
	var spin: Basis = Basis(Vector3(0.25, 1.0, 0.1).normalized(), turn)
	ball.basis = Basis(spin * ball.basis)
	for strip: MeshInstance3D in _strips:
		strip.basis = Basis(spin * strip.basis)
	var brush: MeshInstance3D = view.workshop.part("Brush")
	brush.position.y = Workshop.BENCH_TOP.y + view.centre().y + 0.05 + sin(_turned * 2.0) * 0.05
	if _turned >= TURN_PER_STRIP:
		_turned -= TURN_PER_STRIP
		if view.state.wrap():
			Audio.play_sfx(&"paper_strip", 0.1)
			if _is_done():
				Audio.play_sfx(&"ring_done")
				view.coach.did(BenchCoach.Lesson.WRAP)


func _is_done() -> bool:
	return view.state.design.wraps >= ShellDesign.MAX_WRAPS


func _add_strip(index: int) -> void:
	var strip: MeshInstance3D = ShellBall.strip(view, index)
	strip.position = view.centre()
	view.add_child(strip)
	_strips.append(strip)


func _clear() -> void:
	for strip: MeshInstance3D in _strips:
		strip.queue_free()
	_strips.clear()
