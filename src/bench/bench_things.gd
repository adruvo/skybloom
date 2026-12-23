class_name BenchThings
extends Node3D
## Things on the bench that are not for the shell: the telephone to the store, Ilse's notebook
## and the tin for stars that go back.

const PHONE: Vector3 = Vector3(-0.195, 0.0, -0.455)
const TURNED: float = 0.5
const TIN: Vector3 = Vector3(0.285, 0.0, 0.265)
## It rings this often for something that is missing on the bench.
const RINGS: int = 3
const RING_EVERY: float = 1.4
const RING_SECONDS: float = 0.7
const SHAKE: float = 0.05

var items: Array[ShelfItem]:
	get:
		return _items if _view.state.step == BenchState.Step.STARS else _items.slice(1)

var _items: Array[ShelfItem] = []
var _view: BenchView
var _tin: MeshInstance3D
var _phone: MeshInstance3D
var _rung: int = RINGS
var _wait: float = 0.0


func _init(view: BenchView) -> void:
	_view = view


func _ready() -> void:
	_phone = _view.workshop.copy_of("Telephone")
	_phone.position = PHONE
	_phone.rotation.y = TURNED
	_phone.scale = Vector3.ONE * 0.92
	add_child(_phone)
	var book: MeshInstance3D = _view.workshop.part("Notebook")
	var book_at: Vector3 = book.position - Workshop.BENCH_TOP
	_tin = _view.workshop.copy_of("Tin")
	_tin.position = TIN
	add_child(_tin)
	_items = [ShelfItem.new(TIN, 0.06, _tin, _say.bind("BENCH_CLEAR"), _empty)]
	if _view.needs_store():
		var note: ShelfItem = ShelfItem.new(
			book_at, 0.1, book, _say.bind("HINT_BOOK"), _view.notebook_wanted.emit
		)
		note.base = book.position.y
		_items.append(note)
		var call: ShelfItem = ShelfItem.new(
			PHONE, 0.11, _phone, _say.bind("BENCH_STORE"), _view.store_wanted.emit
		)
		call.is_tall = true
		_items.append(call)


## Rasmus calls: something for this wish is still across the pier.
func ring() -> void:
	_rung = 0
	_wait = 0.0


func hush() -> void:
	_rung = RINGS


func _process(delta: float) -> void:
	if _phone == null:
		return
	_wait -= delta
	if _wait <= 0.0 and _rung < RINGS:
		_rung += 1
		_wait = RING_EVERY
		Audio.play_sfx(&"telephone")
	var shaken: float = clampf((_wait - RING_EVERY + RING_SECONDS) / RING_SECONDS, 0.0, 1.0)
	if Juice.reduced_motion:
		shaken = 0.0
	_phone.rotation.z = sin(_wait * 70.0) * SHAKE * shaken


func refresh() -> void:
	_tin.visible = _view.state.step == BenchState.Step.STARS


func _say(key: String) -> String:
	return tr(key)


func _empty() -> void:
	_view.state.clear_half()
	Audio.play_sfx(&"stars_back", 0.05)
