class_name ShareReader
extends RefCounted
## Reads what ShareWriter wrote. It never reads past the end, never takes a number on trust and
## never makes more of anything than a player could. After the first thing that is wrong it only
## returns nothing, and is_fine() says so.

## Longest id of a commission or a shell of the town.
const LONGEST_WORD: int = 40
## Shells in one show: more than a whole story has.
const MOST_SHELLS: int = 160
const MOST_CUES: int = 400
## The outer bowl and a little rounding.
const FARTHEST: float = 1.0

var _from: StreamPeerBuffer = StreamPeerBuffer.new()
var _fine: bool = true


func _init(bytes: PackedByteArray) -> void:
	_from.data_array = bytes


## True when nothing was wrong and nothing is left over.
func is_fine() -> bool:
	return _fine and _from.get_available_bytes() == 0


func recipe() -> Recipe:
	var title: int = _byte()
	var id: String = _word()
	var design: ShellDesign = _design()
	var has_inner: int = _byte()
	_need(has_inner <= 1)
	if _fine and has_inner == 1:
		_read_inner(design)
	_need(not design.is_empty())
	_need(title < Recipe.TITLES)
	if not _fine:
		return null
	var result: Recipe = Recipe.new(id, design, 0.0)
	result.title = title
	return result


## version is the one of the code. The first one knew neither the story nor another reload.
func night(version: int) -> OpenNight:
	var result: OpenNight = OpenNight.new()
	result.title = _byte()
	var place: int = _byte()
	_need(result.title < Recipe.TITLES and place < Shows.Place.size())
	result.place = clampi(place, 0, Shows.Place.size() - 1) as Shows.Place
	result.length = _byte()
	result.mortars = _byte()
	result.season = _byte()
	_need(result.length < OpenNight.LENGTHS.size() and result.season < OpenNight.SEASONS.size())
	_need(result.mortars >= OpenNight.LEAST_MORTARS and result.mortars <= Shows.MOST_MORTARS)
	if version > 1:
		_read_board(result)
	var count: int = _short()
	_need(count >= 1 and count <= MOST_SHELLS)
	while _fine and result.shells.size() < count:
		result.shells.append(recipe())
	_read_cues(result)
	return result if _fine else null


## How fast it loads, and the night of the story it belongs to.
func _read_board(night_read: OpenNight) -> void:
	night_read.reload = float(_byte()) / ShareWriter.RELOAD_STEPS
	_need(night_read.reload >= ShowProgramme.LEAST_RELOAD)
	_need(night_read.reload <= ShowProgramme.RELOAD)
	var show: String = _letters()
	_need(show.is_empty() or Shows.TABLE.has(show))
	if _fine and not show.is_empty():
		night_read.belongs_to(show)
		_need(night_read.mortars >= Shows.programme(show).mortars)


## Every entry goes on the board as if a hand had laid it there, so the rules of the board hold.
func _read_cues(night_read: OpenNight) -> void:
	var count: int = _short()
	_need(count >= 1 and count <= MOST_CUES)
	if not _fine:
		return
	var board: ShowProgramme = night_read.programme()
	for index: int in count:
		var shell: int = _short()
		var at: float = float(_short()) * ShowProgramme.GRID
		var mortar: int = _byte()
		var volley: int = _byte()
		_need(shell < night_read.shells.size() and at <= board.seconds)
		_need(mortar < night_read.mortars)
		if not _fine:
			return
		_need(board.add(shell, at, mortar, volley) != null)
	night_read.cues = board.cues


func _design() -> ShellDesign:
	var design: ShellDesign = ShellDesign.new()
	var casing: int = _byte()
	var wraps: int = _byte()
	design.mirrored = _byte() == 1
	_need(casing < Casings.COUNT and wraps <= ShellDesign.MAX_WRAPS)
	if not _fine:
		return design
	design.casing = casing
	design.wraps = wraps
	design.charge = _share()
	design.fuse = _share()
	_read_half(design, design.lower, design.lower_kinds)
	if not design.mirrored:
		_read_half(design, design.upper, design.upper_kinds)
	return design


func _read_half(design: ShellDesign, points: PackedVector3Array, kinds: PackedInt32Array) -> void:
	var count: int = _short()
	_need(count <= design.half_capacity())
	# x and z take two bytes each and the layer one, so a made up number is found out here.
	_need(_from.get_available_bytes() >= count * 5)
	if not _fine:
		return
	var xs: PackedInt32Array = _shorts(count)
	var zs: PackedInt32Array = _shorts(count)
	for index: int in count:
		var layer: int = _byte()
		_need(layer <= ShareWriter.LOOSE)
		if not _fine:
			return
		var high: int = _signed_short() if layer == ShareWriter.LOOSE else _signed_byte()
		if layer < ShareWriter.LOOSE:
			high += ShareWriter.height_on(layer, xs[index], zs[index])
		var point: Vector3 = Vector3(float(xs[index]), float(high), float(zs[index]))
		point = ShellDesign.on_grain(point * ShellDesign.GRAIN)
		_need(point.length() <= FARTHEST)
		points.append(point)
	_read_kinds(count, kinds)


func _read_kinds(count: int, kinds: PackedInt32Array) -> void:
	var own: PackedInt32Array = PackedInt32Array()
	var different: int = _short()
	_need(different <= count)
	for index: int in different:
		var kind: int = _long()
		_need(StarKind.is_valid(kind))
		if not _fine:
			return
		own.append(kind)
	for index: int in count:
		var which: int = _short()
		_need(which < own.size())
		if not _fine:
			return
		kinds.append(own[which])


func _read_inner(design: ShellDesign) -> void:
	var inner: ShellDesign = _design()
	var count: int = _byte()
	_need(inner.casing == Casings.Id.THREE and not inner.is_empty() and count >= 1)
	if not _fine:
		return
	design.inner = inner
	for index: int in count:
		var x: int = _signed_short()
		var place: Vector3 = Vector3(float(x), 0.0, float(_signed_short()))
		place = ShellDesign.on_grain(place * ShellDesign.GRAIN)
		_need(InnerShells.fits(design.casing, place, design.inner_at))
		if not _fine:
			return
		design.inner_at.append(place)


## An id this game knows, or none.
func _word() -> String:
	var word: String = _letters()
	_need(word.is_empty() or Recipe.is_known(word))
	return word if _fine else ""


func _letters() -> String:
	var count: int = _byte()
	_need(count <= LONGEST_WORD and _from.get_available_bytes() >= count)
	if not _fine or count == 0:
		return ""
	var bytes: PackedByteArray = _from.get_data(count)[1]
	return bytes.get_string_from_ascii()


## A number from 0 to 1.
func _share() -> float:
	var value: float = _from.get_double() if _has(8) else 0.0
	_need(is_finite(value) and value >= 0.0 and value <= 1.0)
	return value if _fine else 0.0


func _shorts(count: int) -> PackedInt32Array:
	var result: PackedInt32Array = PackedInt32Array()
	for index: int in count:
		result.append(_signed_short())
	return result


func _byte() -> int:
	return _from.get_u8() if _has(1) else 0


func _signed_byte() -> int:
	return _from.get_8() if _has(1) else 0


func _short() -> int:
	return _from.get_u16() if _has(2) else 0


func _signed_short() -> int:
	return _from.get_16() if _has(2) else 0


func _long() -> int:
	return _from.get_u32() if _has(4) else 0


func _has(bytes: int) -> bool:
	_need(_from.get_available_bytes() >= bytes)
	return _fine


func _need(is_true: bool) -> void:
	_fine = _fine and is_true
