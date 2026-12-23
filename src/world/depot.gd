class_name Depot
extends RefCounted
## The large files of the game, each read once and kept. The menu shows only the bay; what the other
## places need is read on another thread while somebody looks at the menu.

const TOWN: String = "res://assets/models/town.glb"
const WORKSHOP: String = "res://assets/models/workshop.glb"
const STORE: String = "res://assets/models/store.glb"
const PEOPLE: String = "res://assets/models/people.glb"
const GAME: String = "res://src/game/game.tscn"

static var _kept: Dictionary[String, Resource] = {}
static var _asked: Dictionary[String, bool] = {}


## What the bay is made of.
static func for_the_bay() -> PackedStringArray:
	return OneSurface.files() + PackedStringArray([TOWN])


## Everything the menu can do without.
static func for_the_game() -> PackedStringArray:
	return Materials.files() + PackedStringArray([WORKSHOP, STORE, PEOPLE, GAME])


## Begins to read these files on another thread.
static func ask_for(files: PackedStringArray) -> void:
	for path: String in files:
		if not _kept.has(path) and not _asked.has(path):
			if ResourceLoader.load_threaded_request(path, "", true) == OK:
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


## These are on the graphics card in another form by now.
static func let_go(files: PackedStringArray) -> void:
	for path: String in files:
		_kept.erase(path)


static func model(path: String) -> Node3D:
	var scene: PackedScene = fetch(path)
	return scene.instantiate()


static func texture(path: String) -> Texture2D:
	return fetch(path)
