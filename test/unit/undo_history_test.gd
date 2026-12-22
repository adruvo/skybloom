extends GdUnitTestSuite

var _history: UndoHistory


func before_test() -> void:
	_history = UndoHistory.new()


func test_goes_back_and_forward_through_the_same_states() -> void:
	_history.record({"stars": 1})
	_history.record({"stars": 2})
	assert_dict(_history.undo({"stars": 3})).is_equal({"stars": 2})
	assert_dict(_history.undo({"stars": 2})).is_equal({"stars": 1})
	assert_bool(_history.can_undo()).is_false()
	assert_dict(_history.redo({"stars": 1})).is_equal({"stars": 2})
	assert_dict(_history.redo({"stars": 2})).is_equal({"stars": 3})
	assert_bool(_history.can_redo()).is_false()


func test_a_new_change_ends_the_way_forward() -> void:
	_history.record({"stars": 1})
	_history.undo({"stars": 2})
	_history.record({"stars": 1})
	assert_bool(_history.can_redo()).is_false()


func test_a_stroke_that_changed_nothing_leaves_no_step() -> void:
	_history.record({"stars": PackedInt32Array([1, 2])})
	_history.drop_if_same({"stars": PackedInt32Array([1, 2])})
	assert_bool(_history.can_undo()).is_false()
	_history.record({"stars": PackedInt32Array([1, 2])})
	_history.drop_if_same({"stars": PackedInt32Array([1, 2, 3])})
	assert_bool(_history.can_undo()).is_true()


func test_forgets_the_oldest_when_there_are_too_many() -> void:
	for turn: int in UndoHistory.MOST + 5:
		_history.record({"turn": turn})
	var last: Dictionary = {}
	while _history.can_undo():
		last = _history.undo({})
	assert_dict(last).is_equal({"turn": 5})
	_history.clear()
	assert_bool(_history.can_redo()).is_false()
