class_name StoreGood
extends Button
## One thing on the shelf of the store. The jar itself is part of the place; this is the
## part that can be pointed at, focused and taken.

enum Shelf { STARS, CASINGS, COMFORTS }

const PAD: float = 10.0

var _campaign: Campaign
var _id: int
var _shelf: Shelf


func _init(campaign: Campaign, id: int, shelf: Shelf) -> void:
	_campaign = campaign
	_id = id
	_shelf = shelf
	var clear: StyleBoxEmpty = StyleBoxEmpty.new()
	for state: String in ["normal", "hover", "pressed", "disabled"]:
		add_theme_stylebox_override(state, clear)


func sells(id: int, shelf: Shelf) -> bool:
	return id == _id and shelf == _shelf


func price() -> int:
	match _shelf:
		Shelf.CASINGS:
			return _campaign.price_of_casing(_id)
		Shelf.COMFORTS:
			return _campaign.price_of_comfort(_id)
	return _campaign.price_of_stars(_id)


func owned() -> int:
	match _shelf:
		Shelf.CASINGS:
			return _campaign.stock.casing_count(_id)
		Shelf.COMFORTS:
			return int(_campaign.comforts.has(Comforts.name_of(_id)))
	return _campaign.stock.star_count(_id)


func buy() -> bool:
	match _shelf:
		Shelf.CASINGS:
			return _campaign.buy_casing(_id)
		Shelf.COMFORTS:
			return _campaign.buy_comfort(_id)
	return _campaign.buy_stars(_id)


## Whether there is another one behind it.
func is_sold_out() -> bool:
	return _shelf == Shelf.COMFORTS and owned() > 0


## Lies over the thing on the screen, wherever the camera is.
func cover(thing: Node3D, camera: Camera3D) -> void:
	var from: Vector3 = thing.global_position
	var high: float = 0.27
	var wide: float = 0.17
	if _shelf == Shelf.CASINGS:
		high = Furnishing.CASING[_id] * 2.0
		wide = high
		from.y -= high * 0.5
	elif _shelf == Shelf.COMFORTS:
		var piece: MeshInstance3D = thing
		high = piece.get_aabb().size.y
		wide = piece.get_aabb().size.x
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
	if _shelf == Shelf.COMFORTS:
		words.add_child(Ui.label(Comforts.text_key(_id), &"InkNameLabel", true))
		words.add_child(Ui.label(Comforts.text_key(_id) + "_TEXT", &"InkLabel", true))
	elif _shelf == Shelf.CASINGS:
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
	if is_sold_out():
		card.add_child(Ui.label("SHOP_YOURS", &"InkNameLabel"))
		return
	if _shelf != Shelf.COMFORTS:
		card.add_child(Ui.plain(tr("SHOP_HAVE") % owned(), &"InkDimLabel"))
	var can_pay: bool = _campaign.money >= price()
	var says: String = tr("SHOP_BUY") % price()
	if not can_pay:
		says += "  -  " + tr("SHOP_TOO_DEAR")
	card.add_child(Ui.plain(says, &"InkNameLabel" if can_pay else &"InkDimLabel"))
