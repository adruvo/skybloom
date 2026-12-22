class_name StoreView
extends Control
## Shopping: look along the shelves, take what you need. Keys and stick go from jar to jar
## and the camera follows; the mouse points, and the wheel or the arrows walk along.

signal left

## Columns the mouse walks with one turn of the wheel.
const STRIDE: float = 0.5
const CARD_WIDE: float = 560.0
## How far the eye may stand from the ends of the shelf.
const ENDS: Vector2 = Vector2(0.95, 3.75)

var _campaign: Campaign
var _world: World
var _leave: Button
var _money: Label = Ui.plain("", &"AccentLabel")
var _card: VBoxContainer = Ui.column(12)
var _goods: Array[StoreGood] = []
var _chosen: StoreGood
var _along: float = 0.0


func _init(world: World, campaign: Campaign, leave_text: String) -> void:
	_world = world
	_campaign = campaign
	mouse_filter = Control.MOUSE_FILTER_PASS
	_leave = Ui.button(leave_text, left.emit, &"PrimaryButton")


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var kinds: Array[int] = Catalogue.kinds(_campaign.evening)
	var casings: Array[int] = Catalogue.casings(_campaign.evening)
	var comforts: Array[int] = Comforts.on_sale(_campaign.evening, _campaign.comforts)
	_world.store.stock_up(kinds, casings, comforts, _campaign.evening)
	for kind: int in kinds:
		_add_good(StoreGood.new(_campaign, kind, StoreGood.Shelf.STARS))
	for casing: int in casings:
		_add_good(StoreGood.new(_campaign, casing, StoreGood.Shelf.CASINGS))
	for comfort: int in comforts:
		_add_good(StoreGood.new(_campaign, comfort, StoreGood.Shelf.COMFORTS))
	var head: VBoxContainer = Ui.column(4)
	head.add_child(Ui.label("SHOP_TITLE", &"HeaderLabel"))
	head.add_child(_money)
	Ui.place(self, Ui.panel(&"HudPanel", head), Ui.START, Ui.START, 30)
	var foot: VBoxContainer = Ui.column(18)
	_card.custom_minimum_size = Vector2(CARD_WIDE, 0.0)
	foot.add_child(Ui.panel(&"SlipPanel", _card))
	_leave.size_flags_horizontal = Control.SIZE_SHRINK_END
	_leave.custom_minimum_size = Vector2(0.0, 74.0)
	foot.add_child(_leave)
	Ui.place(self, foot, Ui.END, Ui.END, 30)
	var arrows: HBoxContainer = Ui.row(10)
	for way: int in [-1, 1]:
		var arrow: Button = Ui.button("<" if way < 0 else ">", _walk.bind(way), &"SmallButton")
		arrow.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		arrow.focus_mode = Control.FOCUS_NONE
		arrow.custom_minimum_size = Vector2(76.0, 60.0)
		arrows.add_child(arrow)
	var hints: HintBar = HintBar.new()
	hints.set_hints([&"ui_accept"], ["HINT_TAKE"])
	arrows.add_child(hints)
	Ui.place(self, arrows, Ui.START, Ui.END, 30)
	_link(kinds.size())
	_show_money()
	var first: int = _first_new(kinds)
	_look_at(Store.place_of(first, false).x, true)
	UiOverlay.focus(_goods[first])


func _process(_delta: float) -> void:
	var camera: Camera3D = _world.rig.camera
	for index: int in _goods.size():
		_goods[index].cover(_world.store.good(index), camera)


func _gui_input(event: InputEvent) -> void:
	var button: InputEventMouseButton = event as InputEventMouseButton
	if button == null or not button.pressed:
		return
	if button.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_LEFT]:
		_walk(-1)
	elif button.button_index in [MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_RIGHT]:
		_walk(1)


## The good that sells a kind of star, a casing or a comfort, or null.
func good_of(id: int, shelf: StoreGood.Shelf) -> StoreGood:
	for good: StoreGood in _goods:
		if good.sells(id, shelf):
			return good
	return null


func _add_good(good: StoreGood) -> void:
	var index: int = _goods.size()
	good.mouse_filter = Control.MOUSE_FILTER_PASS
	good.focus_entered.connect(_on_focused.bind(index))
	good.mouse_entered.connect(_choose.bind(index))
	good.pressed.connect(_on_taken.bind(index))
	add_child(good)
	_goods.append(good)


## Up and down inside a column, left and right along the shelf, down again to the door.
func _link(jars: int) -> void:
	var low: int = _goods.size() - jars
	for index: int in _goods.size():
		var good: StoreGood = _goods[index]
		var steps: Array[int] = [index - Store.ROWS, index + Store.ROWS, index - 1, index + 1]
		if index >= jars:
			var lowest: Array = range(Store.ROWS - 1, jars, Store.ROWS)
			var above: int = lowest[_nearest(index - jars, true, lowest, false)]
			steps = [maxi(index - 1, jars), mini(index + 1, _goods.size() - 1), above, -1]
		else:
			steps[1] = mini(steps[1], jars - 1)
			if index % Store.ROWS == 0:
				steps[2] = index
			if index % Store.ROWS == Store.ROWS - 1 or index == jars - 1:
				steps[3] = jars + _nearest(index, false, range(low), true)
		var sides: Array[Side] = [SIDE_LEFT, SIDE_RIGHT, SIDE_TOP, SIDE_BOTTOM]
		for way: int in sides.size():
			var other: Control = _leave if steps[way] == -1 else _goods[maxi(steps[way], 0)]
			good.set_focus_neighbor(sides[way], good.get_path_to(other))


## Which of the others stands most directly above or below a good: its place in the list.
static func _nearest(index: int, is_low: bool, others: Array, are_low: bool) -> int:
	var along: float = Store.place_of(index, is_low).x
	var best: int = 0
	for place: int in others.size():
		var other: int = others[place]
		var known: int = others[best]
		var off: float = absf(Store.place_of(other, are_low).x - along)
		if off < absf(Store.place_of(known, are_low).x - along):
			best = place
	return best


func _first_new(kinds: Array[int]) -> int:
	if _campaign.evening == 0:
		return 0
	var before: Array[int] = Catalogue.kinds(_campaign.evening - 1)
	for index: int in kinds.size():
		if not before.has(kinds[index]):
			return index
	return 0


func _on_focused(index: int) -> void:
	_choose(index)
	_look_at(_world.store.good(index).position.x)


func _choose(index: int) -> void:
	_chosen = _goods[index]
	_world.store.choose(index)
	_show_card()


func _show_card() -> void:
	Ui.clear(_card)
	_chosen.describe(_card)


func _walk(way: int) -> void:
	_look_at(_along + float(way) * STRIDE)


func _look_at(along: float, cut: bool = false) -> void:
	_along = clampf(along, ENDS.x, ENDS.y)
	_world.look_along_shelf(_along, cut)


func _on_taken(index: int) -> void:
	if not _goods[index].buy():
		Audio.play_ui(&"ui_error")
		return
	Audio.play_sfx(&"coins", 0.05)
	_world.store.take(index)
	if _goods[index].is_sold_out():
		_world.store.sell_out(index)
	_choose(index)
	_show_money()


func _show_money() -> void:
	_money.text = tr("STATUS_MONEY") % [_campaign.money, _campaign.reputation]
