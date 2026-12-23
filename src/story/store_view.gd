class_name StoreView
extends Control
## Shopping: look along the shelves, take what you need. Keys and stick go from jar to jar
## and the camera follows; the mouse points, and the wheel or the arrows walk along.

signal left

## Columns the mouse walks with one turn of the wheel.
const STRIDE: float = 0.5
## Everything to read stands in one column on the right, so no card lies on a jar somebody wants.
const CARD_WIDE: float = 500.0
const WISH_TEXT: int = 24
const MARGIN: int = 30
## Metres of shelf that the camera sees from side to side, and the part that Rasmus covers.
const SEEN: float = 4.05
const BOY: float = 0.21
## The eye never stands further left than this.
const START: float = 0.72
## Seconds after the door opens in which a key that was still being pressed buys nothing.
const AT_THE_DOOR: float = 0.9
const JUMPS: Dictionary[Till.Shelf, String] = {
	Till.Shelf.STARS: "SHOP_STARS",
	Till.Shelf.CASINGS: "SHOP_CASINGS",
	Till.Shelf.GOODS: "SHOP_GOODS",
}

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
var _column: VBoxContainer = Ui.column(16)
var _open_for: float = 0.0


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
	_add_column()
	_add_ways()
	_link(_plan.kinds.size())
	_show_money()
	var first: int = _first()
	# The column knows its width only when it has been laid out once.
	await get_tree().process_frame
	_look_at(_place_of(first), true)
	UiOverlay.focus(_goods[first])


func _process(delta: float) -> void:
	_open_for += delta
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
	if event.is_action_pressed(&"tool_next"):
		get_viewport().set_input_as_handled()
		_jump(_next_shelf())
	elif event.is_action_pressed(&"erase") and _return.visible:
		get_viewport().set_input_as_handled()
		_on_returned()


## Money, the wish, what lies under the hand and the door, from top to bottom.
func _add_column() -> void:
	_column.custom_minimum_size = Vector2(CARD_WIDE, 0.0)
	var head: VBoxContainer = Ui.column(4)
	head.add_child(_money)
	head.add_child(Ui.label(GoodName.title_key(_campaign.reputation), &"DimLabel", true))
	_column.add_child(Ui.panel(&"HudPanel", head))
	if _campaign.phase == Campaign.Phase.BENCH:
		_add_wish()
	var gap: Control = Control.new()
	gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_column.add_child(gap)
	_column.add_child(Ui.panel(&"SlipPanel", _card))
	_return = Ui.button("SHOP_RETURN", _on_returned, &"SmallButton")
	_return.focus_mode = Control.FOCUS_NONE
	_leave.custom_minimum_size = Vector2(0.0, 74.0)
	var doors: HFlowContainer = HFlowContainer.new()
	doors.alignment = FlowContainer.ALIGNMENT_END
	doors.add_theme_constant_override("h_separation", 14)
	doors.add_theme_constant_override("v_separation", 10)
	doors.add_child(_return)
	doors.add_child(_leave)
	_column.add_child(doors)
	_column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Ui.place(self, _column, Ui.END, Ui.FILL, MARGIN)


## What the bag is for, so that nobody has to walk back to read it.
func _add_wish() -> void:
	var wish: Wish = _campaign.wish()
	var words: VBoxContainer = Ui.column(2)
	words.add_child(Ui.label(VisitStage.person_key(wish.person), &"InkDimLabel"))
	var ask: Label = Ui.label(wish.text_key("ASK"), &"InkHandLabel", true)
	ask.add_theme_font_size_override("font_size", WISH_TEXT)
	words.add_child(ask)
	_column.add_child(Ui.panel(&"SlipPanel", words))


## The wall is long: a step to either side, or straight to one kind of goods.
func _add_ways() -> void:
	var ways: HBoxContainer = Ui.row(10)
	for way: int in [-1, 1]:
		var arrow: Button = Ui.button("<" if way < 0 else ">", _walk.bind(way), &"SmallButton")
		arrow.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		arrow.focus_mode = Control.FOCUS_NONE
		arrow.custom_minimum_size = Vector2(76.0, 60.0)
		ways.add_child(arrow)
	for shelf: Till.Shelf in JUMPS:
		if _first_of(shelf) < 0:
			continue
		var jump: Button = Ui.button(JUMPS[shelf], _jump.bind(shelf), &"SmallButton")
		jump.focus_mode = Control.FOCUS_NONE
		ways.add_child(jump)
	var hints: HintBar = HintBar.new()
	hints.set_hints(
		[&"tool_next", &"ui_accept", &"erase"], ["HINT_SHELF", "HINT_TAKE", "HINT_RETURN"]
	)
	var foot: VBoxContainer = Ui.column(10)
	foot.add_child(Ui.panel(&"HudPanel", hints))
	foot.add_child(ways)
	Ui.place(self, foot, Ui.START, Ui.END, MARGIN)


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


## Where to look first: at what the wish needs and the bench does not have, at the sizes when a
## size is being chosen, and otherwise at what came in today.
func _first() -> int:
	if _campaign.phase == Campaign.Phase.BENCH:
		for kind: int in Errand.wanted(_campaign.wish(), _campaign.stock, _plan.kinds):
			return _plan.kinds.find(kind)
		if _campaign.bench.step == BenchState.Step.CASING:
			return _first_of(Till.Shelf.CASINGS)
	for index: int in _goods.size():
		if _goods[index].is_new():
			return index
	return 0


## Index of the first thing of a kind of goods, or -1.
func _first_of(shelf: Till.Shelf) -> int:
	for index: int in _goods.size():
		if _goods[index].shelf() == shelf:
			return index
	return -1


func _jump(shelf: Till.Shelf) -> void:
	var index: int = _first_of(shelf)
	_goods[index].grab_focus()
	_look_at(_place_of(index))


func _next_shelf() -> Till.Shelf:
	for step: int in range(1, JUMPS.size()):
		var shelf: Till.Shelf = ((_chosen.shelf() + step) % JUMPS.size()) as Till.Shelf
		if _first_of(shelf) >= 0:
			return shelf
	return _chosen.shelf()


## Where a thing stands along the wall.
func _place_of(index: int) -> float:
	return _world.store.good(index).position.x


func _on_focused(index: int) -> void:
	_choose(index)
	if not _goods[index].is_hovered():
		_look_at(_place_of(index))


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


## Brings a place of the shelf into the middle of what is free between Rasmus and the cards.
func _look_at(along: float, cut: bool = false) -> void:
	var free: float = 1.0 - (_column.size.x + float(MARGIN)) / size.x
	var aside: float = (BOY + free - 1.0) * 0.5 * SEEN
	_along = clampf(along, START + aside, StorePlan.WIDE - 0.3)
	_world.look_along_shelf(_along - aside, cut)


func _on_taken(index: int) -> void:
	if _open_for < AT_THE_DOOR and not _goods[index].is_hovered():
		return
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
