class_name FinaleAnswer
extends RefCounted
## What the harbour says when somebody fired the finale well with their own hand: the crew sends up
## one soft gold shell after the last spark, and three when nothing in it was late. It follows from
## the run alone, so a replay shows it again. It is worth no money and no points, and nobody is told
## about it who let the board fire.

enum Kind { NONE, ONE, THREE }

## Fewer shells than this are no finale; then the last ones of the night count.
const LEAST_SHOTS: int = 3
const GOOD_SHARE: float = 0.75
## The sky is dark for so long before it.
const PAUSE: float = 0.5
const APART: float = 0.55
const STARS: int = 46
const CHARGE: float = 0.3

static var _bloom: Bloom

var kind: Kind = Kind.NONE
var shots: Array[ShowTape.Shot] = []


## Nothing in it while shells still wait, or when the finale did not go well.
static func of(run: ShowRun, mortars: int) -> FinaleAnswer:
	var result: FinaleAnswer = FinaleAnswer.new()
	result.kind = kind_of(run)
	if result.kind == Kind.NONE:
		return result
	var used: Vector2i = Vector2i(mortars - 1, 0)
	for shot: ShowRun.Shot in run.shots:
		used = Vector2i(mini(used.x, shot.cue.mortar), maxi(used.y, shot.cue.mortar))
	@warning_ignore("integer_division")
	var places: PackedInt32Array = [(used.x + used.y) / 2]
	if result.kind == Kind.THREE:
		places.append_array([used.x, used.y])
	var shell: Bloom = bloom()
	var first: float = run.dark_at() + PAUSE - shell.burst_at
	for index: int in places.size():
		var at: float = first + APART * float(index)
		result.shots.append(ShowTape.Shot.new(shell, places[index], 1, at))
	return result


static func kind_of(run: ShowRun) -> Kind:
	if not run.by_hand or run.next() != null or run.shots.size() < LEAST_SHOTS:
		return Kind.NONE
	var finale: Array[ShowRun.Shot] = []
	for shot: ShowRun.Shot in run.shots:
		if shot.cue.at >= run.last_burst() - Excitement.LAST_SECONDS:
			finale.append(shot)
	if finale.size() < LEAST_SHOTS:
		finale = run.shots.slice(-LEAST_SHOTS)
	var good: int = 0
	for shot: ShowRun.Shot in finale:
		good += int(shot.accuracy >= ShowRun.ON_TIME)
	if good == finale.size():
		return Kind.THREE
	return Kind.ONE if float(good) >= float(finale.size()) * GOOD_SHARE else Kind.NONE


## A small gold willow without a noise, so that it may fly on every night of the year.
static func bloom() -> Bloom:
	if _bloom == null:
		var stars: int = StarKind.pack(StarFamilies.Id.WILLOW, StarColours.Id.GOLD)
		var design: ShellDesign = ShellDesign.ball(Casings.Id.FOUR, stars, STARS)
		design.charge = CHARGE
		_bloom = BloomBuilder.build(design)
	return _bloom


## Shells that leave between two moments of the show.
func between(from: float, to: float) -> Array[ShowTape.Shot]:
	var result: Array[ShowTape.Shot] = []
	for shot: ShowTape.Shot in shots:
		if shot.at > from and shot.at <= to:
			result.append(shot)
	return result


## When the last of it opens, below everything when there is nothing.
func last_burst() -> float:
	return -INF if shots.is_empty() else shots[-1].bursts_at()


## When the last of it is out.
func ends_at() -> float:
	return -INF if shots.is_empty() else shots[-1].at + shots[-1].bloom.duration
