class_name Wish
extends RefCounted
## A commission: who asks, what they hope to see, what it is worth, and what is different
## about the work this time. All text hangs on the id: WISH_<ID>_... keys in
## locale/story.csv.

var id: String
var person: String
## Second person at the hatch, "" for most. They want something from the same shell.
var guest: String = ""
var traits: Array[WishTrait]
var pay: int
## An old shell to repair, or null. What is in it stays in it.
var old_shell: ShellDesign
## Stars and casings the customer brought. When there are any, nothing else goes in.
var tin: Stock
## A shell on a photograph, or null. The picture says what the words leave out.
var photo: ShellDesign
## Somebody else's shell that goes up at the same moment, or null.
var partner: ShellDesign
## An earlier commission: the shell that was made for it comes back as the photograph or as
## the other shell. Campaign knows which one that was.
var earlier: String = ""
var earlier_flies: bool = false
## A figure somebody drew on paper, FREE when there is none.
var drawing: BloomShape.Id = BloomShape.Id.FREE
## What is different at the bench.
var twist: BenchTwist = BenchTwist.new()


func _init(wish_id: String, from: String, wanted: Array[WishTrait], money: int) -> void:
	id = wish_id
	person = from
	traits = wanted
	pay = money


func twisted(by: BenchTwist) -> Wish:
	twist = by
	return self


func with_guest(other: String) -> Wish:
	guest = other
	return self


func repairing(shell: ShellDesign) -> Wish:
	old_shell = shell
	return self


func from_tin(parts: Stock) -> Wish:
	tin = parts
	return self


## The picture is also a trait: how much the new shell looks like it.
func from_photo(shell: ShellDesign) -> Wish:
	photo = shell
	traits.push_front(WishTrait.like(BloomAnalyser.measure(BloomBuilder.build(shell))))
	return self


## Both leave their mortars at once and should open side by side.
func meeting(shell: ShellDesign) -> Wish:
	partner = shell
	traits.push_front(WishTrait.beside(BloomBuilder.build(shell)))
	return self


## Your own shell of an earlier evening flies next to the new one.
func meeting_own(wish_id: String) -> Wish:
	earlier = wish_id
	earlier_flies = true
	return self


## The new shell should look like the one from an earlier evening.
func remaking(wish_id: String) -> Wish:
	earlier = wish_id
	return self


func answered_with(own: ShellDesign) -> void:
	if earlier_flies:
		meeting(own)
	else:
		from_photo(own)


func with_drawing(figure: BloomShape.Id) -> Wish:
	drawing = figure
	return self


## Somebody else's shell leaves at the same moment and yours should be quicker.
func racing(shell: ShellDesign) -> Wish:
	partner = shell
	return self


## Key of a text of this commission, for example text_key("ASK").
func text_key(part: String) -> String:
	return "WISH_%s_%s" % [id, part]


## Key of what the customer says about one trait.
func reaction_key(index: int, grade: WishTrait.Grade) -> String:
	var kind: String = WishTrait.KEYS[traits[index].kind]
	return text_key("%s_%s" % [kind, WishTrait.GRADE_KEYS[grade]])


## Key of the notebook line that says what the customer's word meant.
func note_key(index: int) -> String:
	return text_key("%s_NOTE" % WishTrait.KEYS[traits[index].kind])
