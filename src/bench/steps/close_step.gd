class_name CloseStep
extends BenchStep
## Bring the other half over and press until the paper gives.

const PRESS_SECONDS: float = 0.75
const LIFT: float = 0.2

var _pressed: float = 0.0


func help_key() -> String:
	return "HELP_CLOSE"


func is_held() -> bool:
	return true


func shot() -> String:
	return "ball"


func enter() -> void:
	_pressed = 0.0
	view.put("BowlLower", view.centre(), view.bowl())
	view.put("BowlUpper", _lid_place(), view.bowl())
	view.draw_stars()


func leave() -> void:
	view.hide_part("BowlUpper")
	view.hide_part("BowlLower")
	view.hide_stars()


func refresh() -> void:
	view.draw_stars()


func hover(delta: float) -> void:
	if not Input.is_action_pressed(&"use") and not Settings.data.toggle_holds:
		_pressed = maxf(_pressed - delta * 1.6, 0.0)
	var lid: MeshInstance3D = view.workshop.part("BowlUpper")
	lid.position = lid.position.lerp(Workshop.BENCH_TOP + _lid_place(), 1.0 - exp(-delta * 16.0))


## With the iron press one touch is enough.
func press() -> void:
	if view.has(Goods.Id.PRESS):
		_pressed = 1.0


func hold(delta: float) -> void:
	_pressed += delta / PRESS_SECONDS
	if _pressed >= 1.0:
		_pressed = 0.0
		Audio.play_sfx(&"shell_close", 0.04)
		view.coach.did(BenchCoach.Lesson.CLOSE)
		view.state.close()


func progress() -> float:
	return clampf(_pressed, 0.0, 1.0)


func _lid_place() -> Vector3:
	var down: float = ease(clampf(_pressed, 0.0, 1.0), 0.45)
	return view.centre() + Vector3(0.0, LIFT * (1.0 - down) + 0.001, 0.0)
