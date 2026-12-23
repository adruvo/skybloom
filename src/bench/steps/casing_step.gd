class_name CasingStep
extends BenchStep
## Pick the size: the halves stand in a row, the chosen one moves to the middle.

## Width of the bench that all of them share, and the most that two stand apart.
const ROW: float = 1.16
const APART: float = 0.36
const ON_SLATE: float = 0.013

## Height above the bench at which the hand points at a casing.
const POINTED: float = 0.1
const REACH: float = 0.24

var _row: Array[int] = []
var _models: Array[MeshInstance3D] = []


func help_key() -> String:
	return "HELP_CASING"


## The one under the hand, or the one that is lifted.
func reads() -> String:
	var under: int = _under_hand()
	var casing: int = view.state.design.casing if under < 0 else _row[under]
	var name: String = view.tr(Casings.name_key(casing))
	var holds: String = view.tr("SHOP_CASING_HOLDS") % Casings.capacity(casing)
	if not view.needs_store():
		return "%s: %s" % [name, holds]
	var owned: String = view.tr("SHOP_HAVE") % view.state.stock.casing_count(casing)
	return "%s: %s, %s" % [name, holds, owned]


func enter() -> void:
	view.hide_stars()
	view.ghosts.visible = false
	view.hide_part("Turntable")
	# The half that was being packed would stand among the ones to choose from.
	view.hide_part("BowlLower")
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
		var radius: float = BenchView.BOWL[_row[index]] * _apart() / APART
		var size: float = radius * (0.8 if index == chosen else 0.72)
		var lifted: float = 0.05 if index == chosen else 0.0
		var goal: Vector3 = _place(index) + Vector3(0.0, size + lifted + ON_SLATE, 0.0)
		var model: MeshInstance3D = _models[index]
		if model.position.is_zero_approx():
			model.position = goal
		model.position = model.position.lerp(goal, 1.0 - exp(-delta * 12.0))
		model.scale = Vector3.ONE * size


func press() -> void:
	var best: int = _under_hand()
	if best < 0:
		return
	if _row[best] == view.state.design.casing:
		view.coach.did(BenchCoach.Lesson.CASING)
		view.state.advance()
	elif view.state.choose_casing(_row[best]):
		Audio.play_sfx(&"wood_tap", 0.06)


func handle(event: InputEvent) -> bool:
	for pair: Array in [[&"star_next", 1], [&"star_prev", -1]]:
		var action: StringName = pair[0]
		var way: int = pair[1]
		if event.is_action_pressed(action) and not _row.is_empty():
			var index: int = posmod(_row.find(view.state.design.casing) + way, _row.size())
			if view.state.choose_casing(_row[index]):
				Audio.play_sfx(&"wood_tap", 0.06)
				_point_at(index)
			return true
	return false


func _under_hand() -> int:
	var at: Vector3 = view.on_plane(POINTED)
	var best: int = -1
	var nearest: float = REACH
	for index: int in _models.size():
		var off: float = Vector2(at.x, at.z).distance_to(Vector2(_place(index).x, _place(index).z))
		if off < nearest:
			nearest = off
			best = index
	return best


## The hand goes along with the keys, so that the next press means the casing that was lifted.
func _point_at(index: int) -> void:
	var camera: Camera3D = view.get_viewport().get_camera_3d()
	var middle: Vector3 = _place(index) + Vector3(0.0, POINTED, 0.0)
	view.pointer.place(camera.unproject_position(view.to_global(middle)))


func _place(index: int) -> Vector3:
	var middle: float = float(_row.size() - 1) * 0.5
	return Vector3((float(index) - middle) * _apart(), 0.0, 0.02)


func _apart() -> float:
	return minf(APART, ROW / float(maxi(_row.size(), 1)))
