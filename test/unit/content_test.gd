extends GdUnitTestSuite
## Proves both seasons: every wish can be met with the parts and the money of its evening.

## Key to its English and Slovak text.
var _story: Dictionary[String, PackedStringArray] = {}


func before() -> void:
	_read_story()


## The worst customer pay there is, the worst shows, and still the parts can be bought.
func test_every_wish_is_solvable_and_affordable() -> void:
	var story: Campaign = Campaign.new()
	for evening: int in Calendar.size():
		story.evening = evening
		story.stock.refill()
		if not Calendar.show_of(evening).is_empty():
			var least: float = float(Shows.pay(Calendar.show_of(evening))) * Campaign.LEAST_SHOW_PAY
			story.money += 0 if Shows.is_optional(Calendar.show_of(evening)) else roundi(least)
		for id: String in Calendar.visits(evening):
			var wish: Wish = Wishes.find(id)
			var design: ShellDesign = SolverBot.solve(wish, story).design
			var bloom: Bloom = BloomBuilder.build(design)
			var verdict: Verdict = WishJudge.judge(wish, BloomAnalyser.measure(bloom))
			var price: int = SolverBot.price(design, wish, story)
			var says: String = (
				"%s: %.2f %s, costs %d of %d"
				% [id, verdict.total, verdict.scores, price, story.money]
			)
			print(says)
			assert_int(verdict.mood()).override_failure_message(says).is_equal(Verdict.Mood.MOVED)
			assert_int(story.money).override_failure_message(says).is_greater_equal(price)
			_use(design, wish, story)
			story.money += roundi(float(wish.pay) * Verdict.LEAST_PAY)


## A hand lets go a little early or late. That may cost a nuance, never the wish.
func test_no_wish_hangs_on_a_hair_of_charge() -> void:
	var story: Campaign = Campaign.new()
	story.money = 1000
	for evening: int in Calendar.size():
		story.evening = evening
		story.stock.refill()
		for id: String in Calendar.visits(evening):
			var wish: Wish = Wishes.find(id)
			var plan: SolverBot.Plan = SolverBot.best_plan(wish, story)
			for slip: float in [-0.04, -0.02, 0.02, 0.04]:
				var charge: float = clampf(plan.charge + slip, 0.0, 1.0)
				var design: ShellDesign = SolverBot.pack(plan.with(&"charge", charge), wish).design
				var verdict: Verdict = WishJudge.judge(
					wish, BloomAnalyser.measure(BloomBuilder.build(design))
				)
				var says: String = "%s: %.2f with %.2f of charge" % [id, verdict.total, charge]
				assert_int(verdict.mood()).override_failure_message(says).is_equal(
					Verdict.Mood.MOVED
				)


func _use(design: ShellDesign, wish: Wish, story: Campaign) -> void:
	if wish.tin != null or wish.old_shell != null:
		return
	var bags: Dictionary[int, int] = SolverBot.bags_for(design, wish, story)
	for kind: int in bags:
		for bag: int in bags[kind]:
			story.buy_stars(kind)
	if story.stock.casing_count(design.casing) == 0:
		story.buy_casing(design.casing)
	story.stock.take(design)


func test_every_commission_has_its_evening() -> void:
	var asked: PackedStringArray = PackedStringArray()
	for evening: int in Calendar.size():
		asked.append_array(Calendar.visits(evening))
	assert_array(Array(asked)).contains_exactly_in_any_order(Array(Wishes.ids()))
	for id: String in Wishes.ids():
		var wish: Wish = Wishes.find(id)
		assert_str(wish.id).is_equal(id)
		assert_int(wish.traits.size()).is_between(2, 5)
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
			for part: String in ["TITLE", "TEXT", "AFTER_TITLE", "AFTER_TEXT"]:
				_assert_written(Shows.text_key(Calendar.show_of(evening), part))
			if Shows.is_optional(Calendar.show_of(evening)):
				_assert_written(Shows.text_key(Calendar.show_of(evening), "SKIPPED"))
	for row: Array in Keepsakes.TABLE:
		_assert_written("KEEPSAKE_%s" % str(row[0]))
		_assert_written("KEEPSAKE_%s_TEXT" % str(row[0]))
		assert_array(Array(Wishes.ids())).contains([row[1]])
	for comfort: int in Comforts.TABLE.size():
		_assert_written(Comforts.text_key(comfort))
		_assert_written(Comforts.text_key(comfort) + "_TEXT")


func _assert_written(key: String) -> void:
	var words: PackedStringArray = _story.get(key, PackedStringArray(["", ""]))
	for language: int in 2:
		var says: String = "%s is missing in %s" % [key, ["en", "sk"][language]]
		assert_str(words[language]).override_failure_message(says).is_not_empty()


func _read_story() -> void:
	var file: FileAccess = FileAccess.open("res://locale/story.csv", FileAccess.READ)
	while not file.eof_reached():
		var row: PackedStringArray = file.get_csv_line()
		if row.size() == 3:
			_story[row[0]] = row.slice(1)
