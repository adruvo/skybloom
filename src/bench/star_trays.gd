class_name StarTrays
extends Node3D
## The stars that can be used tonight, each kind in its own small tray. The heap shrinks with
## what is left; the number on the front says it exactly.

const COLUMNS: int = 4
const PITCH: Vector2 = Vector2(0.076, 0.088)
const FIRST: Vector3 = Vector3(-0.302, 0.0, -0.17)
const STAR: float = 0.0088
const HEAP: int = 17
## One star is glued to the label, so an empty tray still says what belongs in it.
const SAMPLE: float = 0.0058
const SAMPLE_AT: Vector3 = Vector3(-0.022, 0.014, 0.034)
## Stars in the bowl per star in the heap, so that a full tray means plenty.
const SHARE: float = 8.0

var items: Array[ShelfItem] = []

var _view: BenchView
var _heaps: BenchStars
var _counts: Array[Label3D] = []
var _trays: Array[MeshInstance3D] = []


func _init(view: BenchView) -> void:
	_view = view
	_heaps = BenchStars.new(view.workshop.part("Star").mesh, false)


func _ready() -> void:
	add_child(_heaps)
	for index: int in _view.kinds.size():
		var kind: int = _view.kinds[index]
		var tray: MeshInstance3D = _view.workshop.copy_of("Tray")
		tray.position = _place(index)
		add_child(tray)
		_trays.append(tray)
		var count: Label3D = Label3D.new()
		count.pixel_size = 0.0004
		count.font_size = 44
		count.outline_size = 0
		count.modulate = Palette.INK
		count.position = Vector3(0.006, 0.0148, 0.0345)
		count.rotation.x = -PI * 0.3
		tray.add_child(count)
		_counts.append(count)
		items.append(
			ShelfItem.new(
				tray.position, 0.044, tray, _title.bind(kind), _view.choose_kind.bind(kind)
			)
		)


func refresh() -> void:
	var points: PackedVector3Array = PackedVector3Array()
	var kinds: PackedInt32Array = PackedInt32Array()
	var radii: PackedFloat32Array = PackedFloat32Array()
	for index: int in _view.kinds.size():
		var kind: int = _view.kinds[index]
		var left: int = _view.state.left_of(kind)
		_counts[index].text = str(left)
		var chosen: bool = kind == _view.kind
		_trays[index].material_overlay = Materials.named("chosen") if chosen else null
		for star: int in mini(ceili(float(left) / SHARE), HEAP):
			points.append(_place(index) + _in_heap(star))
			kinds.append(kind)
			radii.append(STAR)
		points.append(_place(index) + SAMPLE_AT)
		kinds.append(kind)
		radii.append(SAMPLE)
	_heaps.show_loose(points, kinds, radii)


func place_of(kind: int) -> Vector3:
	return _place(_view.kinds.find(kind))


func _title(kind: int) -> String:
	return Ui.star_name(kind)


## Rows end beside the bowl, a short last one too, so no tray leaves a narrow screen.
func _place(index: int) -> Vector3:
	var row: int = floori(float(index) / float(COLUMNS))
	var in_row: int = mini(_view.kinds.size() - row * COLUMNS, COLUMNS)
	var column: int = index % COLUMNS + COLUMNS - in_row
	return FIRST + Vector3(-float(COLUMNS - 1 - column) * PITCH.x, 0.0, float(row) * PITCH.y)


## Twelve stars on the floor of the tray, the rest on top of them.
static func _in_heap(star: int) -> Vector3:
	var above: bool = star >= 12
	var number: int = star - 12 if above else star
	var width: int = 3 if above else 4
	var column: float = float(number % width) - float(width - 1) * 0.5
	var row: float = float(floori(float(number) / float(width))) - (0.5 if above else 1.0)
	var loose: float = sin(float(star) * 12.9) * 0.0012
	return Vector3(
		column * 0.0152 + loose, 0.0225 if above else 0.0115, row * 0.0155 - 0.0055 - loose
	)
