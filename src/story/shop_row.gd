class_name ShopRow
extends PanelContainer
## One thing on the price list.

signal bought

var _campaign: Campaign
var _id: int
var _is_casing: bool
var _have: Label = Ui.plain("", &"DimLabel")
var _buy: Button


func _init(campaign: Campaign, id: int, is_casing: bool) -> void:
	_campaign = campaign
	_id = id
	_is_casing = is_casing
	theme_type_variation = &"RowPanel"
	_buy = Ui.button("", _on_buy, &"SmallButton")
	_buy.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_buy.custom_minimum_size = Vector2(170.0, 0.0)


static func stars(campaign: Campaign, kind: int) -> ShopRow:
	return ShopRow.new(campaign, kind, false)


static func casing(campaign: Campaign, id: int) -> ShopRow:
	return ShopRow.new(campaign, id, true)


func sells(id: int, is_casing: bool) -> bool:
	return id == _id and is_casing == _is_casing


func buy_button() -> Button:
	return _buy


func _ready() -> void:
	var row: HBoxContainer = Ui.row(18)
	add_child(row)
	var words: VBoxContainer = Ui.column(0)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if _is_casing:
		words.add_child(Ui.label(Casings.name_key(_id)))
		words.add_child(Ui.plain(tr("SHOP_CASING_HOLDS") % Casings.capacity(_id), &"DimLabel"))
	else:
		row.add_child(StarIcon.new(_id, 54.0))
		words.add_child(Ui.plain(Ui.star_name(_id)))
		var family: String = StarFamilies.name_key(StarKind.family(_id))
		words.add_child(Ui.label(family + "_TEXT", &"DimLabel"))
	row.add_child(words)
	row.add_child(_have)
	row.add_child(_buy)
	refresh()


func refresh() -> void:
	var price: int = Casings.price(_id) if _is_casing else Catalogue.bag_price(_id)
	var count: int = _campaign.stock.star_count(_id)
	if _is_casing:
		count = _campaign.stock.casing_count(_id)
	_have.text = tr("SHOP_HAVE") % count
	_buy.text = tr("SHOP_BUY") % price
	_buy.disabled = _campaign.money < price


func _on_buy() -> void:
	var done: bool = false
	if _is_casing:
		done = _campaign.buy_casing(_id)
	else:
		done = _campaign.buy_stars(_id)
	if done:
		bought.emit()
	else:
		Audio.play_ui(&"ui_error")
