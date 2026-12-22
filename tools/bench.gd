extends Node
## Performance bench of the finale in the design document: sixty big shells with sixty
## thousand stars at once, over the whole bay with its mirror, lights and glow.
## Prints GPU and CPU time per frame. Budget on an RTX 3070 Ti: GPU under 6 ms, CPU under 1.
## A bloom is a function of time, so after the run the fullest moment is held still for a while.
## Its fastest frames say what the picture costs when other programs leave the card alone.
##
## Run: tools\bench.cmd [WxH]          (or: godot --path . -- --bench)

const FROM: float = 7.0
const UNTIL: float = 17.0
const STEP: float = 1.0 / 60.0
const WARMUP: int = 40
const HOLD: int = 400

var argument: String = ""

var _bay: Bay
var _time: float = FROM
var _frame: int = 0
var _stars: int = 0
var _gpu: PackedFloat32Array = PackedFloat32Array()
var _cpu: PackedFloat32Array = PackedFloat32Array()
var _script: PackedFloat32Array = PackedFloat32Array()
var _held: PackedFloat32Array = PackedFloat32Array()
var _most_alive: int = 0
var _fullest: float = FROM


func _ready() -> void:
	get_tree().current_scene.queue_free()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	_bay = Bay.new()
	add_child(_bay)
	var rig: CameraRig = CameraRig.new()
	add_child(rig)
	rig.cut_to("pier")
	rig.camera.make_current()
	rig.camera.fov = 74.0
	_stars = Finale.launch(_bay.sky, 60)
	_leave_out()
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
	for mirror: Node in _bay.find_children("*", "SubViewport", true, false):
		var viewport: SubViewport = mirror
		RenderingServer.viewport_set_measure_render_time(viewport.get_viewport_rid(), true)


func _process(_delta: float) -> void:
	_frame += 1
	var begin: int = Time.get_ticks_usec()
	_bay.set_time(_fullest if _time > UNTIL else _time)
	var spent: float = float(Time.get_ticks_usec() - begin) / 1000.0
	if _frame <= WARMUP:
		return
	var holding: bool = _time > UNTIL
	if not holding and _alive() > _most_alive:
		_most_alive = _alive()
		_fullest = _time
	var gpu: float = 0.0
	var cpu: float = 0.0
	var viewports: Array[RID] = [get_viewport().get_viewport_rid()]
	for mirror: Node in _bay.find_children("*", "SubViewport", true, false):
		var viewport: SubViewport = mirror
		viewports.append(viewport.get_viewport_rid())
	for viewport: RID in viewports:
		gpu += RenderingServer.viewport_get_measured_render_time_gpu(viewport)
		cpu += RenderingServer.viewport_get_measured_render_time_cpu(viewport)
	if holding:
		_held.append(gpu)
		if _held.size() >= HOLD:
			_report()
			get_tree().quit()
		return
	_time += STEP
	_script.append(spent)
	_gpu.append(gpu)
	_cpu.append(cpu)


## Switches parts off by name (--bench=mirror,smoke,stars,msaa) to see what each costs.
func _leave_out() -> void:
	var layers: Dictionary[String, int] = {"stars": 0, "smoke": 1, "halo": 2}
	for part: String in layers:
		if argument.contains(part):
			for flight: Flight in _bay.sky.flights():
				flight.nodes[layers[part]].layers = 0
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
		var since: float = _time - flight.launched
		if since > flight.bloom.burst_at and since < flight.bloom.duration:
			var stars: MultiMeshInstance3D = flight.nodes[0]
			count += stars.multimesh.instance_count
	return count


func _report() -> void:
	var size: Vector2 = get_viewport().get_visible_rect().size
	print("BENCH finale at %s window %s" % [size, DisplayServer.window_get_size()])
	print("BENCH stars laid %d, most points of light at once %d" % [_stars, _most_alive])
	_line("GPU, bay and mirror", _gpu)
	_line("CPU, render setup", _cpu)
	_line("CPU, script", _script)
	_held.sort()
	print(
		(
			"BENCH fullest moment held: fastest tenth %.2f ms, middle %.2f ms"
			% [_held[int(float(HOLD) * 0.1)], _held[int(float(HOLD) * 0.5)]]
		)
	)


func _line(label: String, samples: PackedFloat32Array) -> void:
	var sorted: PackedFloat32Array = samples.duplicate()
	sorted.sort()
	var total: float = 0.0
	for value: float in sorted:
		total += value
	print(
		(
			"BENCH %-22s avg %.2f ms, p95 %.2f ms, max %.2f ms"
			% [
				label,
				total / float(sorted.size()),
				sorted[int(float(sorted.size()) * 0.95)],
				sorted[-1]
			]
		)
	)
