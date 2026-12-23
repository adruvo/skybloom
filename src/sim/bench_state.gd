class_name BenchState
extends RefCounted
## The shell on the bench and everything a hand can do to it. The view and the bots use
## the same calls, and every one can be undone.

signal changed

## Why a star found no place.
enum Refusal { NONE, FULL, NO_STOCK, TOO_CLOSE, NO_ROOM_FOR_SHELL, NO_CASING, BESIDE }
enum Step { CASING, STARS, CHARGE, CLOSE, WRAP, FUSE, READY }

const STEP_KEYS: PackedStringArray = [
	"STEP_CASING", "STEP_STARS", "STEP_CHARGE", "STEP_CLOSE", "STEP_WRAP", "STEP_FUSE", "STEP_READY"
]
const FOLDS: PackedInt32Array = [1, 2, 3, 4, 5, 6, 8, 9, 12]
## With the dividing disc also those that nobody can guess with the naked eye.
const ALL_FOLDS: PackedInt32Array = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12]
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
## Closing wraps the shell as well, and the fuse is cut to the top of the climb.
var has_belt: bool = false
var has_clock: bool = false
## The star the hand held before this one, for the cup with two bowls.
var other_kind: int = -1
## What is different this time.
var twist: BenchTwist = BenchTwist.new()
## How often the one who helps has already done something to this shell.
var helped: int = 0

## The small shell the hand would lay next, or null while there is none.
var small_shell: ShellDesign

var _in_stroke: bool = false
## Stars that found a place in this stroke.
var _laid_now: int = 0


func _init(shelf: Stock) -> void:
	stock = shelf


## Stars of the half that lies open.
func points() -> PackedVector3Array:
	return half().points()


func kinds() -> PackedInt32Array:
	return half().kinds()


func room_left() -> int:
	return half().room_left()


## Stars of a kind still on the shelf, counting what the finished shell will use.
func left_of(kind: int) -> int:
	return stock.star_count(kind) - _used(kind)


func choose_casing(casing: int) -> bool:
	if step != Step.CASING or stock.casing_count(casing) < 1:
		return false
	_record()
	design.casing = casing
	OpenHalf.new(design, false).fit()
	OpenHalf.new(design, true).fit()
	design.inner_at.clear()
	changed.emit()
	return true


## One hold of the button is one undo.
func begin_stroke() -> void:
	_record()
	_in_stroke = true
	_laid_now = 0


func end_stroke() -> void:
	if _in_stroke and BenchHelper.act(self, _laid_now):
		changed.emit()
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
	if step != Step.STARS or not twist.allows(tool):
		return 0
	if not _in_stroke:
		_record()
	var laid: int = 0
	if tool == Catalogue.Tool.SHELL:
		var place: Vector3 = BenchGeometry.on_layer(BenchGeometry.Layer.PLATE, point)
		laid = Laying.shells(self, place, folds)
	else:
		laid = Laying.stars(self, tool, layer, point, kind, folds, ring)
	if laid > 0:
		_laid_now += laid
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
	var taken: int = 0
	for fold: int in folds:
		taken += half().take(BenchGeometry.turned(middle, fold, folds), reach, _kept())
	if taken > 0:
		changed.emit()
	return taken


func clear_half() -> void:
	var kept: int = _kept()
	if step != Step.STARS or (points().size() <= kept and design.inner_at.is_empty()):
		return
	_record()
	design.inner_at.clear()
	half().keep_first(kept)
	changed.emit()


## Turns the paper plate over before the shell is closed, so that what is on it reads from
## the other side of the bay.
func turn_plate() -> bool:
	if step != Step.CLOSE or old_stars > 0 or not design.has_plate():
		return false
	_record()
	design.turn_plate()
	changed.emit()
	return true


func pour_charge(amount: float) -> void:
	if step != Step.CHARGE:
		return
	if not _in_stroke:
		_record()
	design.charge = clampf(design.charge + amount, 0.0, twist.powder)
	changed.emit()


## Presses the halves together. The other half is the mirror of this one, or, when two
## were packed, the second one.
func close() -> bool:
	if step != Step.CLOSE:
		return false
	_record()
	if has_belt and not twist.wants_all_paper:
		design.wraps = ShellDesign.MAX_WRAPS
		_enter(Step.WRAP)
		_enter(_after_wrap())
	else:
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
	if design.mirrored or old_stars > 0:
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
			if points().is_empty() and design.inner_at.is_empty():
				return false
			return twist.has_all_stones(design)
		Step.CLOSE, Step.READY:
			return false
		Step.WRAP:
			return twist.has_all_paper(design)
	return true


func advance() -> bool:
	if not can_advance():
		return false
	_record()
	if step == Step.STARS and on_upper:
		_enter(Step.CLOSE)
	elif step == Step.WRAP:
		_enter(_after_wrap())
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
	if wanted == Step.FUSE and twist.has_cut_fuse():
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
	if twist.has_cut_fuse():
		design.fuse = twist.fuse
	design.charge = minf(design.charge, twist.powder)
	on_upper = false
	_enter(Step.READY)
	changed.emit()


## An empty bench for a new shell. Without a choice of casings it starts with the stars. An
## old shell brings its casing and its stars, and the gaps are the work.
func open(old: ShellDesign = null) -> void:
	reset()
	if twist.has_cut_fuse():
		design.fuse = twist.fuse
	if old != null:
		design = old.copy()
		old_stars = design.lower.size()
		# One whole half: what is missing is the other one.
		on_upper = not design.mirrored
	elif first_step() == Step.CASING:
		return
	else:
		design.casing = stock.largest_casing()
	_enter(Step.STARS)
	changed.emit()


func reset() -> void:
	old_stars = 0
	design = ShellDesign.new()
	step = Step.CASING
	reached = Step.CASING
	refused = Refusal.NONE
	on_upper = false
	helped = 0
	history.clear()
	changed.emit()


func to_dict() -> Dictionary:
	return {
		"design": design.to_dict(),
		"step": step,
		"reached": reached,
		"on_upper": on_upper,
		"old_stars": old_stars,
		"helped": helped,
	}


func read(data: Dictionary) -> void:
	design = ShellDesign.from_dict(Fields.table(data, "design"))
	step = clampi(Fields.whole(data, "step"), 0, Step.READY) as Step
	reached = clampi(Fields.whole(data, "reached"), step, Step.READY) as Step
	on_upper = Fields.flag(data, "on_upper") and not design.mirrored
	old_stars = clampi(Fields.whole(data, "old_stars"), 0, design.lower.size())
	helped = maxi(Fields.whole(data, "helped"), 0)
	history.clear()


func _after_wrap() -> Step:
	return Step.READY if has_clock or twist.has_cut_fuse() else Step.FUSE


func _enter(next: Step) -> void:
	step = next
	reached = maxi(reached, next) as Step


func _used(kind: int) -> int:
	return design.used().get(kind, 0)


## The half that lies open.
func half() -> OpenHalf:
	return OpenHalf.new(design, on_upper)


## Stars at the start of the open half that cannot be taken out.
func _kept() -> int:
	return 0 if on_upper else old_stars


func _record() -> void:
	if not _in_stroke:
		history.record(_snapshot())


func _snapshot() -> Dictionary:
	return {"design": design.to_dict(), "step": step, "on_upper": on_upper, "helped": helped}


func _restore(past: Dictionary) -> void:
	design = ShellDesign.from_dict(Fields.table(past, "design"))
	var was: Step = past["step"]
	_enter(was)
	on_upper = past["on_upper"]
	helped = past["helped"]
	changed.emit()
