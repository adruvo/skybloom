class_name BenchTwist
extends RefCounted
## What is different at the bench for one commission: something is cut, broken, brought along or
## used up, or the customer cannot keep still. A plain evening has none of it.

enum Helper { NONE, PIM, KITTEN, INES, MARTA, DOGS }

## Part of the figure the damaged mould has lost, from its end.
const BROKEN_OFF: float = 0.24
const UNCUT: float = -1.0

## Who does something of their own, see BenchHelper.
var helper: Helper = Helper.NONE
## The fuse is already cut to this length, or UNCUT.
var fuse: float = UNCUT
## There is only so much powder.
var powder: float = 1.0
## The paper was brought along, and every sheet of it is meant.
var wants_all_paper: bool = false
## Nothing but the hand.
var is_by_hand: bool = false
## A mould that has lost its end. HAND: all of them are whole.
var broken: Catalogue.Tool = Catalogue.Tool.HAND
## A mark the wheel does not hold, 0 for none.
var lost_fold: int = 0
## Stars that came along and have to go in, all of them.
var stones: Dictionary[int, int] = {}
## The drawing lies the way the one across the table sees it.
var is_upside_down: bool = false
## How wide the cup is, 1 for the one that hangs on the roll.
var cup: float = 1.0
## The light is out and somebody holds a lamp.
var is_dark: bool = false


static func with_helper(who: Helper) -> BenchTwist:
	var result: BenchTwist = BenchTwist.new()
	result.helper = who
	return result


static func with_fuse(length: float) -> BenchTwist:
	var result: BenchTwist = BenchTwist.new()
	result.fuse = length
	return result


static func with_powder(most: float) -> BenchTwist:
	var result: BenchTwist = BenchTwist.new()
	result.powder = most
	return result


static func with_own_paper() -> BenchTwist:
	var result: BenchTwist = BenchTwist.new()
	result.wants_all_paper = true
	return result


static func by_hand() -> BenchTwist:
	var result: BenchTwist = BenchTwist.new()
	result.is_by_hand = true
	return result


static func with_broken(mould: Catalogue.Tool) -> BenchTwist:
	var result: BenchTwist = BenchTwist.new()
	result.broken = mould
	return result


static func without_fold(mark: int) -> BenchTwist:
	var result: BenchTwist = BenchTwist.new()
	result.lost_fold = mark
	return result


static func with_stones(brought: Dictionary[int, int]) -> BenchTwist:
	var result: BenchTwist = BenchTwist.new()
	result.stones = brought
	return result


static func upside_down() -> BenchTwist:
	var result: BenchTwist = BenchTwist.new()
	result.is_upside_down = true
	return result


static func with_small_cup(wide: float) -> BenchTwist:
	var result: BenchTwist = BenchTwist.new()
	result.cup = wide
	return result


static func in_the_dark() -> BenchTwist:
	var result: BenchTwist = BenchTwist.new()
	result.is_dark = true
	return result


## Nothing here changes what the hands do.
func is_plain() -> bool:
	if helper != Helper.NONE or has_cut_fuse() or powder < 1.0 or cup < 1.0 or is_by_hand:
		return false
	return broken == Catalogue.Tool.HAND and lost_fold == 0 and stones.is_empty()


func has_cut_fuse() -> bool:
	return fuse >= 0.0


func allows(tool: Catalogue.Tool) -> bool:
	return not is_by_hand or tool == Catalogue.Tool.HAND


## Whether a finished shell has in it what the customer brought for it.
func is_kept_by(design: ShellDesign) -> bool:
	return has_all_stones(design) and has_all_paper(design) and design.charge <= powder


func has_all_paper(design: ShellDesign) -> bool:
	return not wants_all_paper or design.wraps >= ShellDesign.MAX_WRAPS


func has_all_stones(design: ShellDesign) -> bool:
	if stones.is_empty():
		return true
	var used: Dictionary[int, int] = design.used()
	for kind: int in stones:
		if used.get(kind, 0) < stones[kind]:
			return false
	return true


## What a mould still has of its figure. The slots run along the figure from its beginning.
func left_of_mould(tool: Catalogue.Tool, slots: PackedVector3Array) -> PackedVector3Array:
	if tool == Catalogue.Tool.HAND or tool != broken:
		return slots
	return slots.slice(0, floori(float(slots.size()) * (1.0 - BROKEN_OFF)))
