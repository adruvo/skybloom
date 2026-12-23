class_name StarCase
extends Node3D
## The stars that can be used tonight, each kind in its own place of Ilse's case. In the first
## week most places are empty. The heap shrinks with what is left; the label says it exactly.

const COLUMNS: int = 4
## Places in the case. More kinds than that lie in further layers of it.
const PAGE: int = 20
const PITCH: Vector2 = Vector2(0.066, 0.076)
const PLACE: Vector3 = Vector3(-0.505, 0.0, 0.03)
## The far edge of the case, for things on the screen that must not cover it.
const BACK: Vector3 = Vector3(-0.505, 0.03, -0.175)
const STAR: float = 0.0088
const HEAP: int = 20
const SEAL: float = 0.0072
const SEAL_AT: Vector3 = Vector3(-0.0175, 0.0185, 0.0285)
const COUNT_AT: Vector3 = Vector3(0.0075, 0.0202, 0.0288)
## Stars in the bowl per star in the heap, so that a full place means plenty.
const SHARE: float = 7.0
const BALL: float = 0.021
const BALL_AT: Vector3 = Vector3(0.0, 0.029, -0.0095)
const FRAME_AT: Vector3 = Vector3(0.0, 0.0275, -0.0095)
## Seconds for which new stars glint in the case.
const GLINTS: float = 4.0
const PULL_AT: Vector3 = Vector3(0.0, 0.018, 0.205)

## What the hand can take: the places with something in them, and the pull.
var items: Array[ShelfItem]:
	get:
		var result: Array[ShelfItem] = _items.slice(0, _shown().size())
		if _pages() > 1:
			result.append(_pull)
		return result

var _items: Array[ShelfItem] = []
var _pull: ShelfItem
var _view: BenchView
var _heaps: BenchStars
var _seals: BenchStars
var _counts: Array[Label3D] = []
var _lights: Array[MeshInstance3D] = []
## A small shell in every place, seen while the hand lays shells.
var _balls: Array[MeshInstance3D] = []
var _fresh: Array[int] = []
var _glint: float = 0.0


func _init(view: BenchView) -> void:
	_view = view
	_heaps = BenchStars.new(view.workshop)
	_seals = BenchStars.new(view.workshop, false, true)


func _ready() -> void:
	var case: MeshInstance3D = _view.workshop.copy_of("StarCase")
	case.position = PLACE
	add_child(case)
	add_child(_heaps)
	add_child(_seals)
	for index: int in PAGE:
		var place: Vector3 = _place(index)
		var count: Label3D = Label3D.new()
		count.pixel_size = 0.0004
		count.font_size = 40
		count.outline_size = 0
		count.modulate = Palette.INK
		count.position = place + COUNT_AT
		count.rotation.x = -PI * 0.42
		add_child(count)
		_counts.append(count)
		var light: MeshInstance3D = _view.workshop.copy_of("CaseFrame")
		light.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		light.position = place + FRAME_AT
		add_child(light)
		_lights.append(light)
		var ball: MeshInstance3D = _view.workshop.copy_of("Ball")
		ball.position = place + BALL_AT
		ball.scale = Vector3.ONE * BALL
		ShellBand.round(ball)
		add_child(ball)
		_balls.append(ball)
		var item: ShelfItem = ShelfItem.new(
			place, 0.042, light, _title.bind(index), _take.bind(index)
		)
		item.base = light.position.y
		_items.append(item)
	var pull: MeshInstance3D = _view.workshop.copy_of("CasePull")
	pull.position = PLACE + PULL_AT
	add_child(pull)
	_pull = ShelfItem.new(PLACE + PULL_AT, 0.05, pull, _title_pull, _turn_page)
	_pull.base = PULL_AT.y


func refresh() -> void:
	var points: PackedVector3Array = PackedVector3Array()
	var kinds: PackedInt32Array = PackedInt32Array()
	var radii: PackedFloat32Array = PackedFloat32Array()
	var seals: PackedVector3Array = PackedVector3Array()
	var seal_sizes: PackedFloat32Array = PackedFloat32Array()
	var shown: Array[int] = _shown()
	var has_shells: bool = _view.holds_shells()
	for index: int in PAGE:
		_balls[index].visible = has_shells and index < shown.size()
		if _balls[index].visible:
			ShellBand.paint(_balls[index], _view.rack[shown[index]].design)
		_counts[index].visible = index < shown.size() and _view.needs_store()
		if index >= shown.size():
			continue
		var kind: int = shown[index]
		var left: int = _left_of(kind)
		_counts[index].text = str(left)
		for star: int in 0 if has_shells else mini(ceili(float(left) / SHARE), HEAP):
			points.append(_place(index) + _in_heap(star))
			kinds.append(kind)
			radii.append(STAR)
		seals.append(_place(index) + SEAL_AT)
		seal_sizes.append(SEAL)
	show_near()
	_heaps.show_loose(points, kinds, radii)
	_seals.show_loose(seals, _painted(shown), seal_sizes)
	_pull.piece.visible = _pages() > 1


