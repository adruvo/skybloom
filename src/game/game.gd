class_name Game
extends Node3D
## The running story: owns the campaign and the world, shows the stage for the current
## phase, saves after every change and hosts pause and notebook.

## Seconds after the last change until it is written down.
const SAVE_AFTER: float = 1.2

var campaign: Campaign
var world: World
var stage: Stage

var _stages: Dictionary[Campaign.Phase, GDScript] = {
	Campaign.Phase.PAGE: PageStage,
	Campaign.Phase.VISIT: VisitStage,
	Campaign.Phase.BENCH: BenchStage,
	Campaign.Phase.REACTION: ReactionStage,
	Campaign.Phase.SHOP: ShopStage,
	Campaign.Phase.SHOW_PLAN: PlanStage,
	Campaign.Phase.SHOW_RUN: ShowStage,
	Campaign.Phase.SHOW_RESULT: ResultStage,
	Campaign.Phase.WEEK_END: WeekEndStage,
	Campaign.Phase.ENDING: EndingStage,
	Campaign.Phase.CREDITS: CreditsStage,
	Campaign.Phase.BAY: BayStage,
}
var _root: Control
var _is_changed: bool = false
var _since_change: float = 0.0


func _ready() -> void:
	world = World.new()
	add_child(world)
	var layer: CanvasLayer = CanvasLayer.new()
	add_child(layer)
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_root)
	campaign = _open_bay() if SceneRouter.to_bay else _open_story()
	campaign.moved.connect(_on_moved)
	campaign.touched.connect(_on_touched)
	campaign.bench.changed.connect(_on_touched)
	Audio.play_ambience(&"bay")
	_show_stage()
	Platform.note(Feats.earned(campaign))


func _open_story() -> Campaign:
	var story: Dictionary = Fields.table(Save.data, "story")
	return Campaign.new() if story.is_empty() else Campaign.from_dict(story)


func _open_bay() -> Campaign:
	var kept: Dictionary = Fields.table(Save.data, "bay")
	var bay: OpenBay = OpenBay.open(kept, Platform.entitlements.is_demo())
	bay.week = Themes.week_of(int(Time.get_unix_time_from_system()))
	return bay


func _process(delta: float) -> void:
	if not _is_changed:
		return
	_since_change += delta
	if _since_change >= SAVE_AFTER:
		store()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_EXIT_TREE:
		if campaign != null:
			store()


func _unhandled_input(event: InputEvent) -> void:
	if SceneRouter.is_transitioning:
		return
	if event.is_action_pressed(&"pause"):
		get_viewport().set_input_as_handled()
		open_pause()
	elif event.is_action_pressed(&"notebook") and stage.allows_notebook():
		get_viewport().set_input_as_handled()
		open_notebook()


## Writes the story to disk.
func store() -> void:
	_is_changed = false
	_since_change = 0.0
	Save.data["bay" if campaign.is_open_bay() else "story"] = campaign.to_dict()
	Save.save_game()


func open_pause() -> void:
	var menu: PauseMenu = PauseMenu.new()
	menu.resumed.connect(_resume)
	menu.menu_requested.connect(_to_menu)
	_open(menu)


func open_notebook() -> void:
	open_overlay(Notebook.new(campaign))


## Stops the game under an overlay that has a signal "closed".
func open_overlay(overlay: Control) -> void:
	overlay.connect(&"closed", _resume)
	_open(overlay)


func _open(overlay: Control) -> void:
	get_tree().paused = true
	UiOverlay.open(stage, overlay, _root)


func _resume() -> void:
	get_tree().paused = false


func _to_menu() -> void:
	store()
	SceneRouter.go_to_menu()


func _on_moved() -> void:
	if campaign.phase == Campaign.Phase.CREDITS or _is_demo_over():
		var before: Dictionary = Fields.table(Save.data, "bay")
		Save.data["bay"] = OpenBay.opened_by(campaign, before, Platform.entitlements.is_demo())
	store()
	_show_stage()
	Platform.note(Feats.earned(campaign))


func _on_touched() -> void:
	_is_changed = true
	_since_change = 0.0


## The demo ends with its first show. The story itself already stands at the next evening, so the
## full game goes on from there.
func _is_demo_over() -> bool:
	if not Platform.entitlements.is_demo() or campaign.is_open_bay():
		return false
	return campaign.evening > OpenBay.DEMO_EVENING


func _show_stage() -> void:
	if stage != null:
		stage.queue_free()
		_root.remove_child(stage)
	world.workshop.furnishing.show_story(campaign)
	world.bay.set_gifts(campaign.goods)
	world.bay.set_season(Season.snow(campaign), Season.ice(campaign), Season.green(campaign))
	world.bay.set_beacon(Beacon.tonight(campaign))
	world.bay.set_chairs(Season.chairs(campaign))
	var next: GDScript = DemoEndStage if _is_demo_over() else _stages[campaign.phase]
	stage = next.new(world, campaign)
	stage.set_meta(&"phase", campaign.phase)
	stage.overlay_wanted.connect(open_overlay)
	_root.add_child(stage)
	if not stage.music().is_empty():
		Audio.play_music(stage.music())
