class_name ShopStage
extends Stage
## Before you lock up there is time to look along the shelves of the store.


func _begin() -> void:
	world.send_home()
	world.enter_store()
	var view: StoreView = StoreView.new(world, campaign, "SHOP_LEAVE")
	view.left.connect(campaign.go_on)
	add_child(view)


func _exit_tree() -> void:
	world.leave_store()


func allows_notebook() -> bool:
	return true
