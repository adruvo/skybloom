class_name BenchView
extends Node3D
## The bench in three dimensions: shows a BenchState and lets the current step act on it.
## Every step is its own small class in steps/; this node owns the shared pieces.

signal step_changed(step: BenchState.Step)
## The hand holds another star or tool, or works on another layer.
signal hand_changed
## The hand took the telephone or the notebook.
signal store_wanted
signal notebook_wanted

## Radius of the open half on the bench, by casing. Not to scale: small shells would be
## hard to work in.
const BOWL: PackedFloat32Array = [0.15, 0.168, 0.185, 0.2, 0.215]
const STAND: float = 0.055
const ALL: int = -1
const HELP_SOUNDS: Dictionary[int, StringName] = {
	BenchTwist.Helper.PIM: &"star_pick",
	BenchTwist.Helper.KITTEN: &"star_pick",
	BenchTwist.Helper.INES: &"shell_close",
}

var state: BenchState
var workshop: Workshop
var pointer: Pointer = Pointer.new()
## Stars and tools that can be used this evening.
var kinds: Array[int] = []
var tools: Array[int] = []
## What the hand holds: taken from the bench, used by the star step.
var tool: Catalogue.Tool = Catalogue.Tool.HAND
var layer: BenchGeometry.Layer = BenchGeometry.Layer.OUTER
var folds: int = 1
var kind: int = 0
## Small shells that can go into this one, and the one in the hand.
var rack: Array[Recipe] = []
var in_hand: int = 0
## Only stars of this family lie in the case, or all of them.
var family: int = ALL
## What this wish needs from across the pier, until somebody has been there.
var errand: Array[int] = []

var stars: BenchStars
var ghosts: BenchStars
var shells: SmallShells
var shelf: BenchShelf
var coach: BenchCoach
## Seconds since the hand last did something.
var idle: float = 0.0

var _campaign: Campaign
var _steps: Dictionary[BenchState.Step, BenchStep] = {}
var _current: BenchStep
var _shown: int = -1
var _holding: bool = false
## How often the customer had a hand in it when this was last looked at.
var _helped: int = 0


func _init(campaign: Campaign, room: Workshop) -> void:
	_campaign = campaign
	state = campaign.bench
	workshop = room
	kinds = campaign.bench_kinds()
	tools = BenchSetup.tools(campaign)
	kind = kinds[0]
	position = Workshop.BENCH_TOP
	coach = campaign.coach
	stars = BenchStars.new(room)
	ghosts = BenchStars.new(room, true)
	shells = SmallShells.new(self)
	shelf = BenchShelf.new(self)
	rack = campaign.small_shells()
	_take_shell(0)
	_steps = {
		BenchState.Step.CASING: CasingStep.new(self),
		BenchState.Step.STARS: StarsStep.new(self),
		BenchState.Step.CHARGE: ChargeStep.new(self),
		BenchState.Step.CLOSE: CloseStep.new(self),
		BenchState.Step.WRAP: WrapStep.new(self),
		BenchState.Step.FUSE: FuseStep.new(self),
		BenchState.Step.READY: ReadyStep.new(self),
	}


func _ready() -> void:
	add_child(stars)
	add_child(ghosts)
	add_child(shells)
	add_child(shelf)
	pointer.place(get_viewport().get_visible_rect().size * Vector2(0.5, 0.5))
	if state.twist.is_dark:
		add_child(HandLamp.new(self))
	state.changed.connect(refresh)
	refresh()
	errand = _errand()
	if not errand.is_empty():
		shelf.ring()


func _exit_tree() -> void:
	if _current != null:
		_current.leave()
	for tool_name: String in Workshop.TOOLS:
		workshop.part(tool_name).visible = false


## Current step, for the HUD.
func current() -> BenchStep:
	return _current


func refresh() -> void:
	_hear_helper()
	stars.position = centre()
	ghosts.position = centre()
	if state.step != _shown:
		if _current != null:
			_current.leave()
		_shown = state.step
		_holding = false
		stars.forget()
		_current = _steps[state.step]
		_current.enter()
		shelf.set_open(state.step == BenchState.Step.STARS)
		step_changed.emit(state.step)
	_current.refresh()
	hand_changed.emit()


## In the open bay nothing runs out, and the notebook of the story is closed.
func needs_store() -> bool:
	return not _campaign.is_open_bay()


