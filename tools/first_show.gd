class_name FirstShow
extends RefCounted
## One good programme for the first show: slow start, two themes, a pause, and a finale that
## fills the sky. The bot clicks it onto the board; the look lab and the flash check fly it.

## Second, shell, mortar, shells together. Shells 0 to 5 are the week's, 6 to 8 the town's.
const ROWS: Array[Array] = [
	[4.0, 0, 1, 1],
	[8.5, 3, 1, 1],
	[13.0, 1, 0, 1],
	[17.0, 4, 1, 1],
	[21.0, 2, 2, 1],
	[25.0, 5, 0, 1],
	[29.0, 0, 1, 3],
	[33.0, 3, 1, 1],
	[37.0, 1, 1, 3],
	[41.0, 5, 1, 1],
	[49.5, 4, 1, 3],
	[50.5, 7, 0, 3],
	[50.75, 7, 2, 3],
	[52.0, 2, 1, 3],
	[52.5, 6, 0, 5],
	[52.75, 6, 2, 5],
	[54.0, 5, 1, 3],
	[54.25, 8, 0, 5],
	[54.5, 8, 2, 5],
	[55.75, 2, 1, 3],
	[56.0, 1, 0, 3],
	[56.25, 0, 2, 3],
	[57.25, 4, 1, 5],
	[57.75, 7, 0, 5],
	[58.0, 6, 2, 5],
	[58.75, 2, 1, 5],
	[59.25, 8, 0, 5],
	[59.5, 8, 2, 5],
]


## The six shells of the week as the solver packs them, then the town's.
static func recipes() -> Array[Recipe]:
	var story: Campaign = Campaign.new()
	for evening: int in Week.SHOW_EVENING:
		for id: String in Week.visits(evening):
			var bench: BenchState = SolverBot.solve(Wishes.find(id), evening)
			story.recipes.append(Recipe.new(id, bench.design, 1.0))
	return story.show_recipes()


## Sends the whole programme into a sky. Second 0 of the show is second 0 of the sky.
static func launch(sky: FireworkSky) -> void:
	var shells: Array[Recipe] = recipes()
	sky.keep_flights = true
	for row: Array in ROWS:
		var burst: float = row[0]
		var recipe: int = row[1]
		var mortar: int = row[2]
		var volley: int = row[3]
		var bloom: Bloom = shells[recipe].bloom()
		for index: int in volley:
			var at: float = burst - bloom.burst_at + Bay.volley_delay(index)
			sky.launch(bloom, Bay.volley_place(mortar, Week.SHOW_MORTARS, index), at)
