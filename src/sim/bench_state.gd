class_name BenchState
extends RefCounted
## The shell on the bench and everything a hand can do to it. The view and the bots use
## the same calls, and every one can be undone.

signal changed

## Why a star found no place.
enum Refusal { NONE, FULL, NO_STOCK, TOO_CLOSE }
enum Step { CASING, STARS, CHARGE, CLOSE, WRAP, FUSE, READY }

const STEP_KEYS: PackedStringArray = [
	"STEP_CASING", "STEP_STARS", "STEP_CHARGE", "STEP_CLOSE", "STEP_WRAP", "STEP_FUSE", "STEP_READY"
]
const FOLDS: PackedInt32Array = [1, 2, 3, 4, 5, 6, 8, 9, 12]
## How near the hand must be to a slot of a ring or mould, and how wide it pours.
const SNAP: float = 0.13
const POUR_WIDTH: float = 0.3

var design: ShellDesign = ShellDesign.new()
var step: Step = Step.CASING
## The farthest step this shell has been to. Everything up to there can be opened again.
var reached: Step = Step.CASING
## What kept the last stroke from laying anything.
var refused: Refusal = Refusal.NONE
var history: UndoHistory = UndoHistory.new()
## Packing the second, different half.
var on_upper: bool = false
var stock: Stock
## Stars of an old shell that is being repaired. They came with it and stay in it.
var old_stars: int = 0
## Sheets of paper that one turn of the shell takes up.
var sheets: int = 1

var _in_stroke: bool = false


func _init(shelf: Stock) -> void:
	stock = shelf


## Stars of the half that lies open.
func points() -> PackedVector3Array:
	return design.upper if on_upper else design.lower


func kinds() -> PackedInt32Array:
	return design.upper_kinds if on_upper else design.lower_kinds


func room_left() -> int:
	return design.half_capacity() - points().size()


## Stars of a kind still on the shelf, counting what the finished shell will use.
func left_of(kind: int) -> int:
	return stock.star_count(kind) - _used(kind)


func choose_casing(casing: int) -> bool:
	if step != Step.CASING or stock.casing_count(casing) < 1:
		return false
	_record()
	design.casing = casing
	var most: int = design.half_capacity()
	if design.lower.size() > most:
		design.lower.resize(most)
		design.lower_kinds.resize(most)
	if design.upper.size() > most:
		design.upper.resize(most)
		design.upper_kinds.resize(most)
	changed.emit()
	return true


## One hold of the button is one undo.
func begin_stroke() -> void:
	_record()
	_in_stroke = true


func end_stroke() -> void:
	_in_stroke = false
	history.drop_if_same(_snapshot())


## Lays stars where the hand is. point is in the opening, ring the radius of the ring being
## laid. Returns how many found a place.
func lay(
	tool: Catalogue.Tool,
	layer: BenchGeometry.Layer,
	point: Vector2,
	kind: int,
	folds: int = 1,
	ring: float = 0.0
) -> int:
	if step != Step.STARS:
		return 0
	if not _in_stroke:
		_record()
	var laid: int = 0
	if tool == Catalogue.Tool.HAND:
		laid = _place(BenchGeometry.on_layer(layer, point), layer, kind, folds)
	else:
		var on: BenchGeometry.Layer = BenchGeometry.layer_for(tool, layer)
		var reach: float = POUR_WIDTH if tool == Catalogue.Tool.POUR else SNAP
		for slot: Vector3 in BenchGeometry.slots(tool, design.casing, on, ring):
			if Vector2(slot.x, slot.z).distance_to(point) <= reach:
				laid += _place(slot, on, kind, folds)
	refused = Refusal.NONE if laid > 0 else _why_not(kind)
	if laid > 0:
		changed.emit()
	return laid


## Takes away stars near a point, with the same symmetry.
func pick_up(layer: BenchGeometry.Layer, point: Vector2, folds: int = 1) -> int:
	if step != Step.STARS:
		return 0
	if not _in_stroke:
		_record()
	var reach: float = BenchGeometry.spacing(design.casing, layer) * 0.75
	var middle: Vector3 = BenchGeometry.on_layer(layer, point)
	var before: int = points().size()
	for fold: int in folds:
		_remove_near(BenchGeometry.turned(middle, fold, folds), reach)
	var taken: int = before - points().size()
	if taken > 0:
		changed.emit()
	return taken


