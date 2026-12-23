class_name WrapStep
extends BenchStep
## Turn the shell; each half turn lays another strip of paper. More strips, rounder bloom.

const TURN_PER_STRIP: float = PI
## A held button turns by itself, slower than a good pull with the mouse.
const STEADY: float = 3.4
const MACHINE: String = "Comfort_WINDER"
## Beside the shell, where the brush lies otherwise.
const MACHINE_AT: Vector3 = Vector3(0.36, 0.0, 0.06)
const MACHINE_HIGH: float = 0.2
## Paper with something written on it is turned more slowly.
const READING: float = 0.5

var _turned: float = 0.0
var _last: Vector2 = Vector2.ZERO
var _strips: Array[MeshInstance3D] = []
var _winder: MeshInstance3D
var _winds: bool = false


func help_key() -> String:
	return "HELP_WRAP"


func is_held() -> bool:
	return true


func shot() -> String:
	return "ball"


func enter() -> void:
	_turned = 0.0
	_winds = false
	view.hide_stars()
	if view.state.sheets >= ShellDesign.MAX_WRAPS:
		_set_up_winder()
	view.put("Ball", view.centre(), view.bowl())
	view.put("Brush", view.centre() + Vector3(view.bowl() * 0.9, 0.05, view.bowl() * 0.75))
	refresh()


func leave() -> void:
	_clear()
	if _winder != null:
		_winder.queue_free()
		_winder = null
	view.hide_part("Brush")
	view.hide_part("Ball")


func refresh() -> void:
	if _strips.size() > view.state.design.wraps:
		_clear()
	while _strips.size() < view.state.design.wraps:
		_add_strip(_strips.size())


func reads() -> String:
	if view.state.twist.wants_all_paper and view.state.design.wraps > 0:
		return view.tr("WRAP_LIST_%d" % view.state.design.wraps)
	if _is_done():
		return view.tr("WRAP_DONE")
	return view.tr("WRAP_COUNT") % [view.state.design.wraps, ShellDesign.MAX_WRAPS]


func press() -> void:
	_last = view.pointer.position
	_winds = _winder != null


## The machine needs one push of the handle and does the rest alone.
func hover(delta: float) -> void:
	if _winds and not _is_done():
		_turn(STEADY * delta)


func hold(delta: float) -> void:
	var pulled: Vector2 = view.pointer.position - _last
	_last = view.pointer.position
	if _is_done() or _winds:
		return
	var screen: float = view.get_viewport().get_visible_rect().size.y
	_turn(maxf(STEADY * delta, pulled.length() / screen * 9.0))


func _turn(turn: float) -> void:
	_turned += turn * (READING if view.state.twist.wants_all_paper else 1.0)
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


func _set_up_winder() -> void:
	_winder = view.workshop.copy_of(MACHINE)
	_winder.position = MACHINE_AT
	_winder.scale = Vector3.ONE * MACHINE_HIGH / _winder.get_aabb().size.y
	view.add_child(_winder)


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
