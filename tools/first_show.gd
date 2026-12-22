class_name FirstShow
extends RefCounted
## The first show with the shells the solver packs for the first week. The look lab and the
## flash check fly it.

## Enough for any shell of the week.
const PURSE: int = 200


## The six shells of the week, then the town's.
static func recipes() -> Array[Recipe]:
	var story: Campaign = Campaign.new()
	for evening: int in Calendar.WEEK - 1:
		story.evening = evening
		story.money = PURSE
		for id: String in Calendar.visits(evening):
			var bench: BenchState = SolverBot.solve(Wishes.find(id), story)
			story.recipes.append(Recipe.new(id, bench.design, 1.0))
	return story.show_recipes()


## Sends the whole programme into a sky. Second 0 of the show is second 0 of the sky.
static func launch(sky: FireworkSky) -> void:
	launch_programme(sky, Shows.programme("FIRST_LIGHT"), recipes())


## Composes an empty programme from these shells and sends it up. Returns the number of stars.
static func launch_programme(
	sky: FireworkSky, programme: ShowProgramme, shells: Array[Recipe]
) -> int:
	ShowComposer.compose(programme, shells)
	sky.keep_flights = true
	var stars: int = 0
	for cue: ShowProgramme.Cue in programme.cues:
		var bloom: Bloom = shells[cue.recipe].bloom()
		for index: int in cue.volley:
			var at: float = cue.at - bloom.burst_at + Bay.volley_delay(index)
			sky.launch(bloom, Bay.volley_place(cue.mortar, programme.mortars, index), at)
			stars += shells[cue.recipe].design.star_count()
	return stars
