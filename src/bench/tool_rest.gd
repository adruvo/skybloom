class_name ToolRest
extends Node3D
## Tools on their leather roll, a card with the shell cut open (tap a layer to work on it) and
## a brass wheel with one bead for every repeat around the bowl.

const ROLL: Vector3 = Vector3(0.5, 0.0, -0.085)
const GAUGE: Vector3 = Vector3(0.442, 0.0, 0.122)
const WHEEL: Vector3 = Vector3(0.592, 0.0, 0.138)
const BEADS: float = 0.038
## Model, place on the roll, size, turn. Order as in Catalogue.Tool.
const TOOLS: Array[Array] = [
	["Tweezers", Vector3(-0.1, 0.01, 0.075), 1.0, Vector3(-PI * 0.5, 0.0, 0.0)],
	["Template", Vector3(-0.045, 0.006, -0.03), 1.0, Vector3.ZERO],
	["Scoop", Vector3(0.018, 0.036, -0.0), 0.9, Vector3.ZERO],
	["CutterHeart", Vector3(0.066, 0.005, -0.068), 0.72, Vector3.ZERO],
	["CutterStar", Vector3(0.066, 0.005, 0.002), 0.72, Vector3.ZERO],
	["CutterSpiral", Vector3(0.066, 0.005, 0.07), 0.72, Vector3.ZERO],
	["CutterLetterG", Vector3(0.114, 0.005, -0.034), 0.72, Vector3.ZERO],
	["CutterLetterR", Vector3(0.114, 0.005, 0.038), 0.72, Vector3.ZERO],
	["Ball", Vector3(-0.14, 0.024, 0.085), 0.021, Vector3.ZERO],
	["CutterFish", Vector3(0.114, 0.005, -0.1), 0.72, Vector3.ZERO],
	["CutterCrown", Vector3(0.114, 0.005, 0.105), 0.72, Vector3.ZERO],
	["Scoop", Vector3(-0.19, 0.036, -0.01), 0.75, Vector3.ZERO],
]
## Gauge parts by layer and where the hand finds them.
const LAYERS: Dictionary[int, Array] = {
	BenchGeometry.Layer.OUTER: ["GaugeOuter", 0.062],
	BenchGeometry.Layer.MIDDLE: ["GaugeMiddle", 0.036],
	BenchGeometry.Layer.CORE: ["GaugeCore", 0.01],
	BenchGeometry.Layer.PLATE: ["GaugePlate", -0.02],
}

var items: Array[ShelfItem] = []

var _view: BenchView
var _tools: Dictionary[int, MeshInstance3D] = {}
var _layers: Dictionary[int, MeshInstance3D] = {}
var _beads: Array[MeshInstance3D] = []
var _times: Label3D = Label3D.new()


func _init(view: BenchView) -> void:
	_view = view


func _ready() -> void:
	_lay("ToolRoll", ROLL)
	for tool: int in _view.tools:
		var row: Array = TOOLS[tool]
		var model: String = row[0]
		var place: Vector3 = row[1]
		var size: float = row[2]
		var turn: Vector3 = row[3]
		var piece: MeshInstance3D = _lay(model, ROLL + place)
		piece.rotation = turn
		piece.scale = Vector3.ONE * size
		_tools[tool] = piece
		var middle: Vector3 = Vector3(ROLL.x + place.x, ROLL.y + place.y, ROLL.z)
		var is_mould: bool = Catalogue.MOULDS.has(tool) or tool == Catalogue.Tool.SHELL
		if is_mould:
			middle.z += place.z
		var item: ShelfItem = ShelfItem.new(
			middle,
			0.03 if is_mould else 0.046,
			piece,
			_name_tool.bind(tool),
			_view.choose_tool.bind(tool)
		)
		items.append(item)
	_lay("Gauge", GAUGE)
	for layer: int in LAYERS:
		var part: String = LAYERS[layer][0]
		var down: float = LAYERS[layer][1]
		_layers[layer] = _lay(part, GAUGE)
		var spot: Vector3 = GAUGE + Vector3(0.0, 0.0, down)
		items.append(
			ShelfItem.new(
				spot, 0.05, _layers[layer], _name_layer.bind(layer), _view.choose_layer.bind(layer)
			)
		)
	_add_wheel()


func refresh() -> void:
	for tool: int in _tools:
		# What the hand holds is not on the roll.
		_tools[tool].visible = tool != _view.tool
	var worked: int = BenchGeometry.layer_for(_view.tool, _view.layer)
	for layer: int in _layers:
		_layers[layer].material_overlay = (Materials.named("chosen") if layer == worked else null)
	for index: int in _beads.size():
		_beads[index].visible = index < _view.folds
		var angle: float = TAU * float(index) / float(_view.folds) - PI * 0.5
		_beads[index].position = Vector3(cos(angle) * BEADS, 0.014, sin(angle) * BEADS)
	_times.text = "%dx" % _view.folds


func place_of(tool: Catalogue.Tool) -> Vector3:
	var index: int = _view.tools.find(tool)
	return items[index].at


func place_of_layer(layer: BenchGeometry.Layer) -> Vector3:
	return items[_view.tools.size() + layer].at


func _add_wheel() -> void:
	var wheel: MeshInstance3D = _lay("Wheel", WHEEL)
	for index: int in BenchState.ALL_FOLDS.size():
		var bead: MeshInstance3D = _view.workshop.copy_of("Star")
		bead.set_surface_override_material(0, Materials.named("chosen_bead"))
		bead.scale = Vector3.ONE * 0.0062
		wheel.add_child(bead)
		_beads.append(bead)
	_times.pixel_size = 0.0005
	_times.font_size = 44
	_times.outline_size = 10
	_times.outline_modulate = Palette.NIGHT_DEEP
	_times.position = Vector3(0.0, 0.016, 0.0)
	_times.rotation.x = -PI * 0.38
	wheel.add_child(_times)
	var item: ShelfItem = ShelfItem.new(WHEEL, 0.055, wheel, _name_wheel, _view.turn_folds.bind(1))
	item.back = _view.turn_folds.bind(-1)
	items.append(item)


func _lay(part: String, at: Vector3) -> MeshInstance3D:
	var piece: MeshInstance3D = _view.workshop.copy_of(part)
	piece.position = at
	add_child(piece)
	return piece


func _name_tool(tool: int) -> String:
	return tr(Catalogue.TOOL_KEYS[tool])


func _name_layer(layer: int) -> String:
	return "%s: %s" % [tr("BENCH_LAYER"), tr(BenchGeometry.LAYER_KEYS[layer])]


func _name_wheel() -> String:
	return "%s: %dx" % [tr("BENCH_FOLDS"), _view.folds]