func clear_half() -> void:
	var kept: int = _kept()
	if step != Step.STARS or points().size() <= kept:
		return
	_record()
	_set_half(points().slice(0, kept), kinds().slice(0, kept))
	changed.emit()


## Turns the paper plate over before the shell is closed, so that what is on it reads from
## the other side of the bay.
func turn_plate() -> bool:
	if step != Step.CLOSE or old_stars > 0 or not design.has_plate():
		return false
	_record()
	design.lower = _turned_over(design.lower)
	design.upper = _turned_over(design.upper)
	changed.emit()
	return true


func pour_charge(amount: float) -> void:
	if step != Step.CHARGE:
		return
	if not _in_stroke:
		_record()
	design.charge = clampf(design.charge + amount, 0.0, 1.0)
	changed.emit()


## Presses the halves together. The other half is the mirror of this one, or, when two
## were packed, the second one.
func close() -> bool:
	if step != Step.CLOSE:
		return false
	_record()
	_enter(Step.WRAP)
	changed.emit()
	return true


## Puts the packed half aside and opens an empty one to pack it differently.
func open_other_half() -> bool:
	if step != Step.CLOSE or not design.mirrored:
		return false
	_record()
	design.mirrored = false
	on_upper = true
	step = Step.STARS
	changed.emit()
	return true


## Throws the second half away again.
func use_mirror() -> void:
	if design.mirrored:
		return
	_record()
	design.mirrored = true
	design.upper.clear()
	design.upper_kinds.clear()
	on_upper = false
	changed.emit()


func wrap() -> bool:
	if step != Step.WRAP or design.wraps >= ShellDesign.MAX_WRAPS:
		return false
	_record()
	design.wraps = mini(design.wraps + sheets, ShellDesign.MAX_WRAPS)
	changed.emit()
	return true


func cut_fuse(length: float) -> void:
	if step != Step.FUSE:
		return
	if not _in_stroke:
		_record()
	design.fuse = clampf(length, 0.0, 1.0)
	changed.emit()


func can_advance() -> bool:
	match step:
		Step.CASING:
			return stock.casing_count(design.casing) > 0
		Step.STARS:
			return not points().is_empty()
		Step.CLOSE, Step.READY:
			return false
	return true


func advance() -> bool:
	if not can_advance():
		return false
	_record()
	if step == Step.STARS and on_upper:
		_enter(Step.CLOSE)
	else:
		_enter((step + 1) as Step)
	changed.emit()
	return true


## The first step that has something to decide: one kind of casing on the shelf is no choice,
## and an old shell comes with its own.
func first_step() -> Step:
	return Step.CASING if old_stars == 0 and stock.casings_to_choose() != 1 else Step.STARS


func can_go_to(wanted: Step) -> bool:
	if wanted < first_step() or wanted > reached:
		return false
	# The two halves of a shell take turns under the same name.
	var other_half: bool = step == Step.STARS and not design.mirrored
	return (wanted != step or other_half) and (wanted <= Step.STARS or not design.is_empty())


## Opens a step again that this shell has already been through, or returns to where it was.
## Nothing that was done in between is lost.
func go_to(wanted: Step) -> bool:
	if not can_go_to(wanted):
		return false
	_record()
	var turns: bool = step == Step.STARS and on_upper
	on_upper = wanted == Step.STARS and not design.mirrored and not turns
	step = wanted
	changed.emit()
	return true


func undo() -> bool:
	if _in_stroke or not history.can_undo():
		return false
	_restore(history.undo(_snapshot()))
	return true


func redo() -> bool:
	if _in_stroke or not history.can_redo():
		return false
	_restore(history.redo(_snapshot()))
	return true


## Starts from a finished recipe, ready to change or deliver.
func load_design(source: ShellDesign) -> void:
	if old_stars > 0:
		return
	_record()
	design = source.copy()
	on_upper = false
	_enter(Step.READY)
	changed.emit()


## Opens an old shell. Its casing is given, its stars stay, the gaps are the work.
func open_old(shell: ShellDesign) -> void:
	reset()
	design = shell.copy()
	old_stars = design.lower.size()
	_enter(Step.STARS)
	changed.emit()


## An empty bench for a new shell. Without a choice of casings it starts with the stars.
func open_new() -> void:
	reset()
	if first_step() == Step.CASING:
		return
	for casing: int in Casings.COUNT:
		if stock.casing_count(casing) > 0:
			design.casing = casing
	_enter(Step.STARS)
	changed.emit()


