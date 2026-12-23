class_name StoreGood
extends Button
## One thing on the shelf of the store. The jar itself is part of the place; this is the
## part that can be pointed at, focused and taken.

const PAD: float = 10.0

var _campaign: Campaign
var _id: int
var _shelf: Till.Shelf


func _init(campaign: Campaign, id: int, shelf: Till.Shelf) -> void:
	_campaign = campaign
	_id = id
	_shelf = shelf
	var clear: StyleBoxEmpty = StyleBoxEmpty.new()
	for state: String in ["normal", "hover", "pressed", "disabled"]:
		add_theme_stylebox_override(state, clear)


func sells(id: int, shelf: Till.Shelf) -> bool:
	return id == _id and shelf == _shelf


func id() -> int:
	return _id


func is_casing() -> bool:
	return _shelf == Till.Shelf.CASINGS


## Whether the store did not have it yesterday.
func is_new() -> bool:
	var before: int = _campaign.evening - 1
	if before < 0:
		return false
	match _shelf:
		Till.Shelf.CASINGS:
			return not Catalogue.casings(before).has(_id)
		Till.Shelf.GOODS:
			return Goods.evening(_id) == before + 1
	return not Catalogue.kinds(before).has(_id)


func shelf() -> Till.Shelf:
	return _shelf


func price() -> int:
	return Till.price(_campaign, _shelf, _id)


func owned() -> int:
	match _shelf:
		Till.Shelf.CASINGS:
			return _campaign.stock.casing_count(_id)
		Till.Shelf.GOODS:
			return int(_campaign.goods.has(Goods.name_of(_id)))
	return _campaign.stock.star_count(_id)


func buy() -> bool:
	return Till.buy(_campaign, _shelf, _id)


func give_back() -> bool:
	return Till.give_back(_campaign, _shelf, _id)


func can_give_back() -> bool:
	return Till.can_give_back(_campaign, _shelf, _id) != null


## Whether there is another one behind it.
func is_sold_out() -> bool:
	return _shelf == Till.Shelf.GOODS and owned() > 0


## Lies over the thing on the screen, wherever the camera is.
func cover(thing: Node3D, camera: Camera3D) -> void:
	var from: Vector3 = thing.global_position
	var high: float = 0.27
	var wide: float = 0.17
	if _shelf == Till.Shelf.CASINGS:
		high = Furnishing.CASING[_id] * 2.0
		wide = high
		from.y -= high * 0.5
	elif _shelf == Till.Shelf.GOODS:
		var piece: MeshInstance3D = thing
		high = piece.get_aabb().size.y * piece.scale.y
		wide = piece.get_aabb().size.x * piece.scale.x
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
	if _shelf == Till.Shelf.GOODS:
		words.add_child(Ui.label(Goods.text_key(_id), &"InkNameLabel", true))
		words.add_child(Ui.label(Goods.text_key(_id) + "_TEXT", &"InkLabel", true))
	elif _shelf == Till.Shelf.CASINGS:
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
	if is_new():
		words.add_child(Ui.label("SHOP_NEW", &"InkDimLabel"))
	if is_sold_out():
		card.add_child(Ui.label("SHOP_YOURS", &"InkNameLabel"))
		return
	if _shelf != Till.Shelf.GOODS:
		var have: String = "SHOP_HAVE" if _shelf == Till.Shelf.STARS else "SHOP_HAVE_CASINGS"
		card.add_child(Ui.plain(tr(have) % owned(), &"InkDimLabel"))
	if not Till.is_trusted(_campaign, _shelf, _id):
		var wants: String = tr("SHOP_NAME_FIRST") % Goods.good_name(_id)
		card.add_child(Ui.plain(wants, &"InkDimLabel", true))
	var can_pay: bool = _campaign.money >= price()
	card.add_child(Ui.plain(_offer(), &"InkNameLabel" if can_pay else &"InkDimLabel", true))
	if not can_pay:
		card.add_child(Ui.label("SHOP_TOO_DEAR", &"InkDimLabel"))


## "120 stars for 28 crowns"
func _offer() -> String:
	if _shelf == Till.Shelf.STARS:
		return tr("SHOP_BAG") % [Catalogue.BAG, price()]
	return tr("SHOP_BUY") % price()
