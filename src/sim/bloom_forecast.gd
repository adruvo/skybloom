class_name BloomForecast
extends RefCounted
## What a shell that is not finished yet will be: as if the paper were already round it, and as
## long as nobody has poured, with a weak, a medium and a strong charge. It names a shape only
## when it is the same whatever the hand does next. A wrong word on the slate is worse than none.

const MEDIUM: float = 0.45
const CHARGES: PackedFloat32Array = [0.2, 0.8]
## Said only of a bloom that has them. These two say that something is still missing.
const UNSAID: Array[BloomShape.Id] = [BloomShape.Id.FREE, BloomShape.Id.FLAT]

var traits: BloomTraits
var shape: BloomShape.Id = BloomShape.Id.FREE

var _finished: ShellDesign
## Charges that still have to agree.
var _open: PackedFloat32Array = PackedFloat32Array()


func _init(design: ShellDesign, is_charged: bool, is_wrapped: bool) -> void:
	_finished = finished_like(design, is_charged, is_wrapped)
	if not is_charged:
		_open = CHARGES.duplicate()


static func of(design: ShellDesign, is_charged: bool, is_wrapped: bool) -> BloomForecast:
	var result: BloomForecast = BloomForecast.new(design, is_charged, is_wrapped)
	while not result.look():
		pass
	return result


## Measures one sky. True when nothing is left to look at. One a frame, so the hand never waits.
func look() -> bool:
	if traits == null:
		traits = BloomAnalyser.measure(BloomBuilder.build(_finished))
		shape = _sure_shape(traits)
	else:
		_finished.charge = _open[-1]
		_open.resize(_open.size() - 1)
		var other: BloomTraits = BloomAnalyser.measure(BloomBuilder.build(_finished))
		if _sure_shape(other) != shape:
			shape = BloomShape.Id.FREE
	return _open.is_empty() or shape == BloomShape.Id.FREE


## The same shell with everything done that still has to be done, in the usual way.
static func finished_like(design: ShellDesign, is_charged: bool, is_wrapped: bool) -> ShellDesign:
	var result: ShellDesign = design.copy()
	if not is_wrapped:
		result.wraps = ShellDesign.MAX_WRAPS
	if not is_charged:
		result.charge = MEDIUM
	return result


func names_shape() -> bool:
	return shape != BloomShape.Id.FREE


static func _sure_shape(seen: BloomTraits) -> BloomShape.Id:
	if UNSAID.has(seen.shape) or seen.shape_fits[seen.shape] < BloomShape.READ:
		return BloomShape.Id.FREE
	return seen.shape
