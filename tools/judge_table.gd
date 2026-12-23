class_name JudgeTable
extends RefCounted
## One shell for a wish and everything that can happen to it on a bench: the same plan in every
## casing, five careless hands and ten honest mistakes. What each of them must do to the answer is
## written down here without asking the judge.

enum Must { MEET, MISS }

const SURE_KINDS: Array[WishTrait.Kind] = [
	WishTrait.Kind.COLOURS,
	WishTrait.Kind.SHAPE,
	WishTrait.Kind.BEHIND,
	WishTrait.Kind.HALVES,
	WishTrait.Kind.PETALS,
]
const FIGURES: Array[WishTrait.Kind] = [WishTrait.Kind.SHAPE, WishTrait.Kind.BEHIND]
const CHARGES: PackedFloat32Array = [0.25, 0.5, 0.8]
const FEW_WRAPS: int = 8
const LOST: int = 3
const SHAKE: float = 0.012


## One shell and what the wish may not say about it.
class Row:
	extends RefCounted
	var name: String
	var design: ShellDesign
	## Index of a trait and what has to come of it. The rest is open.
	var must: Dictionary[int, Must] = {}
	var mood: Verdict.Mood = Verdict.Mood.PUZZLED

	func _init(row_name: String, shell: ShellDesign, worst: Verdict.Mood) -> void:
		name = row_name
		design = shell
		mood = worst


static func rows(wish: Wish, plan: ShellPlan, casings: Array[int]) -> Array[Row]:
	var made: ShellDesign = PlanPacker.pack(plan, wish).design
	var result: Array[Row] = [Row.new("as meant", made, Verdict.Mood.MOVED)]
	result.append_array(_in_other_casings(wish, plan, casings))
	result.append_array(_careless(wish, made))
	result.append_array(_mistakes(wish, plan, made))
	return result


## The figure is the same in every casing and at every charge, whatever its size.
static func _in_other_casings(wish: Wish, plan: ShellPlan, casings: Array[int]) -> Array[Row]:
	var result: Array[Row] = []
	if wish.tin != null or wish.old_shell != null or plan.balls > 0:
		return result
	for casing: int in casings:
		for charge: float in CHARGES:
			var other: ShellPlan = plan.with(&"casing", casing).with(&"charge", charge)
			var design: ShellDesign = PlanPacker.pack(other, wish).design
			var name: String = "%s at charge %.2f" % [Casings.Id.keys()[casing], charge]
			var row: Row = Row.new(name, design, Verdict.Mood.PUZZLED)
			_demand(row, wish, SURE_KINDS, Must.MEET)
			if plan.inner != ShellPlan.NOTHING and not plan.mixed and not plan.halved:
				# How two bowls share the light depends on their room.
				_forget(row, wish, WishTrait.Kind.COLOURS)
			result.append(row)
	return result


static func _careless(wish: Wish, made: ShellDesign) -> Array[Row]:
	var result: Array[Row] = []
	for slip: float in [-0.03, 0.03]:
		var poured: ShellDesign = made.copy()
		poured.charge = clampf(made.charge + slip, 0.0, 1.0)
		result.append(Row.new("charge %+.2f" % slip, poured, Verdict.Mood.HAPPY))
	var loose: ShellDesign = made.copy()
	loose.wraps = FEW_WRAPS
	result.append(Row.new("two sheets fewer", loose, Verdict.Mood.HAPPY))
	var cut: ShellDesign = made.copy()
	cut.fuse = clampf(made.fuse + 0.02, 0.0, 1.0)
	result.append(Row.new("fuse a little long", cut, Verdict.Mood.HAPPY))
	var shaken: ShellDesign = made.copy()
	var hand: RandomNumberGenerator = RandomNumberGenerator.new()
	hand.seed = 7
	for index: int in shaken.lower.size():
		var off: Vector3 = Vector3(hand.randf() - 0.5, 0.0, hand.randf() - 0.5) * 2.0 * SHAKE
		shaken.lower[index] = ShellDesign.on_grain(shaken.lower[index] + off)
	result.append(Row.new("a hand that shakes", shaken, Verdict.Mood.HAPPY))
	for row: Row in result:
		_demand(row, wish, SURE_KINDS, Must.MEET)
	return result


static func _mistakes(wish: Wish, plan: ShellPlan, made: ShellDesign) -> Array[Row]:
	var result: Array[Row] = []
	result.append(_only(wish, made, "left side only", func(at: Vector3) -> bool: return at.x < 0.0))
	result.append(_only(wish, made, "top side only", func(at: Vector3) -> bool: return at.z < 0.0))
	result.append(_changed(made, "no paper", &"wraps", 0))
	result.append(_changed(made, "no charge", &"charge", 0.0))
	result.append(_changed(made, "all the charge", &"charge", 1.0))
	result.append(_changed(made, "no fuse", &"fuse", 0.0))
	result.append(_changed(made, "longest fuse", &"fuse", 1.0))
	result.append(_repainted(wish, made))
	result.append(_wrong_figure(wish, plan))
	result.append(_noisy(wish, made))
	result.append_array(_miscounted(wish, made))
	return result


