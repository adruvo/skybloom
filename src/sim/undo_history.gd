class_name UndoHistory
extends RefCounted
## Earlier states of something that is worked on, as plain tables, and those that were taken
## back.

const MOST: int = 200

var _past: Array[Dictionary] = []
var _taken_back: Array[Dictionary] = []


func can_undo() -> bool:
	return not _past.is_empty()


func can_redo() -> bool:
	return not _taken_back.is_empty()


## Keeps a state before it is changed. What was taken back is gone from here on.
func record(state: Dictionary) -> void:
	_past.append(state)
	_taken_back.clear()
	if _past.size() > MOST:
		_past.pop_front()


## Forgets the last record when nothing has changed since.
func drop_if_same(state: Dictionary) -> void:
	if can_undo() and _past[-1].hash() == state.hash():
		_past.pop_back()


## The state before the last record. now is kept, so that it can come back.
func undo(now: Dictionary) -> Dictionary:
	_taken_back.append(now)
	return _past.pop_back()


func redo(now: Dictionary) -> Dictionary:
	_past.append(now)
	return _taken_back.pop_back()


func clear() -> void:
	_past.clear()
	_taken_back.clear()
