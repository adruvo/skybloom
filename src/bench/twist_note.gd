class_name TwistNote
extends RefCounted
## The one sentence that says what is different at the bench this time, at the step where it matters
## and only as long as it does.

## Stars in the bowl at which Casimir says something.
const COUNTED: PackedInt32Array = [100, 250, 500, 750, 900]


## Text key for this moment, "" when there is nothing to say.
static func now(bench: BenchState, tool: Catalogue.Tool) -> String:
	var twist: BenchTwist = bench.twist
	match bench.step:
		BenchState.Step.CASING:
			return _before_the_stars(twist)
		BenchState.Step.STARS:
			var first: String = _before_the_stars(twist) if bench.points().is_empty() else ""
			return first if not first.is_empty() else _at_the_bowl(bench, tool)
		BenchState.Step.CHARGE:
			if twist.helper == BenchTwist.Helper.INES and bench.helped > 0:
				return "TWIST_INES"
			if twist.helper == BenchTwist.Helper.DOGS:
				return "TWIST_DOGS"
			return "TWIST_POWDER" if twist.powder < 1.0 else ""
		BenchState.Step.WRAP:
			return "TWIST_PAPER" if not twist.has_all_paper(bench.design) else ""
	return ""


## What decides about the size of the casing.
static func _before_the_stars(twist: BenchTwist) -> String:
	if twist.has_cut_fuse():
		return "TWIST_FUSE"
	return "TWIST_POWDER" if twist.powder < 1.0 else ""


## Casimir counts along.
static func _counted(stars: int) -> String:
	for mark: int in range(COUNTED.size() - 1, -1, -1):
		if stars >= COUNTED[mark]:
			return "TWIST_COUNT_%d" % COUNTED[mark]
	return "TWIST_COUNT"


static func _at_the_bowl(bench: BenchState, tool: Catalogue.Tool) -> String:
	var twist: BenchTwist = bench.twist
	var is_empty: bool = bench.points().is_empty()
	match twist.helper:
		BenchTwist.Helper.PIM:
			return "TWIST_PIM" if bench.helped < 3 else ""
		BenchTwist.Helper.KITTEN:
			var is_short: bool = bench.design.star_count() < BenchHelper.KITTEN_WAITS
			return "TWIST_KITTEN" if bench.helped > 0 and is_short else ""
		BenchTwist.Helper.MARTA:
			return "TWIST_MARTA" if is_empty else ""
	if twist.cup < 1.0:
		return _counted(bench.design.star_count())
	if twist.is_by_hand:
		return "TWIST_BY_HAND" if is_empty else ""
	if not twist.has_all_stones(bench.design):
		return "TWIST_STONES"
	if twist.broken != Catalogue.Tool.HAND and tool == twist.broken:
		return "TWIST_BROKEN"
	if twist.lost_fold > 0 and is_empty:
		return "TWIST_WHEEL"
	if twist.is_upside_down and is_empty:
		return "TWIST_DRAWING"
	return "TWIST_LAMP" if twist.is_dark and is_empty else ""
