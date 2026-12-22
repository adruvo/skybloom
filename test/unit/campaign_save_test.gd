extends GdUnitTestSuite
## What a damaged or old story file is turned into, and the slips on the nail.

const GOOD: float = 1.0
const BAD: float = 0.1


func _verdict(total: float) -> Verdict:
	var result: Verdict = Verdict.new()
	result.total = total
	return result


func _with_a_slip() -> Campaign:
	var story: Campaign = Campaign.new()
	story.evening = 1
	story.verdicts["MARTA_OVEN"] = _verdict(BAD)
	story.verdicts["TWINS_RACE"] = _verdict(GOOD)
	story.recipes = Shells.recipes(2)
	return story


func test_only_wishes_that_were_missed_hang_on_the_nail() -> void:
	assert_array(Array(_with_a_slip().nail())).contains_exactly(["MARTA_OVEN"])


func test_a_slip_can_be_taken_and_hung_back_without_a_loss() -> void:
	var story: Campaign = _with_a_slip()
	var before: String = JSON.stringify(story.stock.to_dict())
	assert_bool(story.try_again("TWINS_RACE")).is_false()
	assert_bool(story.try_again("MARTA_OVEN")).is_true()
	assert_int(story.phase).is_equal(Campaign.Phase.BENCH)
	assert_str(story.wish().id).is_equal("MARTA_OVEN")
	var back: Campaign = CampaignSave.read(story.to_dict())
	assert_str(back.wish().id).is_equal("MARTA_OVEN")
	assert_bool(back.put_back()).is_true()
	assert_int(back.phase).is_equal(Campaign.Phase.PAGE)
	assert_str(JSON.stringify(back.stock.to_dict())).is_equal(before)
	assert_bool(back.put_back()).is_false()


func test_a_better_second_shell_takes_the_slip_down_and_pays_the_difference() -> void:
	var story: Campaign = _with_a_slip()
	story.verdicts["MARTA_OVEN"].money = 10
	assert_bool(story.try_again("MARTA_OVEN")).is_true()
	var amber: int = Catalogue.FREE_KINDS[0]
	story.bench.load_design(ShellDesign.ball(Casings.Id.THREE, amber, 40))
	story.bench.go_to(BenchState.Step.READY)
	var money: int = story.money
	var verdict: Verdict = story.deliver()
	assert_int(verdict.mood()).is_less_equal(Verdict.Mood.HAPPY)
	assert_array(Array(story.nail())).is_empty()
	assert_int(story.money).is_between(money + 1, money + verdict.money - 10)
	assert_float(story.answer().total).is_equal(verdict.total)
	story.go_on()
	assert_int(story.phase).is_equal(Campaign.Phase.PAGE)
	assert_int(story.evening).is_equal(1)


func test_the_end_of_the_story_is_kept() -> void:
	var story: Campaign = _with_a_slip()
	story.evening = Calendar.size() - 1
	for phase: int in [Campaign.Phase.ENDING, Campaign.Phase.CREDITS]:
		story.phase = phase as Campaign.Phase
		assert_int(CampaignSave.read(story.to_dict()).phase).is_equal(phase)
	assert_int(story.phase).is_equal(Campaign.Phase.CREDITS)


func test_a_slip_that_was_never_written_is_ignored() -> void:
	var data: Dictionary = _with_a_slip().to_dict()
	data["again"] = "NOBODY"
	assert_str(CampaignSave.read(data).again).is_empty()
	data["show_hand"] = [3, "x", -2]
	assert_array(Array(CampaignSave.read(data).show_hand)).is_equal([3, 0, 0])
