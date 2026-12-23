extends GdUnitTestSuite
## For every commission: the shell that is meant in every casing, five careless hands and ten
## honest mistakes. What the judge decides, what the card shows and what the customer says must be
## the same thing, and a figure is never misread.

var _written: Dictionary[String, bool] = {}
var _wrong: PackedStringArray = PackedStringArray()


func before() -> void:
	TranslationServer.set_locale("en")
	var file: FileAccess = FileAccess.open("res://locale/story.csv", FileAccess.READ)
	while not file.eof_reached():
		_written[file.get_csv_line()[0]] = true


func test_judge_card_and_customer_agree_about_every_shell() -> void:
	PoorestStory.walk(_meet)
	assert_array(Array(_wrong)).is_empty()


func _meet(wish: Wish, story: Campaign) -> ShellPlan:
	var plan: ShellPlan = SolverBot.best_plan(wish, story)
	for row: JudgeTable.Row in JudgeTable.rows(wish, plan, Catalogue.casings(story.evening)):
		_check(wish, row)
	return plan


func _check(wish: Wish, row: JudgeTable.Row) -> void:
	var traits: BloomTraits = BloomAnalyser.measure(BloomBuilder.build(row.design))
	var verdict: Verdict = WishJudge.judge(wish, traits)
	var where: String = "%s, %s" % [wish.id, row.name]
	if verdict.mood() > row.mood:
		_wrong.append("%s: only %s" % [where, Verdict.Mood.keys()[verdict.mood()]])
	var hits: int = 0
	for index: int in wish.traits.size():
		var grade: WishTrait.Grade = verdict.grades[index]
		var is_hit: bool = grade == WishTrait.Grade.HIT
		hits += int(is_hit)
		var part: String = "%s: %s" % [where, WishTrait.KEYS[wish.traits[index].kind]]
		if row.must.has(index) and is_hit != (row.must[index] == JudgeTable.Must.MEET):
			_wrong.append("%s is %s" % [part, WishTrait.GRADE_KEYS[grade]])
		if not _written.has(wish.reaction_key(index, grade)):
			_wrong.append("%s: nobody wrote %s" % [part, wish.reaction_key(index, grade)])
		if is_hit != _card_says_yes(wish.traits[index].readings(traits)):
			_wrong.append("%s: the card says something else" % part)
	if (hits == wish.traits.size()) != (verdict.mood() == Verdict.Mood.MOVED):
		_wrong.append("%s: moved without a reason" % where)


## Reads the card like a person: the number that is written there, and the limit under it.
func _card_says_yes(lines: Array[TraitReading]) -> bool:
	for line: TraitReading in lines:
		var value: String = ReadingWords.value(line)
		var limit: String = ReadingWords.limit(line)
		if line.unit == TraitReading.Unit.FIGURE:
			if not _is_same_figure(value, limit):
				return false
			continue
		var bounds: PackedStringArray = limit.split(" to ")
		var shown: float = _number_in(value)
		if limit.begins_with("at least") and shown < _number_in(limit):
			return false
		if limit.begins_with("at most") and shown > _number_in(limit):
			return false
		if limit.begins_with("exactly") and shown != _number_in(limit):
			return false
		if bounds.size() == 2 and (shown < _number_in(bounds[0]) or shown > _number_in(bounds[1])):
			return false
	return true


## A ball in a ball is a ball, too.
func _is_same_figure(value: String, limit: String) -> bool:
	if limit.ends_with(": " + value):
		return true
	return value == tr("SHAPE_DOUBLE") and limit.ends_with(": " + tr("SHAPE_BALL"))


func _number_in(text: String) -> float:
	var found: RegExMatch = RegEx.create_from_string("-?[0-9]+(\\.[0-9]+)?").search(text)
	return found.get_string().to_float() if found != null else 0.0
