class_name Wishes
extends RefCounted
## Every commission of the game: what each customer hopes to see. The words are in
## locale/story.csv. A bot proves that each one can be met with the parts of its evening.


static func ids() -> PackedStringArray:
	return WishesAutumn.ids() + WishesWinter.ids() + WishesSpring.ids() + WishesSummer.ids()


static func find(id: String) -> Wish:
	if WishesAutumn.ids().has(id):
		return WishesAutumn.find(id)
	if WishesWinter.ids().has(id):
		return WishesWinter.find(id)
	return WishesSpring.find(id) if WishesSpring.ids().has(id) else WishesSummer.find(id)
