class_name PoorestStory
extends RefCounted
## The whole story with the worst customer pay there is and the worst shows. What can be bought
## here can be bought by everybody.


## Goes through every commission in order. meet gets the wish and the story and returns the plan;
## its parts are paid before the next customer comes.
static func walk(meet: Callable) -> void:
	var story: Campaign = Campaign.new()
	for evening: int in Calendar.size():
		story.evening = evening
		story.stock.refill()
		var night: String = Calendar.show_of(evening)
		if not night.is_empty() and not Shows.is_optional(night):
			story.money += roundi(float(Shows.pay(night)) * Campaign.LEAST_SHOW_PAY)
		for id: String in Calendar.visits(evening):
			var wish: Wish = story.commission(id)
			var plan: ShellPlan = meet.call(wish, story)
			var design: ShellDesign = PlanPacker.pack(plan, wish).design
			_pay(design, wish, story)
			story.recipes.append(Recipe.new(id, design, 1.0))
			story.money += roundi(float(wish.pay) * Verdict.LEAST_PAY)


static func _pay(design: ShellDesign, wish: Wish, story: Campaign) -> void:
	if wish.tin != null or wish.old_shell != null:
		return
	var bags: Dictionary[int, int] = SolverBot.bags_for(design, wish, story)
	for kind: int in bags:
		for bag: int in bags[kind]:
			Till.buy(story, Till.Shelf.STARS, kind)
	if story.stock.casing_count(design.casing) == 0:
		Till.buy(story, Till.Shelf.CASINGS, design.casing)
