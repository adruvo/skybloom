class_name StarStock
extends RefCounted
## The stars of every shell once on the graphics card, however often it flies: five shells of a
## volley and the same design a minute later share one buffer. The numbers of a full twelve inch
## shell take fifty milliseconds, so they are written on another thread while the shell climbs.

## Blooms kept although none of them flies: a whole show, and what was tried before it.
const MOST_IDLE: int = 48


## One bloom.
class Batch:
	extends RefCounted
	var bloom: Bloom
	## How many stars have so many points of light beside them.
	var companies: Dictionary[int, int] = {}
	var glow: Glow
	var _numbers: PackedFloat32Array = PackedFloat32Array()
	var _task: int = -1
	var _copies: Dictionary[Mesh, MultiMesh] = {}

	func _init(shell: Bloom) -> void:
		bloom = shell
		companies = BloomBuffer.companies(shell)
		glow = Glow.new(shell)
		_task = WorkerThreadPool.add_task(_write, true, "stars of a shell")

	func is_ready() -> bool:
		return _task < 0 or WorkerThreadPool.is_task_completed(_task)

	## Waits for the other thread when it is still writing.
	func finish() -> void:
		if _task >= 0:
			WorkerThreadPool.wait_for_task_completion(_task)
			_task = -1

	## Points of light at this share of the added ones.
	func lights(share: float) -> int:
		return bloom.size() + BloomBuffer.added(companies, share)

	## The stars drawn with one form of head and tail.
	func drawn_with(shape: Mesh) -> MultiMesh:
		finish()
		if not _copies.has(shape):
			_copies[shape] = _on_card(shape)
		return _copies[shape]

	func _write() -> void:
		_numbers = BloomBuffer.pack(bloom)

	func _on_card(shape: Mesh) -> MultiMesh:
		var result: MultiMesh = MultiMesh.new()
		result.transform_format = MultiMesh.TRANSFORM_3D
		result.use_colors = true
		result.mesh = shape
		result.custom_aabb = ShellPool.REACH
		@warning_ignore("integer_division")
		result.instance_count = _numbers.size() / BloomBuffer.STRIDE
		if result.instance_count > 0:
			result.buffer = _numbers
		return result


var _batches: Dictionary[Bloom, Batch] = {}


func batch(bloom: Bloom) -> Batch:
	if not _batches.has(bloom):
		_batches[bloom] = Batch.new(bloom)
	return _batches[bloom]


func size() -> int:
	return _batches.size()


## Lets go of blooms that are not in the sky once there are too many of them.
func tidy(flights: Array[Flight]) -> void:
	if _batches.size() <= MOST_IDLE:
		return
	var flying: Dictionary[Bloom, bool] = {}
	for flight: Flight in flights:
		flying[flight.bloom] = true
	for bloom: Bloom in _batches.keys():
		if not flying.has(bloom):
			_batches[bloom].finish()
			_batches.erase(bloom)


## The other threads must not write into something that is gone.
func close() -> void:
	for waiting: Batch in _batches.values():
		waiting.finish()
	_batches.clear()
