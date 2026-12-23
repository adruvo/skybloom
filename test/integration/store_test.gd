extends GdUnitTestSuite
## The crate on the counter holds what was taken tonight, nothing else.

const PLENTY: int = 2000

var _world: World
var _story: Campaign


func after() -> void:
	Settings.set_reduced_motion(false)


func before_test() -> void:
	Settings.use_path(create_temp_dir("store") + "/settings.cfg")
	Settings.set_reduced_motion(true)
	_world = auto_free(World.new())
	add_child(_world)
	_story = Campaign.new()
	_story.evening = 20
	_story.money = PLENTY
	_story.phase = Campaign.Phase.SHOP


func test_the_crate_is_empty_when_the_door_opens_again() -> void:
	var view: StoreView = _open()
	_take(view, Goods.Id.RUG)
	_take(view, Goods.Id.GERANIUM)
	assert_int(_world.store.in_crate()).is_equal(2)
	view.free()
	view = _open()
	assert_int(_world.store.in_crate()).is_equal(0)
	assert_object(view.good_of(Goods.Id.RUG, Till.Shelf.GOODS)).is_null()


func test_what_is_given_back_is_what_leaves_the_crate() -> void:
	var view: StoreView = _open()
	_take(view, Goods.Id.RUG)
	_take(view, Goods.Id.GERANIUM)
	view.good_of(Goods.Id.RUG, Till.Shelf.GOODS).grab_focus()
	view._on_returned()
	assert_int(_world.store.in_crate()).is_equal(1)
	assert_array(Array(_story.goods)).is_equal(["GERANIUM"])
	view._on_returned()
	assert_int(_world.store.in_crate()).is_equal(1)


func _open() -> StoreView:
	var view: StoreView = auto_free(StoreView.new(_world, _story, "SHOP_LEAVE"))
	add_child(view)
	return view


func _take(view: StoreView, good: Goods.Id) -> void:
	var item: StoreGood = view.good_of(good, Till.Shelf.GOODS)
	item.grab_focus()
	item.pressed.emit()
