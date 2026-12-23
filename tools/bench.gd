extends Node
## Performance bench of the finale in the design document: sixty big shells with sixty
## thousand stars at once, over the whole bay with its mirror, lights and glow.
## Budget on an RTX 3070 Ti: GPU under 6 ms, CPU (script and render setup together) under 1.
##
## First the finale plays once; that run gives the CPU times and what the card really needed.
## A bloom is a function of time, so afterwards MOMENTS moments of the same finale are held
## still, each for HOLD frames, and that ROUNDS times over. The fastest tenth of the frames of a
## moment says what the picture costs when no other program uses the card in between; the
## rounds lie seconds apart, so a program that is busy for a while spoils only one of them.
## On an idle card both say the same.
##
## Run: tools\bench.cmd [words] [window]          (or: godot --path . -- --bench=words)
## Words: "midsummer" is the end of the last show of the story as the game shows it, with the crowd
## and with every shell sent up when it is due; "low" and "medium" set the quality, and see
## _leave_out().

## From and until: the finale of the design document, and the end of the last show of the story.
const FINALE: Vector2 = Vector2(7.0, 17.0)
const STEP: float = 1.0 / 60.0
const WARMUP: int = 40
const MOMENTS: int = 21
const HOLD: int = 20
const ROUNDS: int = 5
## Frames until the times of a new moment arrive from the card.
const SETTLE: int = 6
const FASTEST: float = 0.1

var argument: String = ""

var _bay: Bay
## The midsummer show, null while the finale flies.
var _show: ReplaySky
var _span: Vector2 = FINALE
var _time: float = FINALE.x
var _frame: int = 0
var _stars: int = 0
var _gpu: PackedFloat32Array = PackedFloat32Array()
var _cpu: PackedFloat32Array = PackedFloat32Array()
var _script: PackedFloat32Array = PackedFloat32Array()
var _held: Array[PackedFloat32Array] = []
var _held_cpu: PackedFloat32Array = PackedFloat32Array()
var _most_alive: int = 0
var _viewports: Array[RID] = []


func _ready() -> void:
	get_tree().current_scene.queue_free()
	Settings.use_path("user://bench.cfg")
	Settings.set_quality(0 if argument.contains("low") else 1 if argument.contains("medium") else 2)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	if argument.contains("midsummer"):
		_watch_midsummer()
	else:
		_build_finale()
	_leave_out()
	_viewports.append(get_viewport().get_viewport_rid())
	for mirror: Node in _bay.find_children("*", "SubViewport", true, false):
		var viewport: SubViewport = mirror
		_viewports.append(viewport.get_viewport_rid())
	for viewport: RID in _viewports:
		RenderingServer.viewport_set_measure_render_time(viewport, true)


func _watch_midsummer() -> void:
	var world: World = World.new()
	add_child(world)
	_bay = world.bay
	_span = LastShow.FINALE
	_time = _span.x
	_show = LastShow.watch(world)


func _build_finale() -> void:
	_bay = Bay.new()
	add_child(_bay)
	var rig: CameraRig = CameraRig.new()
	add_child(rig)
	rig.cut_to("pier")
	rig.camera.make_current()
	rig.camera.fov = 74.0
	_stars = Finale.launch(_bay.sky, 0 if argument.contains("empty") else 60)


func _turn_to(time: float) -> void:
	if _show != null:
		_show.show_at(time)
	else:
		_bay.set_time(time)