## A bright frame round the kind in the hand, and a fainter one round what it could take.
func show_near() -> void:
	var shown: Array[int] = _shown()
	var beat: float = 0.5 + 0.5 * cos(_glint * TAU)
	for index: int in PAGE:
		var is_there: bool = index < shown.size()
		var is_ours: bool = is_there and shown[index] == _chosen()
		var is_new: bool = is_there and _glint > 0.0 and _fresh.has(shown[index])
		_lights[index].visible = is_ours or is_new or (is_there and _items[index].is_near)
		_lights[index].transparency = 0.6
		if is_new:
			_lights[index].transparency = 1.0 - beat
		elif is_ours:
			_lights[index].transparency = 0.0


## The frames round these kinds breathe for a while.
func glint(kinds: Array[int]) -> void:
	_fresh = kinds
	_glint = GLINTS


func _process(delta: float) -> void:
	_glint = maxf(_glint - delta, 0.0)


func place_of(kind: int) -> Vector3:
	return _place(_shown().find(kind))


func _pages() -> int:
	return ceili(float(_all().size()) / float(PAGE))


func _page() -> int:
	return floori(float(maxi(_all().find(_chosen()), 0)) / float(PAGE))


## The layer that holds the kind in the hand.
func _shown() -> Array[int]:
	return _all().slice(_page() * PAGE, (_page() + 1) * PAGE)


## What the places hold: kinds of stars, or the numbers of the small shells.
func _all() -> Array[int]:
	if not _view.holds_shells():
		return _view.shown_kinds()
	var result: Array[int] = []
	result.assign(range(_view.rack.size()))
	return result


func _chosen() -> int:
	return _view.in_hand if _view.holds_shells() else _view.kind


func _left_of(kind: int) -> int:
	return Laying.shells_left(_view.state) if _view.holds_shells() else _view.state.left_of(kind)


## The seal of a shell has the colour that most of its stars have.
func _painted(shown: Array[int]) -> PackedInt32Array:
	if not _view.holds_shells():
		return PackedInt32Array(shown)
	var result: PackedInt32Array = PackedInt32Array()
	for index: int in shown:
		result.append(ShellPalette.main_kind(_view.rack[index].design))
	return result


func _title(index: int) -> String:
	var kind: int = _shown()[index]
	var title: String = (
		Ui.star_name(kind) if not _view.holds_shells() else tr(_view.rack[kind].name_key())
	)
	return "%s  %d" % [title, _left_of(kind)]


func _take(index: int) -> void:
	_take_one(_shown()[index])


func _take_one(which: int) -> void:
	if _view.holds_shells():
		_view.choose_shell(which)
	else:
		_view.choose_kind(which)


func _title_pull() -> String:
	return tr("BENCH_MORE_STARS")


func _turn_page() -> void:
	_take_one(_all()[posmod(_page() + 1, _pages()) * PAGE])


static func _place(index: int) -> Vector3:
	var row: int = floori(float(index) / float(COLUMNS))
	var rows: float = float(PAGE) / float(COLUMNS)
	var across: float = float(index % COLUMNS) - float(COLUMNS - 1) * 0.5
	var down: float = float(row) - (rows - 1.0) * 0.5
	return PLACE + Vector3(across * PITCH.x, 0.0, down * PITCH.y)


## Twelve stars on the floor, the rest on top of them, none of them in a row.
static func _in_heap(star: int) -> Vector3:
	var level: int = floori(float(star) / 12.0)
	var number: int = star % 12
	var wide: int = 4 if level == 0 else 3
	var column: float = float(number % wide) - float(wide - 1) * 0.5
	var row: float = float(floori(float(number) / float(wide))) - 1.0
	var loose: Vector2 = Vector2(sin(float(star) * 12.9), cos(float(star) * 7.7)) * 0.0021
	return Vector3(
		column * 0.0142 + loose.x,
		0.0145 + float(level) * 0.0105,
		row * 0.0148 - 0.0095 + loose.y + float(level) * 0.003
	)
