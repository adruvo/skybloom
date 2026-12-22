class_name ShopOverlay
extends Control
## The store in the middle of the work: across the pier, one bag, and back to the bench.

signal closed

var view: StoreView

var _world: World


func _init(world: World, campaign: Campaign) -> void:
	name = "ShopOverlay"
	process_mode = Node.PROCESS_MODE_ALWAYS
	_world = world
	view = StoreView.new(world, campaign, "SHOP_BACK")
	view.left.connect(close)


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_world.enter_store()
	add_child(view)
	Juice.fade_in(self, 0.14)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"store"):
		get_viewport().set_input_as_handled()
		close()


func close() -> void:
	if is_queued_for_deletion():
		return
	_world.leave_store()
	UiOverlay.close(self)
	closed.emit()
