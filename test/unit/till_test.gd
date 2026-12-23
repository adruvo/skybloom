extends GdUnitTestSuite
## The counter of the store, what it has, and what a good name opens.


func _rich(evening: int, good_name: int) -> Campaign:
	var story: Campaign = Campaign.new()
	story.evening = evening
	story.money = 5000
	story.reputation = good_name
	return story


func test_a_good_name_opens_what_money_cannot() -> void:
	var last: int = Calendar.size() - 1
	var stranger: Campaign = _rich(last, 0)
	assert_bool(Till.is_sold(stranger, Till.Shelf.GOODS, Goods.Id.SCALE)).is_true()
	assert_bool(Till.is_trusted(stranger, Till.Shelf.GOODS, Goods.Id.SCALE)).is_false()
	assert_bool(Till.buy(stranger, Till.Shelf.GOODS, Goods.Id.SCALE)).is_false()
	var friend: Campaign = _rich(last, Goods.good_name(Goods.Id.SCALE))
	assert_bool(Till.buy(friend, Till.Shelf.GOODS, Goods.Id.SCALE)).is_true()
	assert_bool(friend.has(Goods.Id.SCALE)).is_true()


func test_what_was_only_just_bought_can_be_given_back() -> void:
	var story: Campaign = _rich(20, 0)
	var red: int = Shells.kind(StarFamilies.Id.PEONY, StarColours.Id.RED)
	var before: String = JSON.stringify(story.to_dict())
	assert_bool(Till.give_back(story, Till.Shelf.STARS, red)).is_false()
	assert_bool(Till.buy(story, Till.Shelf.STARS, red)).is_true()
	assert_bool(Till.buy(story, Till.Shelf.CASINGS, Casings.Id.EIGHT)).is_true()
	assert_bool(Till.buy(story, Till.Shelf.GOODS, Goods.Id.RUG)).is_true()
	assert_bool(Till.give_back(story, Till.Shelf.GOODS, Goods.Id.RUG)).is_true()
	assert_bool(Till.give_back(story, Till.Shelf.STARS, red)).is_true()
	assert_bool(Till.give_back(story, Till.Shelf.CASINGS, Casings.Id.EIGHT)).is_true()
	assert_str(JSON.stringify(story.to_dict())).is_equal(before)
	assert_object(Till.can_give_back(story, Till.Shelf.STARS, red)).is_null()


func test_every_step_of_a_good_name_has_its_own_words() -> void:
	var said: PackedStringArray = PackedStringArray()
	for step: int in GoodName.STEPS.size():
		assert_int(GoodName.step_of(GoodName.STEPS[step])).is_equal(step)
		if step > 0:
			assert_int(GoodName.step_of(GoodName.STEPS[step] - 1)).is_equal(step - 1)
		var key: String = GoodName.title_key(GoodName.STEPS[step])
		assert_str(tr(key)).is_not_equal(key)
		assert_array(Array(said)).not_contains([tr(key)])
		said.append(tr(key))


## The best name there is comes from 78 people who were moved. Half of that has to be enough
## for everything, or a kind player who is not perfect never sees the carousel.
func test_everything_in_the_store_is_within_reach_of_a_good_player() -> void:
	var most: int = 0
	for id: int in Goods.TABLE.size():
		most = maxi(most, Goods.good_name(id))
		var key: String = Goods.text_key(id)
		assert_str(tr(key)).is_not_equal(key)
		assert_str(tr(key + "_TEXT")).is_not_equal(key + "_TEXT")
	assert_float(float(most)).is_less(float(Wishes.ids().size()) * Verdict.MOST_REPUTATION * 0.5)


## The bench opens with the largest casing there is, so a used one must not stay behind as a zero.
func test_a_used_casing_leaves_the_shelf() -> void:
	var stock: Stock = Stock.new()
	stock.refill()
	stock.add_casings(Casings.Id.FOUR, 1)
	var design: ShellDesign = ShellDesign.new()
	design.casing = Casings.Id.FOUR
	stock.take(design)
	assert_int(stock.largest_casing()).is_equal(Casings.Id.THREE)
	assert_bool(stock.casings.has(Casings.Id.FOUR)).is_false()


func test_a_new_size_from_the_store_asks_once_and_only_over_an_empty_bowl() -> void:
	var story: Campaign = _rich(20, 0)
	story.bench.open()
	assert_int(story.bench.step).is_equal(BenchState.Step.STARS)
	assert_bool(Till.leave(story, 1)).is_false()
	Till.buy(story, Till.Shelf.CASINGS, Casings.Id.EIGHT)
	assert_bool(Till.leave(story, 1)).is_true()
	assert_int(story.bench.step).is_equal(BenchState.Step.CASING)
	story.bench.advance()
	var kind: int = Catalogue.FREE_KINDS[0]
	story.stock.refill()
	story.bench.lay(Catalogue.Tool.HAND, BenchGeometry.Layer.OUTER, Vector2.ZERO, kind)
	Till.buy(story, Till.Shelf.CASINGS, Casings.Id.SIX)
	assert_bool(Till.leave(story, 2)).is_false()
	assert_int(story.bench.step).is_equal(BenchState.Step.STARS)
