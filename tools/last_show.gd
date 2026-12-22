class_name LastShow
extends RefCounted
## The longest night of the game with every shell of the story: 120 seconds, seven mortars, 280
## shells and most of them at the end. The labs, the bench and the flash check use it.

## The fullest seconds before the end, and how long the last shells burn after it.
const FINALE: Vector2 = Vector2(108.0, 124.0)


## Every commission of the story met, as the known plans meet it.
static func story() -> Campaign:
	var result: Campaign = Campaign.new()
	for id: String in Wishes.ids():
		var wish: Wish = Wishes.find(id)
		var plan: ShellPlan = KnownPlans.of(id)
		result.recipes.append(Recipe.new(id, PlanPacker.pack(plan, wish).design, 1.0))
		result.verdicts[id] = Verdict.new()
	result.evening = Calendar.size() - 1
	result.phase = Campaign.Phase.CREDITS
	return result


## Sends the whole programme into a sky. Second 0 of the show is second 0 of the sky.
## Returns how many stars that are.
static func launch(sky: FireworkSky) -> int:
	return FirstShow.launch_programme(sky, Shows.programme("MIDSUMMER"), story().show_recipes())
