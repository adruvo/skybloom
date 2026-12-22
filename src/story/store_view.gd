class_name StoreView
extends Control
## Shopping: look along the shelves, take what you need. Keys and stick go from jar to jar
## and the camera follows; the mouse points, and the wheel or the arrows walk along.

signal left

## Columns the mouse walks with one turn of the wheel.
const STRIDE: float = 0.5
const CARD_WIDE: float = 560.0
const WISH_WIDE: float = 460.0
const WISH_TEXT: int = 24
## How far the eye may stand from the ends of the shelf.
const ENDS: Vector2 = Vector2(0.72, StorePlan.WIDE - 0.85)

var _campaign: Campaign
var _plan: StorePlan
var _world: World
var _leave: Button
var _money: Label = Ui.plain("", &"AccentLabel")
var _card: VBoxContainer = Ui.column(12)
var _goods: Array[StoreGood] = []
var _chosen: StoreGood
var _along: float = 0.0
var _return: Button


func _init(world: World, campaign: Campaign, leave_text: String) -> void:
	_world = world
	_campaign = campaign
	mouse_filter = Control.MOUSE_FILTER_PASS
	_leave = Ui.button(leave_text, left.emit, &"PrimaryButton")
	_campaign.receipt.clear()


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_plan = StorePlan.new(Catalogue.kinds(_campaign.evening))
	for kind: int in _plan.kinds:
		_add_good(StoreGood.new(_campaign, kind, Till.Shelf.STARS))
	for casing: int in Catalogue.casings(_campaign.evening):
		_add_good(StoreGood.new(_campaign, casing, Till.Shelf.CASINGS))
	for good: int in Goods.on_sale(_campaign.evening, _campaign.goods):
		_add_good(StoreGood.new(_campaign, good, Till.Shelf.GOODS))
	# A new one is marked by its sign, so the store does not have to know the calendar.
	var prices: PackedInt32Array = PackedInt32Array()
	for good: StoreGood in _goods:
		prices.append(good.price() * (-1 if good.is_new() else 1))
	_world.store.stock_up(_plan, _goods.slice(_plan.kinds.size()), prices)
	var head: VBoxContainer = Ui.column(4)
	head.add_child(_money)
	head.add_child(Ui.label(GoodName.title_key(_campaign.reputation), &"DimLabel"))
	Ui.place(self, Ui.panel(&"HudPanel", head), Ui.START, Ui.START, 30)
	if _campaign.phase == Campaign.Phase.BENCH:
		_add_wish()
	var foot: VBoxContainer = Ui.column(18)
	_card.custom_minimum_size = Vector2(CARD_WIDE, 0.0)
	foot.add_child(Ui.panel(&"SlipPanel", _card))
	_return = Ui.button("SHOP_RETURN", _on_returned, &"SmallButton")
	_return.focus_mode = Control.FOCUS_NONE
	_leave.custom_minimum_size = Vector2(0.0, 74.0)
	var doors: HBoxContainer = Ui.row(14)
	doors.alignment = BoxContainer.ALIGNMENT_END
	doors.add_child(_return)
	doors.add_child(_leave)
	foot.add_child(doors)
	Ui.place(self, foot, Ui.END, Ui.END, 30)
	var arrows: HBoxContainer = Ui.row(10)
	for way: int in [-1, 1]:
		var arrow: Button = Ui.button("<" if way < 0 else ">", _walk.bind(way), &"SmallButton")
		arrow.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		arrow.focus_mode = Control.FOCUS_NONE
		arrow.custom_minimum_size = Vector2(76.0, 60.0)
		arrows.add_child(arrow)
	var hints: HintBar = HintBar.new()
	hints.set_hints([&"ui_accept", &"erase"], ["HINT_TAKE", "HINT_RETURN"])
	arrows.add_child(hints)
	Ui.place(self, arrows, Ui.START, Ui.END, 30)
	_link(_plan.kinds.size())
	_show_money()
	var first: int = _first_new()
	_look_at(StorePlan.jar_at(_plan.cells[first]).x, true)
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


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"erase") and _return.visible:
		get_viewport().set_input_as_handled()
		_on_returned()


## What the bag is for, so that nobody has to walk back to read it.
func _add_wish() -> void:
	var wish: Wish = _campaign.wish()
	var words: VBoxContainer = Ui.column(2)
	words.add_child(Ui.label(VisitStage.person_key(wish.person), &"InkDimLabel"))
	var ask: Label = Ui.label(wish.text_key("ASK"), &"InkHandLabel", true)
	ask.custom_minimum_size = Vector2(WISH_WIDE, 0.0)
	ask.add_theme_font_size_override("font_size", WISH_TEXT)
	words.add_child(ask)
	Ui.place(self, Ui.panel(&"SlipPanel", words), Ui.END, Ui.START, 30)


## The good that sells a kind of star, a casing or a comfort, or null.
func good_of(id: int, shelf: Till.Shelf) -> StoreGood:
	for good: StoreGood in _goods:
		if good.sells(id, shelf):
			return good
	return null


func _add_good(good: StoreGood) -> void:
	var index: int = _goods.size()
	good.mouse_filter = Control.MOUSE_FILTER_PASS
	good.focus_entered.connect(_on_focused.bind(index))
	good.mouse_entered.connect(_on_pointed.bind(index))
	good.pressed.connect(_on_taken.bind(index))
	add_child(good)
	_goods.append(good)


## Up and down inside a column, left and right along the shelf, down again to the door.
func _link(jars: int) -> void:
	var low: int = _goods.size() - jars
	for index: int in _goods.size():
		var steps: Array[int] = []
		if index >= jars:
			steps = [maxi(index - 1, jars), mini(index + 1, _goods.size() - 1)]
			steps.append_array([_plan.above(index - jars), -1])
		else:
			steps = [_plan.beside(index, -1), _plan.beside(index, 1)]
			var up: int = _plan.over(index, -1)
			var down: int = _plan.over(index, 1)
			steps.append(index if up == -1 else up)
			steps.append(jars + _plan.below(index, low) if down == -1 else down)
		var sides: Array[Side] = [SIDE_LEFT, SIDE_RIGHT, SIDE_TOP, SIDE_BOTTOM]
		for way: int in sides.size():
			var other: Control = _leave if steps[way] == -1 else _goods[steps[way]]
			_goods[index].set_focus_neighbor(sides[way], _goods[index].get_path_to(other))


func _first_new() -> int:
	for index: int in _plan.kinds.size():
		if _goods[index].is_new():
			return index
	return 0


func _on_focused(index: int) -> void:
	_choose(index)
	if not _goods[index].is_hovered():
		_look_at(_world.store.good(index).position.x)


## The mark goes where the mouse is, so the card and the mark never speak of two jars.
func _on_pointed(index: int) -> void:
	_goods[index].grab_focus()


func _choose(index: int) -> void:
	_chosen = _goods[index]
	_world.store.choose(index)
	_show_card()


func _show_card() -> void:
	Ui.clear(_card)
	_chosen.describe(_card)
	_return.visible = _chosen.can_give_back()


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


func _on_returned() -> void:
	var index: int = _goods.find(_chosen)
	if not _chosen.give_back():
		return
	Audio.play_sfx(&"coins", 0.05)
	_world.store.put_back(index)
	_choose(index)
	_show_money()


func _show_money() -> void:
	_money.text = tr("STATUS_MONEY") % [_campaign.money, _campaign.reputation]
