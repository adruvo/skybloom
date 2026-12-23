class_name ChargeStep
extends BenchStep
## Hold to pour rice hull charge. The level in the bowl is the strength of the burst.

const POUR_PER_SECOND: float = 0.34
const GRAINS: int = 260
## Length of the scoop from the handle to its lip.
const CUP: float = 0.11

## Marks on the wall of the bowl, and how near the charge has to be to one to be called by it.
const MARKS: PackedFloat32Array = [0.25, 0.5, 0.75]
const NEAR: float = 0.03
const LINE: float = 0.006
const FULL: float = 0.999

var _fill: MeshInstance3D
var _marks: Array[MeshInstance3D] = []
var _grains: CPUParticles3D
var _pouring: bool = false
var _dogs: DogEars = DogEars.new()


func help_key() -> String:
	return "HELP_CHARGE"


func is_held() -> bool:
	return true


func enter() -> void:
	view.put("BowlLower", view.centre(), view.bowl())
	view.put("Scoop", Vector3(0.2, 0.42, 0.0))
	view.draw_stars()
	_fill = MeshInstance3D.new()
	_fill.mesh = heap()
	_fill.material_override = Materials.named("hull")
	view.add_child(_fill)
	_grains = _stream()
	view.add_child(_grains)
	for mark: float in MARKS:
		_marks.append(_ring_at(mark))
	refresh()


func leave() -> void:
	_fill.queue_free()
	_grains.queue_free()
	for mark: MeshInstance3D in _marks:
		mark.queue_free()
	_marks.clear()
	view.hide_part("Scoop")
	Audio.stop_loop(&"pour")


func refresh() -> void:
	view.draw_stars()
	if _fill == null:
		return
	# The heap rises from the bottom of the bowl to its rim.
	var level: float = _level(view.state.design.charge)
	var wide: float = _wide(level)
	_fill.visible = view.state.design.charge > 0.001
	_fill.position = view.centre() + Vector3(0.0, level * view.bowl(), 0.0)
	_fill.scale = Vector3(wide, 1.0, wide) * view.bowl()


func hover(delta: float) -> void:
	var scoop: MeshInstance3D = view.workshop.part("Scoop")
	var at: Vector3 = view.on_plane(view.centre().y)
	var held: Vector3 = Vector3(
		clampf(at.x, -0.1, 0.1) + CUP * 0.7, view.centre().y + 0.13, clampf(at.z, -0.09, 0.09)
	)
	scoop.position = scoop.position.lerp(Workshop.BENCH_TOP + held, 1.0 - exp(-delta * 14.0))
	var tilt: float = 0.8 if _pouring else -0.1
	var turned: float = lerpf(scoop.rotation.x, tilt, 1.0 - exp(-delta * 9.0))
	scoop.rotation = Vector3(turned, -PI * 0.5, 0.0)
	_grains.position = held + Vector3(-CUP * cos(turned), -CUP * sin(turned), 0.0)
	_grains.emitting = _pouring


func press() -> void:
	view.state.begin_stroke()
	_pouring = true
	Audio.start_loop(&"pour")


func hold(delta: float) -> void:
	if not _pouring:
		return
	var before: float = view.state.design.charge
	view.state.pour_charge(POUR_PER_SECOND * delta)
	var mark: float = mark_between(before, view.state.design.charge) if view.has_scale() else 0.0
	if mark > 0.0:
		view.state.pour_charge(mark - view.state.design.charge)
	var most: float = minf(FULL, view.state.twist.powder)
	if mark > 0.0 or view.state.design.charge >= most:
		_stop()
		Audio.play_sfx(&"wood_tap", 0.02)


## The mark that was reached on the way from one amount to another, 0 when there was none. The
## brass scale tips there and the scoop stops.
static func mark_between(from: float, to: float) -> float:
	for mark: float in MARKS:
		if from < mark - 0.001 and to >= mark:
			return mark
	return 0.0


func release() -> void:
	if _pouring:
		_stop()
	view.coach.did(BenchCoach.Lesson.CHARGE)
	view.state.end_stroke()


