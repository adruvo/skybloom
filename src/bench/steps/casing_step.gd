class_name CasingStep
extends BenchStep
## Pick the size: the halves stand in a row, the chosen one moves to the middle.

var _row: Array[int] = []
var _models: Array[MeshInstance3D] = []


func help_key() -> String:
	return "HELP_CASING"


func enter() -> void:
	view.stars.visible = false
	view.ghosts.visible = false
	view.hide_part("Turntable")
	_row.clear()
	for casing: int in Casings.COUNT:
		if view.state.stock.casing_count(casing) > 0:
			_row.append(casing)
	for casing: int in _row:
		var model: MeshInstance3D = view.workshop.copy_of("BowlLower")
		view.add_child(model)
		_models.append(model)
	if not _row.has(view.state.design.casing) and not _row.is_empty():
		view.state.choose_casing(_row[0])


func leave() -> void:
	view.workshop.part("Turntable").visible = true
	for model: MeshInstance3D in _models:
		model.queue_free()
	_models.clear()


func hover(delta: float) -> void:
	var chosen: int = _row.find(view.state.design.casing)
	for index: int in _models.size():
		var radius: float = BenchView.BOWL[_row[index]]
		var size: float = radius * (0.8 if index == chosen else 0.72)
		var lifted: float = 0.05 if index == chosen else 0.0
		var goal: Vector3 = _place(index) + Vector3(0.0, size + lifted, 0.0)
		var model: MeshInstance3D = _models[index]
		if model.position.is_zero_approx():
			model.position = goal
		model.position = model.position.lerp(goal, 1.0 - exp(-delta * 12.0))
		model.scale = Vector3.ONE * size


func press() -> void:
	var at: Vector3 = view.on_plane(0.1)
	var best: int = -1
	var nearest: float = 0.24
	for index: int in _models.size():
		var off: float = Vector2(at.x, at.z).distance_to(Vector2(_place(index).x, _place(index).z))
		if off < nearest:
			nearest = off
			best = index
	if best < 0:
		return
	if _row[best] == view.state.design.casing:
		view.state.advance()
	elif view.state.choose_casing(_row[best]):
		Audio.play_sfx(&"wood_tap", 0.06)


func handle(event: InputEvent) -> bool:
	for pair: Array in [[&"star_next", 1], [&"star_prev", -1]]:
		var action: StringName = pair[0]
		var way: int = pair[1]
		if event.is_action_pressed(action) and not _row.is_empty():
			var index: int = clampi(_row.find(view.state.design.casing) + way, 0, _row.size() - 1)
			if view.state.choose_casing(_row[index]):
				Audio.play_sfx(&"wood_tap", 0.06)
			return true
	return false


func _place(index: int) -> Vector3:
	var middle: float = float(_row.size() - 1) * 0.5
	return Vector3((float(index) - middle) * 0.36, 0.0, 0.02)
