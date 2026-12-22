extends SceneTree
## Searches a shell for every wish of the poorest story and every theme of the open bay, and writes
## them down for the solver bot.
## Plans that still work stay as they are, so a changed wish costs one search and not all of them.
##   godot --headless --path . -s res://tools/find_plans.gd

var _plans: Dictionary[String, ShellPlan] = {}


func _init() -> void:
	# What is known stays known, also when this run is stopped halfway.
	for id: String in Wishes.ids() + Themes.ids():
		var known: ShellPlan = KnownPlans.of(id)
		if known != null:
			_plans[id] = known
	PoorestStory.walk(_meet)
	for id: String in Themes.ids():
		_meet(Themes.find(id), OpenBay.new(Themes.DEMO.has(id)))
	quit()


func _meet(wish: Wish, story: Campaign) -> ShellPlan:
	var start: int = Time.get_ticks_msec()
	var plan: ShellPlan = SolverBot.best_plan(wish, story)
	_plans[wish.id] = plan
	KnownPlans.write(_plans)
	var design: ShellDesign = PlanPacker.pack(plan, wish).design
	var verdict: Verdict = WishJudge.judge(wish, BloomAnalyser.measure(BloomBuilder.build(design)))
	print(
		(
			"%s %s, at worst %.2f %s, %d of %d crowns, %d ms"
			% [
				"ok " if SolverBot.is_sure(plan, wish, story) else "BAD",
				wish.id,
				SolverBot.steady(plan, wish, story),
				verdict.scores,
				SolverBot.price(design, wish, story),
				story.money,
				Time.get_ticks_msec() - start,
			]
		)
	)
	return plan
