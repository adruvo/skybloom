class_name Laying
extends RefCounted
## Stars and small shells find their places in the open half: what one touch of a tool lays, and why
## it laid nothing.


## All places of the tool within reach of the hand, each with its repeats round the bowl. Returns
## how many stars went in.
static func stars(
	bench: BenchState,
	tool: Catalogue.Tool,
	layer: BenchGeometry.Layer,
	point: Vector2,
	kind: int,
	folds: int,
	ring: float
) -> int:
	var laid: int = 0
	var half: OpenHalf = bench.half()
	var has_place: bool = tool == Catalogue.Tool.HAND
	var on: BenchGeometry.Layer = layer
	var places: PackedVector3Array = PackedVector3Array()
	if has_place:
		places.append(BenchGeometry.on_layer(layer, point))
	else:
		on = BenchGeometry.layer_for(tool, layer)
		places = _in_reach(bench, tool, on, point, ring)
		has_place = not places.is_empty()
	var next: int = BenchHelper.kind_for(bench, tool, kind)
	# Counting what is used means looking at every star, so it is only done when one was laid.
	var left: int = bench.left_of(next)
	for place: Vector3 in places:
		var more: int = half.lay(place, on, next, folds, left)
		if more > 0:
			laid += more
			next = BenchHelper.kind_for(bench, tool, kind)
			left = bench.left_of(next)
	bench.refused = BenchState.Refusal.NONE if laid > 0 else _why_not(bench, kind, has_place)
	return laid


static func shells(bench: BenchState, place: Vector3, folds: int) -> int:
	if bench.small_shell == null:
		bench.refused = BenchState.Refusal.NO_STOCK
		return 0
	var design: ShellDesign = bench.design
	if design.inner == null or design.inner.fingerprint() != bench.small_shell.fingerprint():
		design.inner = bench.small_shell.copy()
	var laid: int = 0
	var has_casings: bool = true
	for fold: int in folds:
		if bench.half().lay_shell(BenchGeometry.turned(place, fold, folds)):
			laid += 1
			has_casings = bench.stock.covers(design)
			if not has_casings:
				design.inner_at.remove_at(design.inner_at.size() - 1)
				laid -= 1
				break
	bench.refused = _why_no_shell(design, has_casings) if laid == 0 else BenchState.Refusal.NONE
	return laid


## Places of a ring, a cup or a mould in this casing. A mould with a piece broken off has fewer.
static func slots(
	bench: BenchState, tool: Catalogue.Tool, layer: BenchGeometry.Layer, ring: float
) -> PackedVector3Array:
	var all: PackedVector3Array = BenchGeometry.slots(tool, bench.design.casing, layer, ring)
	return bench.twist.left_of_mould(tool, all)


## Small casings on the shelf, without those in this shell.
static func shells_left(bench: BenchState) -> int:
	return bench.stock.casing_count(Casings.Id.THREE) - bench.design.inner_at.size()


static func _in_reach(
	bench: BenchState, tool: Catalogue.Tool, layer: BenchGeometry.Layer, point: Vector2, ring: float
) -> PackedVector3Array:
	var result: PackedVector3Array = PackedVector3Array()
	var reach: float = BenchState.SNAP
	if tool in [Catalogue.Tool.POUR, Catalogue.Tool.PAIR]:
		reach = BenchState.POUR_WIDTH * bench.twist.cup
	for slot: Vector3 in slots(bench, tool, layer, ring):
		if Vector2(slot.x, slot.z).distance_to(point) <= reach:
			result.append(slot)
	return result


## has_place: the tool lays stars where the hand was.
static func _why_not(bench: BenchState, kind: int, has_place: bool) -> BenchState.Refusal:
	if bench.room_left() < 1:
		return BenchState.Refusal.FULL
	if not has_place:
		return BenchState.Refusal.BESIDE
	if bench.left_of(kind) < 2:
		return BenchState.Refusal.NO_STOCK
	return BenchState.Refusal.TOO_CLOSE


static func _why_no_shell(design: ShellDesign, has_casings: bool) -> BenchState.Refusal:
	if not has_casings:
		return BenchState.Refusal.NO_CASING
	if design.inner_at.size() >= InnerShells.MOST[design.casing]:
		return BenchState.Refusal.NO_ROOM_FOR_SHELL
	return BenchState.Refusal.TOO_CLOSE
