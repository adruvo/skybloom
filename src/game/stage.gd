class_name Stage
extends Control
## One part of the evening on the screen. The game shows the stage that belongs to the
## phase of the campaign; a stage ends by calling a rule of the campaign.

signal overlay_wanted(overlay: Control)

var world: World
var campaign: Campaign


func _init(place: World, story: Campaign) -> void:
	world = place
	campaign = story


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_begin()


## Builds the stage. Called once when it is in the tree.
func _begin() -> void:
	pass


## Music of this stage.
func music() -> StringName:
	return &"music_workshop"


## True while the notebook may be opened over the stage.
func allows_notebook() -> bool:
	return false


func add_status() -> StatusBar:
	var bar: StatusBar = StatusBar.new()
	Ui.place(self, bar, Ui.END, Ui.START, 30)
	bar.show_campaign(campaign)
	return bar
