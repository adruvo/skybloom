extends SceneTree
## Writes down what every customer sees and says about every shell of JudgeTable, for people to
## read: out/judge_table.txt.
##   godot --headless --path . -s res://tools/judge_report.gd [-- id id ...]

const PATH: String = "res://out/judge_table.txt"

var _lines: PackedStringArray = PackedStringArray()


func _init() -> void:
	PoorestStory.walk(_meet)
	var file: FileAccess = FileAccess.open(PATH, FileAccess.WRITE)
	file.store_string("\n".join(_lines))
	quit()


func _meet(wish: Wish, story: Campaign) -> ShellPlan:
	var plan: ShellPlan = SolverBot.best_plan(wish, story)
	var wanted: PackedStringArray = OS.get_cmdline_user_args()
	if not wanted.is_empty() and not wanted.has(wish.id):
		return plan
	_lines.append("\n#### %s: %s" % [wish.id, tr(wish.text_key("ASK"))])
	for row: JudgeTable.Row in JudgeTable.rows(wish, plan, Catalogue.casings(story.evening)):
		var traits: BloomTraits = BloomAnalyser.measure(BloomBuilder.build(row.design))
		var verdict: Verdict = WishJudge.judge(wish, traits)
		var mood: String = Verdict.Mood.keys()[verdict.mood()]
		_lines.append("- %s -> %s: %s" % [row.name, mood, tr(wish.text_key(mood))])
		for index: int in wish.traits.size():
			var said: PackedStringArray = PackedStringArray()
			for line: TraitReading in wish.traits[index].readings(traits):
				said.append(ReadingWords.sentence(line))
			var spoken: String = tr(wish.reaction_key(index, verdict.grades[index]))
			spoken = spoken.format({"lights": traits.lights})
			var grade: String = WishTrait.GRADE_KEYS[verdict.grades[index]]
			_lines.append("    [%s] %s | %s" % [grade, "; ".join(said), spoken])
	return plan