## Something was bought: more in the case, and the step looks at the shelf again. New stars lie on
## top and glint, wherever in the case they belong.
func restock() -> void:
	kinds = _campaign.bench_kinds()
	errand.clear()
	var fresh: Array[int] = []
	for bought: Till.Purchase in _campaign.receipt:
		if bought.shelf == Till.Shelf.STARS and not fresh.has(bought.id):
			fresh.append(bought.id)
	if not fresh.is_empty():
		family = ALL
		choose_kind(fresh[0])
		shelf.glint(fresh)
	hand_changed.emit()
	if state.step != BenchState.Step.CASING:
		return
	_current.leave()
	_current.enter()
	_current.refresh()


## What is asked of this shell.
func wish() -> Wish:
	return _campaign.wish()


func has(machine: Goods.Id) -> bool:
	return _campaign.has(machine)


func has_scale() -> bool:
	return _campaign.has(Goods.Id.SCALE)


## True while the hand lays small shells instead of stars.
func holds_shells() -> bool:
	return tool == Catalogue.Tool.SHELL


func choose_shell(index: int) -> void:
	_take_shell(index)
	_tell()


func choose_kind(id: int) -> void:
	if id != kind:
		coach.did(BenchCoach.Lesson.STAR)
		state.other_kind = kind
	kind = id
	_tell()


func choose_tool(id: int) -> void:
	if id != tool:
		coach.did(BenchCoach.Lesson.TOOL)
	tool = id as Catalogue.Tool
	_current.refresh()
	_tell()


func choose_layer(id: int) -> void:
	if id != layer:
		coach.did(BenchCoach.Lesson.LAYER)
	layer = id as BenchGeometry.Layer
	_tell()


## The kinds that lie in the case now.
func shown_kinds() -> Array[int]:
	if family == ALL:
		return kinds
	return kinds.filter(func(one: int) -> bool: return StarKind.family(one) == family)


## Leaves only one family in the case, or puts all of them back.
func show_family(id: int) -> void:
	family = id
	var shown: Array[int] = shown_kinds()
	if not shown.has(kind):
		choose_kind(shown[0])
	_tell()


func step_kind(way: int) -> void:
	if holds_shells():
		choose_shell(posmod(in_hand + way, rack.size()))
		return
	var shown: Array[int] = shown_kinds()
	choose_kind(shown[posmod(shown.find(kind) + way, shown.size())])


func step_tool(way: int) -> void:
	choose_tool(tools[posmod(tools.find(tool) + way, tools.size())])


func step_layer(way: int) -> void:
	choose_layer(posmod(layer + way, BenchGeometry.LAYERS))


func step_folds(way: int) -> void:
	var marks: PackedInt32Array = _campaign.folds()
	_turn_wheel(marks[clampi(marks.find(folds) + way, 0, marks.size() - 1)])


## The wheel goes round both ways and starts again after the last mark.
func turn_folds(way: int) -> void:
	var marks: PackedInt32Array = _campaign.folds()
	_turn_wheel(marks[posmod(marks.find(folds) + way, marks.size())])


## Keys for those who do not want to aim at things.
func choose_by_key(event: InputEvent) -> bool:
	if event.is_action_pressed(&"star_next", true):
		step_kind(1)
	elif event.is_action_pressed(&"star_prev", true):
		step_kind(-1)
	elif event.is_action_pressed(&"tool_next"):
		step_tool(1)
	elif event.is_action_pressed(&"layer_next"):
		step_layer(1)
	elif event.is_action_pressed(&"layer_prev"):
		step_layer(-1)
	elif event.is_action_pressed(&"symmetry_next"):
		step_folds(1)
	elif event.is_action_pressed(&"symmetry_prev"):
		step_folds(-1)
	else:
		return false
	return true


func bowl() -> float:
	return BOWL[state.design.casing]


## Middle of the shell above the bench.
func centre() -> Vector3:
	return Vector3(0.0, bowl() + STAND, 0.0)


## A model part placed on the bench.
func put(part_name: String, at: Vector3, size: float = 1.0) -> MeshInstance3D:
	var part: MeshInstance3D = workshop.part(part_name)
	part.visible = true
	part.transform = Transform3D(Basis.from_scale(Vector3.ONE * size), Workshop.BENCH_TOP + at)
	return part


func hide_part(part_name: String) -> void:
	workshop.part(part_name).visible = false


## Shows the stars of the open half.
func draw_stars() -> void:
	var points: PackedVector3Array = state.points()
	stars.show_stars(points, state.kinds(), sizes_of(points), bowl(), true)
	stars.visible = true
	shells.refresh()
	shells.visible = true


