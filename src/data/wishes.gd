class_name Wishes
extends RefCounted
## Every commission of the game: what each customer hopes to see. The words are in
## locale/story.csv. A bot proves that each one can be met with the parts of its evening.


static func ids() -> PackedStringArray:
	return WishesAutumn.ids() + WishesWinter.ids()


static func find(id: String) -> Wish:
	return WishesAutumn.find(id) if WishesAutumn.ids().has(id) else WishesWinter.find(id)
