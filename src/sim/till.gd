class_name Till
extends RefCounted
## The counter of the store: what things cost this story, buying them, and giving back what was
## only just bought.

enum Shelf { STARS, CASINGS, GOODS }


## One thing that was paid for.
class Purchase:
	extends RefCounted
	var shelf: Shelf
	var id: int
	var price: int

	func _init(from: Shelf, what: int, paid: int) -> void:
		shelf = from
		id = what
		price = paid


static func price(story: Campaign, shelf: Shelf, id: int) -> int:
	var full: int = Catalogue.bag_price(id)
	if shelf == Shelf.CASINGS:
		full = Casings.price(id)
	elif shelf == Shelf.GOODS:
		full = Goods.price(id)
	return roundi(float(full) * (1.0 - story.helped_by(Keepsakes.Effect.CHEAPER)))


## Whether the store has it tonight.
static func is_sold(story: Campaign, shelf: Shelf, id: int) -> bool:
	match shelf:
		Shelf.CASINGS:
			return Catalogue.casings(story.evening).has(id)
		Shelf.GOODS:
			return Goods.on_sale(story.evening, story.goods).has(id)
	return Catalogue.kinds(story.evening).has(id)


## Some things are only sold to somebody the town speaks well of.
static func is_trusted(story: Campaign, shelf: Shelf, id: int) -> bool:
	return shelf != Shelf.GOODS or story.reputation >= Goods.good_name(id)


static func buy(story: Campaign, shelf: Shelf, id: int) -> bool:
	var paid: int = price(story, shelf, id)
	if paid <= 0 or story.money < paid:
		return false
	if not is_sold(story, shelf, id) or not is_trusted(story, shelf, id):
		return false
	story.money -= paid
	story.receipt.append(Purchase.new(shelf, id, paid))
	match shelf:
		Shelf.STARS:
			story.stock.add_stars(id, Catalogue.BAG)
		Shelf.CASINGS:
			story.stock.add_casings(id, 1)
		Shelf.GOODS:
			story.goods.append(Goods.name_of(id))
	return true


## The last purchase of this thing since the door opened, or null.
static func can_give_back(story: Campaign, shelf: Shelf, id: int) -> Purchase:
	for index: int in range(story.receipt.size() - 1, -1, -1):
		var bought: Purchase = story.receipt[index]
		if bought.shelf == shelf and bought.id == id:
			return bought
	return null


## Back on the shelf for the full price.
static func give_back(story: Campaign, shelf: Shelf, id: int) -> bool:
	var bought: Purchase = can_give_back(story, shelf, id)
	if bought == null:
		return false
	story.receipt.erase(bought)
	story.money += bought.price
	match shelf:
		Shelf.STARS:
			story.stock.add_stars(id, -Catalogue.BAG)
		Shelf.CASINGS:
			story.stock.add_casings(id, -1)
		Shelf.GOODS:
			story.goods.remove_at(story.goods.find(Goods.name_of(id)))
	return true


## Out of the door and back to the bench. sizes_before: how many kinds of casing there were to
## choose from. With a new one and an empty bowl the size is an open question again.
static func leave(story: Campaign, sizes_before: int) -> bool:
	var bench: BenchState = story.bench
	if bench.step != BenchState.Step.STARS or not bench.design.is_empty():
		return false
	if story.stock.casings_to_choose() <= sizes_before:
		return false
	return bench.go_to(BenchState.Step.CASING)