func _process(_delta: float) -> void:
	_frame += 1
	var is_held: bool = _time > _span.y
	@warning_ignore("integer_division")
	var moment: int = _held_cpu.size() / HOLD % MOMENTS
	var begin: int = Time.get_ticks_usec()
	_turn_to(moment_time(moment) if is_held else _time)
	var spent: float = float(Time.get_ticks_usec() - begin) / 1000.0
	if _frame <= WARMUP:
		return
	var gpu: float = 0.0
	var cpu: float = 0.0
	for viewport: RID in _viewports:
		gpu += RenderingServer.viewport_get_measured_render_time_gpu(viewport)
		cpu += RenderingServer.viewport_get_measured_render_time_cpu(viewport)
	if is_held:
		_hold(moment, gpu, cpu)
		return
	_most_alive = maxi(_most_alive, _alive())
	_time += STEP
	_script.append(spent)
	_gpu.append(gpu)
	_cpu.append(cpu)


func moment_time(moment: int) -> float:
	return lerpf(_span.x, _span.y, float(moment) / float(MOMENTS - 1))


func _hold(moment: int, gpu: float, cpu: float) -> void:
	if moment >= _held.size():
		_held.append(PackedFloat32Array())
	if _held_cpu.size() % HOLD >= SETTLE:
		_held[moment].append(gpu)
	_held_cpu.append(cpu)
	if _held_cpu.size() >= HOLD * MOMENTS * ROUNDS:
		_report()
		get_tree().quit()


## Switches parts off by name (--bench=mirror,smoke,stars,halo,msaa) to see what each costs;
## "empty" is the bay without a single shell, "winter" the finale over snow and ice.
func _leave_out() -> void:
	for part: StringName in [&"stars", &"smoke", &"halo"]:
		_bay.sky.set_part(part, not argument.contains(part))
	if argument.contains("winter"):
		_bay.set_season(1.0, 1.0)
	if argument.contains("msaa"):
		get_viewport().msaa_3d = Viewport.MSAA_DISABLED
	if argument.contains("mirror"):
		for mirror: Node in _bay.find_children("*", "SubViewport", true, false):
			var viewport: SubViewport = mirror
			viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED


## Points of light in the sky, each with its tail.
func _alive() -> int:
	var count: int = 0
	for flight: Flight in _bay.sky.flights():
		var since: float = _bay.sky.time - flight.launched
		if since > flight.bloom.burst_at and since < flight.bloom.duration:
			count += flight.lights
	return count


func _report() -> void:
	var size: Vector2 = get_viewport().get_visible_rect().size
	print("BENCH %s at %s window %s" % [argument, size, DisplayServer.window_get_size()])
	print("BENCH stars laid %d, most points of light at once %d" % [_stars, _most_alive])
	print("BENCH draws %d" % _draws())
	var video: float = RenderingServer.get_rendering_info(
		RenderingServer.RENDERING_INFO_VIDEO_MEM_USED
	)
	print("BENCH video memory %.0f MB" % (video / 1048576.0))
	_line("CPU, render setup", _cpu)
	_line("CPU, script", _script)
	_line("GPU as it played", _gpu)
	var clean: PackedFloat32Array = PackedFloat32Array()
	for frames: PackedFloat32Array in _held:
		frames.sort()
		clean.append(frames[int(float(frames.size()) * FASTEST)])
	_line("GPU, card to itself", clean)
	print("BENCH GPU by moment %s" % str(clean))


func _draws() -> int:
	var result: int = 0
	for viewport: RID in _viewports:
		for kind: int in [
			RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE,
			RenderingServer.VIEWPORT_RENDER_INFO_TYPE_SHADOW,
		]:
			result += RenderingServer.viewport_get_render_info(
				viewport, kind, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME
			)
	return result


func _line(label: String, samples: PackedFloat32Array) -> void:
	var sorted: PackedFloat32Array = samples.duplicate()
	sorted.sort()
	var total: float = 0.0
	for value: float in sorted:
		total += value
	print(
		(
			"BENCH %-22s avg %.2f ms, middle %.2f ms, p95 %.2f ms, max %.2f ms"
			% [
				label,
				total / float(sorted.size()),
				sorted[int(float(sorted.size()) * 0.5)],
				sorted[int(float(sorted.size()) * 0.95)],
				sorted[-1]
			]
		)
	)