func hide_stars() -> void:
	stars.visible = false
	shells.visible = false


## Star size follows the spacing of the place it lies in.
func sizes_of(points: PackedVector3Array) -> PackedFloat32Array:
	var result: PackedFloat32Array = PackedFloat32Array()
	for point: Vector3 in points:
		result.append(
			BenchGeometry.spacing(state.design.casing, BenchGeometry.layer_of(point)) * 0.46
		)
	return result


## Where the hand points on a level plane, in bench space.
func on_plane(height: float) -> Vector3:
	var camera: Camera3D = get_viewport().get_camera_3d()
	var from: Vector3 = to_local(camera.project_ray_origin(pointer.position))
	var way: Vector3 = (
		to_local(
			(
				camera.project_ray_origin(pointer.position)
				+ camera.project_ray_normal(pointer.position)
			)
		)
		- from
	)
	if absf(way.y) < 0.0001:
		return from
	return from + way * ((height - from.y) / way.y)


## Where the hand points in the opening, for the layer that is being packed.
func on_layer(target: BenchGeometry.Layer) -> Vector2:
	var middle: Vector3 = centre()
	var rim: Vector3 = on_plane(middle.y) - middle
	if target != BenchGeometry.Layer.PLATE:
		var camera: Camera3D = get_viewport().get_camera_3d()
		var from: Vector3 = to_local(camera.project_ray_origin(pointer.position)) - middle
		var way: Vector3 = (rim - from).normalized()
		var radius: float = BenchGeometry.RADIUS[target] * bowl()
		var along: float = -from.dot(way)
		var off: float = radius * radius - (from + way * along).length_squared()
		if off > 0.0:
			var hit: Vector3 = from + way * (along + sqrt(off))
			return Vector2(hit.x, hit.z) / bowl()
	return Vector2(rim.x, rim.z) / bowl()


func _process(delta: float) -> void:
	if _current == null:
		return
	var direction: Vector2 = Input.get_vector(
		&"cursor_left", &"cursor_right", &"cursor_up", &"cursor_down"
	)
	pointer.push(direction, delta, get_viewport().get_visible_rect().size)
	idle += delta
	if _current.shot() == "bench":
		shelf.hover(on_plane(0.012), delta, _holding or _current.is_over_work())
	_current.hover(delta)
	# A button on the screen swallows the release when the mouse is let go above it.
	if _holding and not Settings.data.toggle_holds and not Input.is_action_pressed(&"use"):
		_release()
	if _holding:
		_current.hold(delta)


## Feeds one event. True when the bench used it.
func handle(event: InputEvent) -> bool:
	if event is InputEventMouse:
		var mouse: InputEventMouse = event
		pointer.place(mouse.position)
	if event.is_action_pressed(&"use"):
		idle = 0.0
		if Settings.data.toggle_holds and _holding and _current.is_held():
			_release()
			return true
		if _current.shot() == "bench" and shelf.take():
			return true
		_holding = true
		_current.press()
		return true
	if event.is_action_released(&"use") and _holding:
		if not (Settings.data.toggle_holds and _current.is_held()):
			_release()
		return true
	if event.is_action_pressed(&"erase") and _current.shot() == "bench" and shelf.take_back():
		return true
	return _current.handle(event)


## Nothing calls for the store in the open bay, or without the money for any of it.
func _errand() -> Array[int]:
	if not needs_store():
		return []
	var on_sale: Array[int] = Catalogue.kinds(_campaign.evening)
	return Errand.wanted(wish(), state.stock, on_sale).filter(
		func(one: int) -> bool:
			return Till.price(_campaign, Till.Shelf.STARS, one) <= _campaign.money
	)


## The other pair of hands makes a sound of its own.
func _hear_helper() -> void:
	if state.helped > _helped and HELP_SOUNDS.has(state.twist.helper):
		Audio.play_sfx(HELP_SOUNDS[state.twist.helper], 0.1)
	_helped = state.helped


func _take_shell(index: int) -> void:
	in_hand = index
	state.small_shell = rack[index].design if index < rack.size() else null


func _turn_wheel(times: int) -> void:
	if times != folds:
		coach.did(BenchCoach.Lesson.WHEEL)
	folds = times
	_tell()


func _tell() -> void:
	idle = 0.0
	hand_changed.emit()


func _release() -> void:
	_holding = false
	_current.release()
