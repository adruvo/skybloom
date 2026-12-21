class_name Wish
extends RefCounted
## A commission: who asks, what they hope to see, what it is worth.
## All text hangs on the id: WISH_<ID>_... keys in locale/story.csv.

var id: String
var person: String
var traits: Array[WishTrait]
var pay: int


func _init(wish_id: String, from: String, wanted: Array[WishTrait], money: int) -> void:
	id = wish_id
	person = from
	traits = wanted
	pay = money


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
