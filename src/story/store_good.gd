class_name StoreGood
extends Button
## One thing on the shelf of the store. The jar itself is part of the place; this is the
## part that can be pointed at, focused and taken.

const PAD: float = 10.0

var _campaign: Campaign
var _id: int
var _is_casing: bool


func _init(campaign: Campaign, id: int, is_casing: bool) -> void:
	_campaign = campaign
	_id = id
	_is_casing = is_casing
	var clear: StyleBoxEmpty = StyleBoxEmpty.new()
	for state: String in ["normal", "hover", "pressed", "disabled"]:
		add_theme_stylebox_override(state, clear)


func sells(id: int, is_casing: bool) -> bool:
	return id == _id and is_casing == _is_casing


func price() -> int:
	return _campaign.price_of_casing(_id) if _is_casing else _campaign.price_of_stars(_id)


func owned() -> int:
	if _is_casing:
		return _campaign.stock.casing_count(_id)
	return _campaign.stock.star_count(_id)


func buy() -> bool:
	return _campaign.buy_casing(_id) if _is_casing else _campaign.buy_stars(_id)


## Lies over the thing on the screen, wherever the camera is.
func cover(thing: Node3D, camera: Camera3D) -> void:
	var from: Vector3 = thing.global_position
	var high: float = 0.27
	var wide: float = 0.17
	if _is_casing:
		high = Furnishing.CASING[_id] * 2.0
		wide = high
		from.y -= high * 0.5
	var low: Vector2 = camera.unproject_position(from)
	var top: Vector2 = camera.unproject_position(from + Vector3(0.0, high, 0.0))
	var side: float = absf(low.y - top.y) * wide / high
	size = Vector2(side + PAD, absf(low.y - top.y) + PAD)
	position = Vector2(top.x - size.x * 0.5, top.y - PAD * 0.5)


## What the card says: picture, name, what it does.
func describe(card: VBoxContainer) -> void:
	var row: HBoxContainer = Ui.row(18)
	var words: VBoxContainer = Ui.column(2)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if _is_casing:
		words.add_child(Ui.label(Casings.name_key(_id), &"InkNameLabel", true))
		var holds: String = tr("SHOP_CASING_HOLDS") % Casings.capacity(_id)
		words.add_child(Ui.plain(holds, &"InkLabel", true))
	else:
		row.add_child(StarIcon.new(_id, 72.0))
		words.add_child(Ui.plain(Ui.star_name(_id), &"InkNameLabel", true))
		var family: String = StarFamilies.name_key(StarKind.family(_id))
		words.add_child(Ui.label(family + "_TEXT", &"InkLabel", true))
	row.add_child(words)
	card.add_child(row)
	card.add_child(Ui.plain(tr("SHOP_HAVE") % owned(), &"InkDimLabel"))
	var can_pay: bool = _campaign.money >= price()
	var says: String = tr("SHOP_BUY") % price()
	if not can_pay:
		says += "  -  " + tr("SHOP_TOO_DEAR")
	card.add_child(Ui.plain(says, &"InkNameLabel" if can_pay else &"InkDimLabel"))
