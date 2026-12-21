extends GdUnitTestSuite
## Proves the first week: every wish can be met with the parts and the money of its evening.


func test_every_wish_is_solvable_and_affordable() -> void:
	var campaign: Campaign = Campaign.new()
	for evening: int in Week.EVENINGS.size():
		for id: String in Week.visits(evening):
			var wish: Wish = Wishes.find(id)
			var bench: BenchState = SolverBot.solve(wish, evening)
			var bloom: Bloom = BloomBuilder.build(bench.design)
			var verdict: Verdict = WishJudge.judge(wish, BloomAnalyser.measure(bloom))
			var says: String = (
				"%s: %.2f %s, costs %d"
				% [id, verdict.total, verdict.scores, SolverBot.price(bench.design)]
			)
			print(says)
			assert_int(verdict.mood()).override_failure_message(says).is_equal(Verdict.Mood.MOVED)
			var price: int = SolverBot.price(bench.design)
			assert_int(campaign.money).override_failure_message(says).is_greater_equal(price)
			# Even a customer who got the plainest shell pays, so money never runs dry.
			campaign.money += roundi(float(wish.pay) * Verdict.LEAST_PAY) - price
			campaign.money = maxi(campaign.money, 0)


func test_every_commission_belongs_to_the_week() -> void:
	var asked: PackedStringArray = PackedStringArray()
	for evening: int in Week.EVENINGS.size():
		asked.append_array(Week.visits(evening))
	assert_array(Array(asked)).contains_exactly_in_any_order(Array(Wishes.IDS))
	for id: String in Wishes.IDS:
		var wish: Wish = Wishes.find(id)
		assert_str(wish.id).is_equal(id)
		assert_int(wish.traits.size()).is_between(2, 5)
		assert_int(wish.pay).is_greater(0)
