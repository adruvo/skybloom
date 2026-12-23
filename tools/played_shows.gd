class_name PlayedShows
extends RefCounted
## A finished story in which every show was composed and played, for labs and tests. Odd shows are
## fired by a hand that is good but not perfect, the others by the board.

const FRAME: float = 1.0 / 30.0
## Seconds after its moment at which the hand comes down, shell after shell.
const HAND: PackedFloat32Array = [0.0, 0.08, -0.06, 0.02, 0.3, 0.05]


static func story() -> Campaign:
	var result: Campaign = LastShow.story()
	var number: int = 0
	for evening: int in Calendar.size():
		if Calendar.show_of(evening).is_empty():
			continue
		result.evening = evening
		result.phase = Campaign.Phase.SHOW_PLAN
		result.programme = result.new_programme()
		ShowComposer.compose(result.programme, result.show_recipes())
		play(result, number % 2 == 0)
		number += 1
	result.phase = Campaign.Phase.CREDITS
	return result


## Fires the programme on the board to its end.
static func play(campaign: Campaign, by_hand: bool) -> ShowRun:
	campaign.go_on()
	var run: ShowRun = ShowRun.new(campaign.programme, campaign.show_recipes(), by_hand)
	while not run.is_over():
		run.step(FRAME)
		var next: ShowRun.Shot = run.next()
		while by_hand and next != null:
			if run.time < next.due + HAND[run.shots.find(next) % HAND.size()]:
				break
			run.fire()
			next = run.next()
	campaign.finish_show(run)
	return run
