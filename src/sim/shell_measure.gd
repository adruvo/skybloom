class_name ShellMeasure
extends RefCounted
## Measures shells that nobody has looked at yet, on every processor there is. One takes up to a
## tenth of a second and a story has eighty. What comes out does not depend on how it was done.

var _recipes: Array[Recipe] = []
var _blooms: Array[Bloom] = []
var _traits: Array[BloomTraits] = []
var _task: int = -1


## Begins and lets the game go on. Somebody has to call finish() in the end.
func start(recipes: Array[Recipe]) -> void:
	finish()
	for recipe: Recipe in recipes:
		if not recipe.is_measured():
			_recipes.append(recipe)
	_blooms.resize(_recipes.size())
	_traits.resize(_recipes.size())
	if not _recipes.is_empty():
		_task = WorkerThreadPool.add_group_task(_measure, _recipes.size(), -1, true)


## Waits for the rest and tells every shell what it is like.
func finish() -> void:
	if _task < 0:
		return
	WorkerThreadPool.wait_for_group_task_completion(_task)
	_task = -1
	for index: int in _recipes.size():
		_recipes[index].know(_blooms[index], _traits[index])
	_recipes.clear()


static func all(recipes: Array[Recipe]) -> void:
	var work: ShellMeasure = ShellMeasure.new()
	work.start(recipes)
	work.finish()


func _measure(index: int) -> void:
	_blooms[index] = BloomBuilder.build(_recipes[index].design)
	_traits[index] = BloomAnalyser.measure(_blooms[index])
