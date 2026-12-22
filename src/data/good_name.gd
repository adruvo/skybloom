class_name GoodName
extends RefCounted
## What the town says about the workshop, in steps. The store sells some things only to
## somebody whose name it has heard.

const STEPS: PackedInt32Array = [0, 20, 50, 90, 140, 200]


## Number of the step that a good name has reached.
static func step_of(good_name: int) -> int:
	var result: int = 0
	for step: int in STEPS.size():
		if good_name >= STEPS[step]:
			result = step
	return result


static func title_key(good_name: int) -> String:
	return "NAME_%d" % step_of(good_name)
