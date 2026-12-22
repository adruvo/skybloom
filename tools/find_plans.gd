extends SceneTree
## Searches a shell for every wish of the poorest story and writes them down for the solver bot.
## Plans that still work stay as they are, so a changed wish costs one search and not all of them.
##   godot --headless --path . -s res://tools/find_plans.gd

var _plans: Dictionary[String, ShellPlan] = {}


func _init() -> void:
	PoorestStory.walk(_meet)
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
