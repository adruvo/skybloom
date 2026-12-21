class_name ShopOverlay
extends Control
## The store in the middle of the work: a call across the pier, and the boy brings a bag.

signal closed

var panel: ShopPanel


func _init(campaign: Campaign) -> void:
	name = "ShopOverlay"
	process_mode = Node.PROCESS_MODE_ALWAYS
	panel = ShopPanel.new(campaign, "SHOP_BACK")
	panel.left.connect(close)


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dim: ColorRect = ColorRect.new()
	dim.color = Color(Palette.NIGHT_DEEP, 0.55)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	add_child(panel)
	Juice.fade_in(self, 0.14)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"store"):
		get_viewport().set_input_as_handled()
		close()


func close() -> void:
	if is_queued_for_deletion():
		return
	UiOverlay.close(self)
	closed.emit()
