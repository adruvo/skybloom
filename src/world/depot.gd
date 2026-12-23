class_name Depot
extends RefCounted
## The large files of the game, each read once and kept. The menu shows only the bay; what the
## other places need is read on another thread while somebody looks at the menu.

const TOWN: String = "res://assets/models/town.glb"
const WORKSHOP: String = "res://assets/models/workshop.glb"
const STORE: String = "res://assets/models/store.glb"
const PEOPLE: String = "res://assets/models/people.glb"
## Of a picture, for reading scripts.
const SLICE_USEC: int = 8000

static var _kept: Dictionary[String, Resource] = {}
static var _asked: Dictionary[String, bool] = {}


## What the bay is made of.
static func for_the_bay() -> PackedStringArray:
	return OneSurface.files() + WarmUp.files() + PackedStringArray([TOWN])


## Everything the menu can do without.
static func for_the_game() -> PackedStringArray:
	return PackedStringArray([WORKSHOP, STORE, PEOPLE]) + Materials.files()


## Begins to read these files on other threads. Two files that need the same third one must not be
## asked for together: threads that meet at a file leave something behind.
static func ask_for(files: PackedStringArray) -> void:
	for path: String in files:
		if not _kept.has(path) and not _asked.has(path):
			if ResourceLoader.load_threaded_request(path) == OK:
				_asked[path] = true


## True once nothing is being read any more.
static func is_quiet() -> bool:
	for path: String in _asked:
		if ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			return false
	return true


## Waits for the other thread when it has begun, or reads the file now.
static func fetch(path: String) -> Resource:
	if _asked.has(path):
		_asked.erase(path)
		_kept[path] = ResourceLoader.load_threaded_get(path)
	elif not _kept.has(path):
		_kept[path] = load(path)
	return _kept[path]


## Every script of the game. Other threads must not read them: the engine then loses track of
## some of what they need and never lets go of it.
static func scripts(folder: String = "res://src") -> PackedStringArray:
	var result: PackedStringArray = PackedStringArray()
	for file: String in ResourceLoader.list_directory(folder):
		if file.ends_with("/"):
			result.append_array(scripts(folder.path_join(file.trim_suffix("/"))))
		elif file.ends_with(".gd"):
			result.append(folder.path_join(file))
	return result


## Reads the first of these files here and now, as many as fit into a picture. Returns the others.
static func read_some(files: PackedStringArray) -> PackedStringArray:
	var until: int = Time.get_ticks_usec() + SLICE_USEC
	var done: int = 0
	while done < files.size() and Time.get_ticks_usec() < until:
		_kept[files[done]] = load(files[done])
		done += 1
	return files.slice(done)


## Takes over everything that was asked for, and waits for what is still being read. A file nobody
## takes over is never let go, not even at the end of the program.
static func collect() -> void:
	for path: String in _asked.keys():
		fetch(path)


## These are on the graphics card in another form by now.
static func let_go(files: PackedStringArray) -> void:
	for path: String in files:
		_kept.erase(path)


static func model(path: String) -> Node3D:
	var scene: PackedScene = fetch(path)
	return scene.instantiate()


static func texture(path: String) -> Texture2D:
	return fetch(path)
