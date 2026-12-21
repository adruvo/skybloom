class_name ReadyStep
extends BenchStep
## The finished shell on its stand. The HUD offers what to do with it.

var _wrapped: ShellBall


func help_key() -> String:
	return "HELP_READY"


func shot() -> String:
	return "ball"


func enter() -> void:
	_wrapped = ShellBall.new(view)
	view.add_child(_wrapped)
	view.stars.visible = false


func leave() -> void:
	_wrapped.queue_free()


func hover(delta: float) -> void:
	if not Juice.reduced_motion:
		_wrapped.rotate_y(delta * 0.25)
