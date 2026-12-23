class_name SmallShells
extends Node3D
## The small shells in the bowl, and the one that the hand is about to lay.

const GHOST_CLEAR: float = 0.45

var _view: BenchView
var _balls: Array[MeshInstance3D] = []
var _ghosts: Array[MeshInstance3D] = []


func _init(view: BenchView) -> void:
	_view = view


func refresh() -> void:
	position = _view.centre()
	_show(_balls, _view.state.design.inner_at)


## Where the shell in the hand would lie, with its repeats. Only places with room are shown.
func show_ghosts(point: Vector2) -> void:
	var places: PackedVector3Array = PackedVector3Array()
	var taken: PackedVector3Array = _view.state.design.inner_at.duplicate()
	var middle: Vector3 = BenchGeometry.on_layer(BenchGeometry.Layer.PLATE, point)
	for fold: int in _view.folds:
		var place: Vector3 = BenchGeometry.turned(middle, fold, _view.folds)
		if InnerShells.fits(_view.state.design.casing, place, taken):
			places.append(place)
			taken.append(place)
	_show(_ghosts, places)
	for ghost: MeshInstance3D in _ghosts:
		ghost.transparency = GHOST_CLEAR


func clear_ghosts() -> void:
	_show(_ghosts, PackedVector3Array())


## All small shells in one bowl are of one kind: the ones that lie there, or the one in the hand.
func _design() -> ShellDesign:
	var laid: ShellDesign = _view.state.design.inner
	return _view.state.small_shell if laid == null else laid


func _show(pool: Array[MeshInstance3D], places: PackedVector3Array) -> void:
	while pool.size() < places.size():
		var ball: MeshInstance3D = _view.workshop.copy_of("Ball")
		add_child(ball)
		ShellBand.round(ball)
		pool.append(ball)
	var radius: float = InnerShells.RADIUS[_view.state.design.casing] * 0.96
	for index: int in pool.size():
		pool[index].visible = index < places.size()
		if pool[index].visible:
			pool[index].position = places[index] * _view.bowl()
			pool[index].scale = Vector3.ONE * radius * _view.bowl()
			ShellBand.paint(pool[index], _design())
