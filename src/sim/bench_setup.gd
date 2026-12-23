class_name BenchSetup
extends RefCounted
## What lies on the bench when a customer has said what they want: their own things, what is
## different this time, and the machines that were bought.


## The bench is cleared for what this customer brought.
static func open(story: Campaign) -> void:
	var asked: Wish = story.wish()
	var bench: BenchState = story.bench
	bench.stock = story.stock if asked.tin == null else asked.tin
	bench.twist = asked.twist
	equip(story)
	for kind: int in asked.twist.stones:
		story.stock.add_stars(kind, asked.twist.stones[kind])
	if asked.old_shell != null:
		# The parts of the old shell go on the shelf and leave again inside it.
		var parts: Dictionary[int, int] = asked.old_shell.used()
		for kind: int in parts:
			story.stock.add_stars(kind, parts[kind])
		story.stock.add_casings(asked.old_shell.casing, 1)
	bench.open(asked.old_shell)


## What the customer brought leaves with the slip.
static func give_back(story: Campaign) -> void:
	var asked: Wish = story.wish()
	if asked.old_shell != null:
		story.stock.take(asked.old_shell)
	for kind: int in asked.twist.stones:
		story.stock.add_stars(kind, -asked.twist.stones[kind])


## What the machines do for the shell on the bench.
static func equip(story: Campaign) -> void:
	story.bench.sheets = sheets(story)
	story.bench.has_belt = story.has(Goods.Id.BELT)
	story.bench.has_clock = story.has(Goods.Id.CLOCK_KNIFE)


## Sheets of paper that one turn of the shell takes up.
static func sheets(story: Campaign) -> int:
	if story.bench.twist.wants_all_paper:
		return 1
	if story.has(Goods.Id.WINDER):
		return ShellDesign.MAX_WRAPS
	return 1 + roundi(story.helped_by(Keepsakes.Effect.DOUBLE_WRAP))


## Tools that can be used on this shell.
static func tools(story: Campaign) -> Array[int]:
	var result: Array[int] = Catalogue.tools(story.evening)
	if story.has(Goods.Id.PAIR_CUP):
		result.append(Catalogue.Tool.PAIR)
	return result.filter(story.bench.twist.allows)
