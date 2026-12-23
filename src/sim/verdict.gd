class_name Verdict
extends RefCounted
## How a bloom answered a wish, trait by trait.

enum Mood { MOVED, HAPPY, KIND, PUZZLED }

const HAPPY_FROM: float = 0.68
const KIND_FROM: float = 0.42
## A wish that nobody recognises pays for the paper. The rest is on the nail.
const LEAST_PAY: float = 0.5
const MOST_PAY: float = 1.05
const MOST_REPUTATION: float = 4.0
## What a shell costs in good name when the customer was only puzzled.
const LOST_NAME: int = 2

var scores: PackedFloat32Array = PackedFloat32Array()
var grades: Array[WishTrait.Grade] = []
var total: float = 0.0
var money: int = 0
var reputation: int = 0


## Only somebody who got everything is moved. A shell that misses one thing is good, and they say
## which thing it was.
func mood() -> Mood:
	if not grades.is_empty() and hits() == grades.size():
		return Mood.MOVED
	if total >= HAPPY_FROM:
		return Mood.HAPPY
	return Mood.KIND if total >= KIND_FROM else Mood.PUZZLED


func hits() -> int:
	return grades.count(WishTrait.Grade.HIT)


func to_dict() -> Dictionary:
	return {
		"scores": Array(scores),
		"grades": grades.duplicate(),
		"total": total,
		"money": money,
		"reputation": reputation,
	}


static func from_dict(data: Dictionary) -> Verdict:
	var result: Verdict = Verdict.new()
	for value: Variant in Fields.list(data, "scores"):
		result.scores.append(Fields.to_float(value))
	for value: Variant in Fields.list(data, "grades"):
		result.grades.append(
			clampi(Fields.to_int(value), 0, WishTrait.Grade.NEARLY) as WishTrait.Grade
		)
	result.total = Fields.number(data, "total")
	result.money = Fields.whole(data, "money")
	result.reputation = Fields.whole(data, "reputation")
	return result
