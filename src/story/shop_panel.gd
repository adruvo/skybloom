class_name ShopPanel
extends PanelContainer
## The price list of the harbour store: stars by the bag, casings by the piece.

signal left

var _campaign: Campaign
var _leave_text: String
var _money: Label = Ui.plain("", &"AccentLabel")
var _rows: Array[ShopRow] = []


func _init(campaign: Campaign, leave_text: String) -> void:
	_campaign = campaign
	_leave_text = leave_text


func _ready() -> void:
	var goods: VBoxContainer = Ui.column(10)
	for kind: int in Catalogue.kinds(_campaign.evening):
		_add_row(goods, ShopRow.stars(_campaign, kind))
	for casing: int in Catalogue.casings(_campaign.evening):
		_add_row(goods, ShopRow.casing(_campaign, casing))
	var list: ScrollContainer = Ui.scroll(goods)
	list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var column: VBoxContainer = Ui.column(16)
	column.custom_minimum_size = Vector2(940.0, 0.0)
	column.add_child(Ui.label("SHOP_TITLE", &"HeaderLabel"))
	column.add_child(_money)
	column.add_child(Ui.label("SHOP_TEXT", &"DimLabel", true))
	column.add_child(list)
	var leave: Button = Ui.button(_leave_text, left.emit, &"PrimaryButton")
	leave.custom_minimum_size = Vector2(0.0, 78.0)
	column.add_child(leave)
	add_child(column)
	set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE, Control.PRESET_MODE_MINSIZE, 44)
	_show_money()
	UiOverlay.focus(leave)


## The row that sells a kind of star or a casing, or null.
func row_of(id: int, is_casing: bool) -> ShopRow:
	for row: ShopRow in _rows:
		if row.sells(id, is_casing):
			return row
	return null


func _add_row(parent: Control, row: ShopRow) -> void:
	row.bought.connect(_on_bought)
	parent.add_child(row)
	_rows.append(row)


func _on_bought() -> void:
	Audio.play_sfx(&"coins", 0.05)
	_show_money()
	for row: ShopRow in _rows:
		row.refresh()


func _show_money() -> void:
	_money.text = tr("STATUS_MONEY") % [_campaign.money, _campaign.reputation]
