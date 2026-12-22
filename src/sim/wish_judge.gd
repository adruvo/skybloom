class_name WishJudge
extends RefCounted
## Compares a bloom with a wish. There is no failure: the worst shell still pays a little.


static func judge(wish: Wish, traits: BloomTraits) -> Verdict:
	var verdict: Verdict = Verdict.new()
	for wanted: WishTrait in wish.traits:
		var score: float = wanted.score(traits)
		verdict.scores.append(score)
		verdict.grades.append(wanted.grade(traits))
		verdict.total += score / float(wish.traits.size())
	var share: float = lerpf(Verdict.LEAST_PAY, Verdict.MOST_PAY, verdict.total)
	verdict.money = roundi(float(wish.pay) * share)
	verdict.reputation = roundi(Verdict.MOST_REPUTATION * verdict.total)
	if verdict.mood() == Verdict.Mood.PUZZLED:
		verdict.reputation = -Verdict.LOST_NAME
	return verdict
