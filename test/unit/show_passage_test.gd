extends GdUnitTestSuite
## The board answers every refusal with a reason, and a passage can be laid again elsewhere.

const LOUD: float = 0.9


func _board() -> ShowProgramme:
	return ShowProgramme.new(60.0, 3, 8, 12)


func test_every_refusal_has_a_reason() -> void:
	var board: ShowProgramme = _board()
	var first: ShowProgramme.Cue = board.add(0, 10.0, 0, 5)
	assert_int(board.why_not(0, 11.0, 0)).is_equal(ShowProgramme.Refusal.LOADING)
	assert_int(board.why_not(0, 11.0, 1)).is_equal(ShowProgramme.Refusal.NONE)
	assert_int(board.why_not(0, 11.0, 0, 5, first)).is_equal(ShowProgramme.Refusal.NONE)
	board.add(0, 20.0, 0, 5)
	assert_int(board.why_not(0, 30.0, 0, 3)).is_equal(ShowProgramme.Refusal.NO_SHELLS)
	board.most_cues = 2
	assert_int(board.why_not(0, 30.0, 0)).is_equal(ShowProgramme.Refusal.NO_ENTRIES)


func test_the_quiet_part_says_which_one_it_is() -> void:
	var board: ShowProgramme = _board()
	board.loudness = PackedFloat32Array([LOUD, 0.1])
	board.quiet_until = 20.0
	assert_int(board.why_not(0, 19.75, 0)).is_equal(ShowProgramme.Refusal.LOUD_EARLY)
	assert_int(board.why_not(1, 19.75, 0)).is_equal(ShowProgramme.Refusal.NONE)
	assert_int(board.why_not(0, 20.0, 0)).is_equal(ShowProgramme.Refusal.NONE)
	board.quiet_until = 0.0
	board.quiet_from = 40.0
	assert_int(board.why_not(0, 40.0, 0)).is_equal(ShowProgramme.Refusal.LOUD_LATE)


## The words on the board name a minute and half a minute.
func test_the_words_for_the_quiet_nights_are_true() -> void:
	for id: String in Shows.TABLE:
		var board: ShowProgramme = Shows.programme(id)
		assert_bool(board.quiet_until in [0.0, 60.0]).is_true()
		assert_bool(is_inf(board.quiet_from) or board.seconds - board.quiet_from == 30.0).is_true()


func test_a_design_that_flies_once_says_so() -> void:
	var board: ShowProgramme = _board()
	board.once = true
	var cue: ShowProgramme.Cue = board.add(0, 10.0, 0)
	assert_int(board.why_not(0, 20.0, 0)).is_equal(ShowProgramme.Refusal.TWICE)
	assert_int(board.why_not(1, 20.0, 0, 3)).is_equal(ShowProgramme.Refusal.ALONE)
	assert_bool(board.move(cue, 30.0, 2)).is_true()
	assert_bool(board.set_volley(cue, 3)).is_false()


func test_a_passage_is_laid_again_as_it_was() -> void:
	var board: ShowProgramme = _board()
	board.add(0, 10.0, 0, 3)
	board.add(1, 11.25, 2)
	board.add(2, 20.0, 1)
	var passage: ShowPassage = ShowPassage.between(board, 14.0, 9.0)
	assert_int(passage.cues.size()).is_equal(2)
	assert_int(passage.shells()).is_equal(4)
	assert_float(passage.length()).is_equal(1.25)
	assert_bool(passage.lay(board, 30.0)).is_true()
	assert_int(board.cues.size()).is_equal(5)
	assert_float(board.cues[-1].at).is_equal(31.25)
	assert_int(board.cues[-1].mortar).is_equal(2)
	assert_bool(ShowPassage.between(board, 1.0, 2.0).is_empty()).is_true()


func test_a_passage_goes_up_whole_or_not_at_all() -> void:
	var board: ShowProgramme = _board()
	board.add(0, 10.0, 0, 3)
	board.add(1, 12.0, 1, 3)
	var passage: ShowPassage = ShowPassage.between(board, 0.0, 60.0)
	assert_int(passage.why_not(board, 59.0)).is_equal(ShowProgramme.Refusal.TOO_LONG)
	assert_int(passage.why_not(board, 11.0)).is_equal(ShowProgramme.Refusal.LOADING)
	assert_bool(passage.lay(board, 11.0)).is_false()
	assert_int(board.cues.size()).is_equal(2)
	board.most_shells = 10
	assert_int(passage.why_not(board, 30.0)).is_equal(ShowProgramme.Refusal.NO_SHELLS)
	board.most_cues = 3
	assert_int(passage.why_not(board, 30.0)).is_equal(ShowProgramme.Refusal.NO_ENTRIES)


func test_many_shells_are_measured_at_once_and_come_out_the_same() -> void:
	var alone: Array[Recipe] = Shells.recipes(6)
	var together: Array[Recipe] = Shells.recipes(6)
	ShellMeasure.all(together)
	for index: int in alone.size():
		assert_bool(together[index].is_measured()).is_true()
		assert_float(together[index].traits().loudness).is_equal(alone[index].traits().loudness)
		assert_float(together[index].traits().size).is_equal(alone[index].traits().size)
		assert_int(together[index].bloom().size()).is_equal(alone[index].bloom().size())