func reset() -> void:
	old_stars = 0
	design = ShellDesign.new()
	step = Step.CASING
	reached = Step.CASING
	refused = Refusal.NONE
	on_upper = false
	history.clear()
	changed.emit()


func to_dict() -> Dictionary:
	return {
		"design": design.to_dict(),
		"step": step,
		"reached": reached,
		"on_upper": on_upper,
		"old_stars": old_stars,
	}


func read(data: Dictionary) -> void:
	design = ShellDesign.from_dict(Fields.table(data, "design"))
	step = clampi(Fields.whole(data, "step"), 0, Step.READY) as Step
	reached = clampi(Fields.whole(data, "reached"), step, Step.READY) as Step
	on_upper = Fields.flag(data, "on_upper") and not design.mirrored
	old_stars = clampi(Fields.whole(data, "old_stars"), 0, design.lower.size())
	history.clear()


func _enter(next: Step) -> void:
	step = next
	reached = maxi(reached, next) as Step


func _why_not(kind: int) -> Refusal:
	if room_left() < 1:
		return Refusal.FULL
	return Refusal.NO_STOCK if left_of(kind) < 2 else Refusal.TOO_CLOSE


func _used(kind: int) -> int:
	return design.used().get(kind, 0)


func _place(point: Vector3, layer: BenchGeometry.Layer, kind: int, folds: int) -> int:
	var gap: float = BenchGeometry.spacing(design.casing, layer) * 0.98
	var copies: int = 2 if design.mirrored and absf(point.y) > ShellDesign.RIM else 1
	var left: int = left_of(kind)
	var laid: int = 0
	for fold: int in folds:
		var place: Vector3 = ShellDesign.on_grain(BenchGeometry.turned(point, fold, folds))
		if room_left() < 1 or left < copies or not _is_free(place, gap):
			continue
		if on_upper:
			design.upper.append(place)
			design.upper_kinds.append(kind)
		else:
			design.lower.append(place)
			design.lower_kinds.append(kind)
		left -= copies
		laid += 1
	return laid


func _is_free(place: Vector3, gap: float) -> bool:
	for other: Vector3 in points():
		if other.distance_squared_to(place) < gap * gap:
			return false
	return true


func _remove_near(middle: Vector3, reach: float) -> void:
	var keep: PackedVector3Array = PackedVector3Array()
	var keep_kinds: PackedInt32Array = PackedInt32Array()
	var all: PackedVector3Array = points()
	var all_kinds: PackedInt32Array = kinds()
	for index: int in all.size():
		if index < _kept() or all[index].distance_to(middle) > reach:
			keep.append(all[index])
			keep_kinds.append(all_kinds[index])
	_set_half(keep, keep_kinds)


static func _turned_over(half: PackedVector3Array) -> PackedVector3Array:
	var result: PackedVector3Array = half.duplicate()
	for index: int in result.size():
		if absf(result[index].y) <= ShellDesign.RIM:
			result[index].x = -result[index].x
	return result


## Stars at the start of the open half that cannot be taken out.
func _kept() -> int:
	return 0 if on_upper else old_stars


func _set_half(new_points: PackedVector3Array, new_kinds: PackedInt32Array) -> void:
	if on_upper:
		design.upper = new_points
		design.upper_kinds = new_kinds
	else:
		design.lower = new_points
		design.lower_kinds = new_kinds


func _snapshot() -> Dictionary:
	return {
		"lower": design.lower.duplicate(),
		"lower_kinds": design.lower_kinds.duplicate(),
		"upper": design.upper.duplicate(),
		"upper_kinds": design.upper_kinds.duplicate(),
		"casing": design.casing,
		"mirrored": design.mirrored,
		"charge": design.charge,
		"wraps": design.wraps,
		"fuse": design.fuse,
		"step": step,
		"on_upper": on_upper,
	}


func _record() -> void:
	if not _in_stroke:
		history.record(_snapshot())


func _restore(past: Dictionary) -> void:
	design = ShellDesign.new()
	design.lower = past["lower"]
	design.lower_kinds = past["lower_kinds"]
	design.upper = past["upper"]
	design.upper_kinds = past["upper_kinds"]
	design.casing = past["casing"]
	design.mirrored = past["mirrored"]
	design.charge = past["charge"]
	design.wraps = past["wraps"]
	design.fuse = past["fuse"]
	var was: Step = past["step"]
	_enter(was)
	on_upper = past["on_upper"]
	changed.emit()
