class_name ShopStage
extends Stage
## Before you lock up, a boy from the store stands there with a crate.


func _begin() -> void:
	world.send_home()
	world.go("shelf")
	var panel: ShopPanel = ShopPanel.new(campaign, "SHOP_LEAVE")
	panel.left.connect(campaign.go_on)
	add_child(panel)


func allows_notebook() -> bool:
	return true
