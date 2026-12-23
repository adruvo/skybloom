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


## The night as the crowd sees it: the world with everybody on the pier, the camera of the show, and
## only those shells on the card that fly. Whoever calls it turns the time.
static func watch(world: World) -> ReplaySky:
	var campaign: Campaign = story()
	var programme: ShowProgramme = Shows.programme("MIDSUMMER")
	ShowComposer.compose(programme, campaign.show_recipes())
	world.gather_crowd(World.CROWD.size())
	world.bay.set_chairs(Season.ALL_CHAIRS)
	world.go("crowd", true)
	world.frame_show(programme, campaign.show_recipes())
	var recipes: Array[Recipe] = campaign.show_recipes()
	var tape: ShowTape = ShowTape.of_programme(programme, recipes, Shows.Place.PIER)
	var result: ReplaySky = ReplaySky.new(world, tape)
	world.set_process(false)
	return result


## Sends the whole programme into a sky. Second 0 of the show is second 0 of the sky.
## Returns how many stars that are.
static func launch(sky: FireworkSky) -> int:
	return FirstShow.launch_programme(sky, Shows.programme("MIDSUMMER"), story().show_recipes())
