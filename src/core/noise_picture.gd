class_name NoisePicture
extends RefCounted
## Clouds, waves and smoke are drawn by a formula. Each picture is made once, on another thread, and
## kept: made anew for every place it would hold the game for more than a second.

enum Kind { CLOUDS, WAVES, SMOKE }

## [side in pixels, frequency, octaves, gain, how much of it overlaps, height as a normal map]
const TABLE: Dictionary[Kind, Array] = {
	Kind.CLOUDS: [1024, 0.006, 6, 0.5, 0.1, 0.0],
	Kind.WAVES: [512, 0.014, 4, 0.5, 0.1, 6.0],
	Kind.SMOKE: [512, 0.011, 5, 0.55, 0.3, 0.0],
}

static var _tasks: Dictionary[Kind, int] = {}
static var _images: Dictionary[Kind, Image] = {}
static var _made: Dictionary[Kind, ImageTexture] = {}


## Begins to draw them all.
static func prepare() -> void:
	for kind: Kind in TABLE:
		if not _made.has(kind) and not _tasks.has(kind):
			_images[kind] = Image.new()
			_tasks[kind] = WorkerThreadPool.add_task(_draw.bind(kind, _images[kind]))


## True once nothing is being drawn any more.
static func is_quiet() -> bool:
	for task: int in _tasks.values():
		if not WorkerThreadPool.is_task_completed(task):
			return false
	return true


## Waits for all that were begun.
static func collect() -> void:
	for kind: Kind in _tasks.keys():
		of(kind)


## The picture; waits for it when it is not ready.
static func of(kind: Kind) -> Texture2D:
	if not _made.has(kind):
		prepare()
		WorkerThreadPool.wait_for_task_completion(_tasks[kind])
		_tasks.erase(kind)
		_made[kind] = ImageTexture.create_from_image(_images[kind])
		_images.erase(kind)
	return _made[kind]


static func _draw(kind: Kind, into: Image) -> void:
	var row: Array = TABLE[kind]
	var side: int = row[0]
	var noise: FastNoiseLite = FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.frequency = row[1]
	noise.fractal_octaves = row[2]
	noise.fractal_gain = row[3]
	var skirt: float = row[4]
	var height: float = row[5]
	var image: Image = noise.get_seamless_image(side, side, false, false, skirt)
	if height > 0.0:
		image.bump_map_to_normal_map(height)
	image.generate_mipmaps()
	into.copy_from(image)
