class_name Shells
extends RefCounted
## Finished shells for tests, packed through the real bench.


static func kind(family: int, colour: int = StarColours.Id.AMBER) -> int:
	return StarKind.pack(family, colour)


static func plan(
	star: int,
	tool: Catalogue.Tool = Catalogue.Tool.POUR,
	charge: float = 0.5,
	casing: int = Casings.Id.FOUR
) -> SolverBot.Plan:
	var result: SolverBot.Plan = SolverBot.Plan.new()
	result.casing = casing
	result.tool = tool
	result.layer = BenchGeometry.Layer.OUTER
	if tool == Catalogue.Tool.RING:
		result.layer = BenchGeometry.Layer.PLATE
	result.kind = star
	result.inner = -1
	result.charge = charge
	return result


static func design(shell: SolverBot.Plan) -> ShellDesign:
	return SolverBot.pack(shell).design


static func traits(shell: SolverBot.Plan) -> BloomTraits:
	return BloomAnalyser.measure(BloomBuilder.build(design(shell)))


## A full set of recipes as after the first three evenings.
static func recipes(count: int) -> Array[Recipe]:
	var families: Array[int] = [
		StarFamilies.Id.PEONY,
		StarFamilies.Id.WILLOW,
		StarFamilies.Id.CRACKLE,
		StarFamilies.Id.STROBE,
		StarFamilies.Id.COMET,
		StarFamilies.Id.RAIN,
	]
	var result: Array[Recipe] = []
	for index: int in count:
		var star: int = kind(families[index % families.size()], index % StarColours.COUNT)
		result.append(Recipe.new(Wishes.ids()[index % 6], design(plan(star)), 0.9))
	return result