static func _only(wish: Wish, made: ShellDesign, name: String, keeps: Callable) -> Row:
	var half: ShellDesign = made.copy()
	half.lower.clear()
	half.lower_kinds.clear()
	for index: int in made.lower.size():
		if keeps.call(made.lower[index]):
			half.lower.append(made.lower[index])
			half.lower_kinds.append(made.lower_kinds[index])
	half.mirrored = true
	var row: Row = Row.new(name, half, Verdict.Mood.PUZZLED)
	# Two lights or one have no sides, and small shells make their own bloom.
	if made.inner_at.is_empty():
		_demand(row, wish, FIGURES + [WishTrait.Kind.PETALS], Must.MISS)
	return row


static func _changed(made: ShellDesign, name: String, field: StringName, value: Variant) -> Row:
	var other: ShellDesign = made.copy()
	other.set(field, value)
	return Row.new(name, other, Verdict.Mood.PUZZLED)


## Every star in a colour that nobody asked for.
static func _repainted(wish: Wish, made: ShellDesign) -> Row:
	var asked: Array[int] = []
	for wanted: WishTrait in wish.traits:
		asked.append_array(wanted.colours)
	var paint: int = StarColours.Id.VIOLET
	for colour: int in [StarColours.Id.VIOLET, StarColours.Id.GREEN, StarColours.Id.RED]:
		var is_free: bool = true
		for other: int in asked:
			var alone: PackedFloat32Array = PackedFloat32Array()
			alone.resize(StarColours.COUNT)
			alone[colour] = 1.0
			is_free = is_free and StarColours.share(alone, other) == 0.0
		if is_free:
			paint = colour
			break
	var other_shell: ShellDesign = made.copy()
	for index: int in other_shell.lower_kinds.size():
		var family: int = StarKind.family(other_shell.lower_kinds[index])
		other_shell.lower_kinds[index] = StarKind.pack(family, paint)
	other_shell.mirrored = true
	var row: Row = Row.new("another colour", other_shell, Verdict.Mood.PUZZLED)
	if made.inner_at.is_empty():
		_demand(row, wish, [WishTrait.Kind.COLOURS, WishTrait.Kind.TURNS], Must.MISS)
		_demand(row, wish, [WishTrait.Kind.HALVES], Must.MISS)
	return row


## A heart for everybody who did not ask for one.
static func _wrong_figure(wish: Wish, plan: ShellPlan) -> Row:
	var asked: Array[int] = []
	for wanted: WishTrait in wish.traits:
		asked.append(wanted.shape)
	var tool: Catalogue.Tool = Catalogue.Tool.HEART
	if asked.has(BloomShape.Id.HEART):
		tool = Catalogue.Tool.STAR
	var other: ShellPlan = ShellPlan.new()
	other.casing = plan.casing
	other.tool = tool
	other.layer = BenchGeometry.Layer.PLATE
	other.kind = StarKind.pack(StarFamilies.Id.PEONY, StarColours.Id.WHITE)
	var row: Row = Row.new("another figure", PlanPacker.pack(other).design, Verdict.Mood.PUZZLED)
	_demand(row, wish, FIGURES + [WishTrait.Kind.PETALS], Must.MISS)
	return row


static func _noisy(wish: Wish, made: ShellDesign) -> Row:
	var loud: ShellDesign = made.copy()
	loud.charge = 1.0
	for index: int in loud.lower_kinds.size():
		var colour: int = StarKind.colour(loud.lower_kinds[index])
		loud.lower_kinds[index] = StarKind.pack(StarFamilies.Id.CRACKLE, colour)
	var row: Row = Row.new("crackle and full charge", loud, Verdict.Mood.PUZZLED)
	for index: int in wish.traits.size():
		var asked: WishTrait = wish.traits[index]
		if asked.kind == WishTrait.Kind.LOUDNESS and asked.high < 0.7 and loud.star_count() > 20:
			row.must[index] = Must.MISS
	return row


## One star too few and a handful too many, for those who count.
static func _miscounted(wish: Wish, made: ShellDesign) -> Array[Row]:
	var result: Array[Row] = []
	var fewer: ShellDesign = made.copy()
	fewer.lower.resize(maxi(made.lower.size() - 1, 0))
	fewer.lower_kinds.resize(fewer.lower.size())
	var row: Row = Row.new("a star is missing", fewer, Verdict.Mood.PUZZLED)
	for index: int in wish.traits.size():
		var asked: WishTrait = wish.traits[index]
		if asked.kind == WishTrait.Kind.COUNT and asked.low == asked.high:
			row.must[index] = Must.MISS
	result.append(row)
	return result


static func _demand(row: Row, wish: Wish, kinds: Array, what: Must) -> void:
	for index: int in wish.traits.size():
		if kinds.has(wish.traits[index].kind):
			row.must[index] = what


static func _forget(row: Row, wish: Wish, kind: WishTrait.Kind) -> void:
	for index: int in wish.traits.size():
		if wish.traits[index].kind == kind:
			row.must.erase(index)
