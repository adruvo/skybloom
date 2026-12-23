extends GdUnitTestSuite
## The telephone on the bench rings for what a wish needs and the bench has not got, and for
## nothing else.


func _peony(colour: StarColours.Id) -> int:
	return StarKind.pack(StarFamilies.Id.PEONY, colour, StarKind.SAME)


func _wants(asked: Array[WishTrait]) -> Wish:
	return Wish.new("ANY", "MARTA", asked, 0)


func test_a_colour_nobody_has_is_fetched_from_the_store() -> void:
	var stock: Stock = Stock.new()
	stock.add_stars(_peony(StarColours.Id.AMBER), Catalogue.BAG)
	var wish: Wish = _wants([WishTrait.in_colours([StarColours.Id.GREEN], 0.35)])
	var on_sale: Array[int] = [_peony(StarColours.Id.RED), _peony(StarColours.Id.GREEN)]
	assert_array(Errand.wanted(wish, stock, on_sale)).is_equal([_peony(StarColours.Id.GREEN)])
	stock.add_stars(_peony(StarColours.Id.GREEN), Errand.ENOUGH - 1)
	assert_array(Errand.wanted(wish, stock, on_sale)).has_size(1)
	stock.add_stars(_peony(StarColours.Id.GREEN), 1)
	assert_array(Errand.wanted(wish, stock, on_sale)).is_empty()


func test_a_loud_wish_asks_for_something_that_cracks() -> void:
	var stock: Stock = Stock.new()
	stock.add_stars(_peony(StarColours.Id.AMBER), Catalogue.BAG)
	var crackle: int = StarKind.pack(StarFamilies.Id.CRACKLE, StarColours.Id.LEMON, StarKind.SAME)
	var on_sale: Array[int] = [_peony(StarColours.Id.RED), crackle]
	var loud: Wish = _wants([WishTrait.ranged(WishTrait.Kind.LOUDNESS, Errand.LOUD)])
	assert_array(Errand.wanted(loud, stock, on_sale)).is_equal([crackle])
	stock.add_stars(crackle, Catalogue.BAG)
	assert_array(Errand.wanted(loud, stock, on_sale)).is_empty()


func test_a_customer_who_brings_all_there_is_sends_nobody_out() -> void:
	var tins: int = 0
	for id: String in Wishes.ids():
		var wish: Wish = Wishes.find(id)
		if wish.tin != null:
			tins += 1
			var everything: Array[int] = Catalogue.kinds(Calendar.size())
			assert_array(Errand.wanted(wish, Stock.new(), everything)).is_empty()
	assert_int(tins).is_greater(2)