## A handful back out of the bowl.
func handle(event: InputEvent) -> bool:
	if event.is_action_pressed(&"erase"):
		view.state.pour_charge(-0.1)
		view.coach.did(BenchCoach.Lesson.HANDFUL)
		Audio.play_sfx(&"star_pick", 0.1)
		return true
	return false


func reads() -> String:
	var charge: float = view.state.design.charge
	if view.state.twist.powder < 1.0 and charge >= view.state.twist.powder:
		return view.tr("CHARGE_ALL")
	if view.state.twist.helper == BenchTwist.Helper.DOGS:
		return "%s. %s" % [view.tr(word(charge)), view.tr(_dogs.says(view.state.design))]
	return view.tr(word(charge))


## Text key for an amount: nine words from nothing to full, exact at the marks.
static func word(charge: float) -> String:
	if charge < 0.005:
		return "CHARGE_0"
	if charge >= FULL:
		return "CHARGE_8"
	for index: int in MARKS.size():
		if absf(charge - MARKS[index]) <= NEAR:
			return "CHARGE_%d" % (index * 2 + 2)
		if charge < MARKS[index]:
			return "CHARGE_%d" % (index * 2 + 1)
	return "CHARGE_7"


static func _level(charge: float) -> float:
	return lerpf(-0.97, -0.03, charge)


static func _wide(level: float) -> float:
	return sqrt(maxf(1.0 - level * level, 0.0)) * 0.94


## A pencil line around the wall at the height of an amount.
func _ring_at(charge: float) -> MeshInstance3D:
	var level: float = _level(charge)
	var line: TorusMesh = TorusMesh.new()
	line.outer_radius = _wide(level) + LINE
	line.inner_radius = line.outer_radius - LINE * 2.0
	line.rings = 64
	line.ring_segments = 6
	var ring: MeshInstance3D = MeshInstance3D.new()
	ring.mesh = line
	ring.material_override = Materials.named("chalk")
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ring.position = view.centre() + Vector3(0.0, level * view.bowl(), 0.0)
	ring.scale = Vector3(1.0, 0.6, 1.0) * view.bowl()
	view.add_child(ring)
	return ring


func _stop() -> void:
	_pouring = false
	Audio.stop_loop(&"pour")


## A slightly domed disc with a rough top.
static func heap() -> ArrayMesh:
	var tool: SurfaceTool = SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings: int = 14
	var sides: int = 48
	var rng: SimRng = SimRng.new(7)
	for ring: int in rings + 1:
		var away: float = float(ring) / float(rings)
		for side: int in sides:
			var turn: float = TAU * float(side) / float(sides)
			var rough: float = rng.range_float(-0.012, 0.012) * (1.0 - away * 0.6)
			var height: float = 0.07 * (1.0 - away * away) + rough
			tool.set_uv(Vector2(cos(turn), sin(turn)) * away * 3.0)
			tool.add_vertex(Vector3(cos(turn) * away, height, sin(turn) * away))
	for ring: int in rings:
		for side: int in sides:
			var next: int = (side + 1) % sides
			var inner: int = ring * sides
			var outer: int = (ring + 1) * sides
			for corner: int in [
				inner + side, outer + side, outer + next, inner + side, outer + next, inner + next
			]:
				tool.add_index(corner)
	tool.generate_normals()
	return tool.commit()


func _stream() -> CPUParticles3D:
	var stream: CPUParticles3D = CPUParticles3D.new()
	stream.mesh = view.workshop.part("Grain").mesh
	stream.material_override = Materials.named("hull")
	stream.amount = GRAINS
	stream.lifetime = 0.2
	stream.emitting = false
	stream.local_coords = false
	stream.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	stream.emission_sphere_radius = 0.016
	stream.direction = Vector3.DOWN
	stream.spread = 9.0
	stream.initial_velocity_min = 0.25
	stream.initial_velocity_max = 0.45
	stream.gravity = Vector3(0.0, -4.5, 0.0)
	stream.scale_amount_min = 0.006
	stream.scale_amount_max = 0.01
	stream.angular_velocity_max = 500.0
	stream.particle_flag_rotate_y = true
	return stream
