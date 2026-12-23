extends GdUnitTestSuite
## Proves the whole story: every wish can be met with the parts and the money of its evening.

## Key to its English and Slovak text.
var _story: Dictionary[String, PackedStringArray] = {}


func before() -> void:
	_read("res://locale/story.csv")
	_read("res://locale/strings.csv")


## The worst customer pay there is, the worst shows, and still the parts can be bought. A hand
## lets go of the charge a little early or late: that may cost a nuance, never the wish.
func test_every_wish_is_solvable_and_affordable() -> void:
	PoorestStory.walk(_meet)


func _meet(wish: Wish, story: Campaign) -> ShellPlan:
	var plan: ShellPlan = KnownPlans.of(wish.id)
	assert_object(plan).override_failure_message("find_plans.gd knows no " + wish.id).is_not_null()
	var says: String = "%s: %.2f" % [wish.id, SolverBot.steady(plan, wish, story)]
	assert_bool(SolverBot.is_sure(plan, wish, story)).override_failure_message(says).is_true()
	return plan


func test_every_commission_has_its_evening() -> void:
	var asked: PackedStringArray = PackedStringArray()
	for evening: int in Calendar.size():
		asked.append_array(Calendar.visits(evening))
	assert_array(Array(asked)).contains_exactly_in_any_order(Array(Wishes.ids()))
	for id: String in Wishes.ids():
		var wish: Wish = Wishes.find(id)
		assert_str(wish.id).is_equal(id)
		assert_int(wish.traits.size()).is_between(1, 5)
		assert_int(wish.pay).is_greater(0)


func test_every_wish_has_a_text_for_each_answer() -> void:
	for id: String in Wishes.ids():
		var wish: Wish = Wishes.find(id)
		for part: String in ["SHELL", "L1", "L2", "L3", "ASK", "HINT", "LEAVE"]:
			_assert_written(wish.text_key(part))
		for mood: String in Verdict.Mood.keys():
			_assert_written(wish.text_key(mood))
		var said: Dictionary[String, bool] = {}
		for index: int in wish.traits.size():
			_assert_written(wish.note_key(index))
			said[wish.note_key(index)] = true
			for grade: WishTrait.Grade in wish.traits[index].possible_grades():
				_assert_written(wish.reaction_key(index, grade))
		# Two traits of one kind would share their words.
		assert_int(said.size()).override_failure_message(id).is_equal(wish.traits.size())


func test_every_evening_and_keepsake_has_its_words() -> void:
	for evening: int in Calendar.size():
		_assert_written(Calendar.page(evening) + "_TITLE")
		_assert_written(Calendar.page(evening) + "_TEXT")
		if not Calendar.show_of(evening).is_empty():
			for part: String in ["TITLE", "TEXT", "WELL", "FAIR", "AFTER_TITLE", "AFTER_TEXT"]:
				_assert_written(Shows.text_key(Calendar.show_of(evening), part))
			if Shows.is_optional(Calendar.show_of(evening)):
				_assert_written(Shows.text_key(Calendar.show_of(evening), "SKIPPED"))
	for row: Array in Keepsakes.TABLE:
		_assert_written("KEEPSAKE_%s" % str(row[0]))
		_assert_written("KEEPSAKE_%s_TEXT" % str(row[0]))
		assert_array(Array(Wishes.ids())).contains([row[1]])
	for comfort: int in Goods.TABLE.size():
		_assert_written(Goods.text_key(comfort))
		_assert_written(Goods.text_key(comfort) + "_TEXT")


func _assert_written(key: String) -> void:
	var words: PackedStringArray = _story.get(key, PackedStringArray(["", ""]))
	for language: int in 2:
		var says: String = "%s is missing in %s" % [key, ["en", "sk"][language]]
		assert_str(words[language]).override_failure_message(says).is_not_empty()


func _read(path: String) -> void:
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	while not file.eof_reached():
		var row: PackedStringArray = file.get_csv_line()
		if row.size() == 3:
			_story[row[0]] = row.slice(1)
