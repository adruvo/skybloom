class_name BenchStage
extends Stage
## The craft: bench, tools and the free test flight over the bay.

const FLIGHT_LOOK: float = 0.8
const LONGEST_LOOK: float = 8.0
## How fast time goes while the slow glass is held up.
const SLOWED: float = 0.3

var view: BenchView
var hud: BenchHud

var _flying: float = 0.0
var _flight_bar: HintBar
## The shell of the last test, for those who can send up two.
var _before: Bloom


func _begin() -> void:
	world.welcome(campaign.wish().person, campaign.wish().guest)
	world.customer.relax()
	view = BenchView.new(campaign, world.workshop)
	view.step_changed.connect(_on_step_changed)
	view.store_wanted.connect(_on_store)
	view.notebook_wanted.connect(_on_notebook)
	world.workshop.add_child(view)
	hud = BenchHud.new(campaign, view)
	hud.test_requested.connect(test_flight)
	hud.deliver_requested.connect(_on_deliver)
	hud.store_requested.connect(_on_store)
	add_child(hud)
	_flight_bar = HintBar.new()
	if campaign.has(Goods.Id.SLOW_GLASS):
		_flight_bar.set_hints([&"use", &"advance"], ["HINT_SLOW", "HINT_SKIP"])
	else:
		_flight_bar.set_hints([&"advance"], ["HINT_SKIP"])
	_flight_bar.visible = false
	Ui.place(self, _flight_bar, Ui.END, Ui.END)
	_on_step_changed(campaign.bench.step)


func _exit_tree() -> void:
	world.pace = 1.0
	view.queue_free()


func allows_notebook() -> bool:
	return _flying <= 0.0 and not campaign.is_open_bay()


## Sends a copy of the finished shell up. Nothing is used up.
func test_flight() -> void:
	if campaign.bench.design.is_empty() or _flying > 0.0:
		return
	var bloom: Bloom = BloomBuilder.build(campaign.bench.design)
	Platform.note([Feats.PRACTICE])
	Audio.play_sfx(&"match")
	world.go("crowd")
	var other: Bloom = _before if campaign.has(Goods.Id.TWIN_RACK) else null
	_flying = world.launch_wish(campaign.wish(), bloom, FLIGHT_LOOK, other)
	_flying += clampf(bloom.duration, 2.5, LONGEST_LOOK)
	_before = bloom
	hud.visible = false
	view.visible = false
	view.process_mode = Node.PROCESS_MODE_DISABLED
	_flight_bar.visible = true


func is_flying() -> bool:
	return _flying > 0.0


func _process(delta: float) -> void:
	if _flying <= 0.0:
		return
	var is_slow: bool = campaign.has(Goods.Id.SLOW_GLASS) and Input.is_action_pressed(&"use")
	world.pace = move_toward(world.pace, SLOWED if is_slow else 1.0, delta * 4.0)
	_flying -= delta * world.pace
	if _flying <= 0.0:
		_land()


func _unhandled_input(event: InputEvent) -> void:
	if is_flying():
		if event.is_action_pressed(&"advance"):
			get_viewport().set_input_as_handled()
			_land()
		return
	if hud.handle(event) or view.handle(event):
		get_viewport().set_input_as_handled()


func _land() -> void:
	_flying = 0.0
	world.pace = 1.0
	world.bay.sky.clear()
	world.sound.silence()
	world.go(view.current().shot())
	view.visible = true
	view.process_mode = Node.PROCESS_MODE_INHERIT
	_flight_bar.visible = false
	hud.visible = true
	hud.show_flight(BloomAnalyser.measure(BloomBuilder.build(campaign.bench.design)))


func _on_step_changed(_step: BenchState.Step) -> void:
	world.go(view.current().shot())


func _on_notebook() -> void:
	if allows_notebook():
		overlay_wanted.emit(Notebook.new(campaign))


func _on_store() -> void:
	if campaign.is_open_bay():
		return
	if campaign.wish().tin != null:
		Audio.play_ui(&"ui_error")
		Events.toast_requested.emit("BENCH_ONLY_TIN")
		return
	hud.visible = false
	var store: ShopOverlay = ShopOverlay.new(world, campaign)
	store.closed.connect(_on_store_left.bind(campaign.stock.casings_to_choose()))
	overlay_wanted.emit(store)


func _on_store_left(sizes_before: int) -> void:
	hud.visible = true
	Till.leave(campaign, sizes_before)
	world.go(view.current().shot(), true)
	view.restock()
	campaign.bench.changed.emit()


func _on_deliver() -> void:
	if campaign.can_deliver():
		campaign.deliver()
	else:
		var is_kept: bool = campaign.bench.twist.is_kept_by(campaign.bench.design)
		Audio.play_ui(&"ui_error")
		Events.toast_requested.emit("BENCH_NOT_ENOUGH" if is_kept else "TWIST_LEFT_OUT")
