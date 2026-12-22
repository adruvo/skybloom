class_name BenchThings
extends Node3D
## Things on the bench that are not for the shell: the telephone to the store, Ilse's notebook
## and the tin for stars that go back.

const PHONE: Vector3 = Vector3(-0.195, 0.0, -0.455)
## The telephone is tall: seen from the chair, its middle covers this place of the bench.
const PHONE_SEEN: Vector3 = Vector3(-0.2, 0.0, -0.65)
const TIN: Vector3 = Vector3(0.285, 0.0, 0.265)
const RING_SECONDS: float = 0.5

var items: Array[ShelfItem]:
	get:
		return _items if _view.state.step == BenchState.Step.STARS else _items.slice(0, 2)

var _items: Array[ShelfItem] = []
var _view: BenchView
var _tin: MeshInstance3D


func _init(view: BenchView) -> void:
	_view = view


func _ready() -> void:
	var phone: MeshInstance3D = _view.workshop.copy_of("Telephone")
	phone.position = PHONE
	phone.rotation.y = 0.5
	phone.scale = Vector3.ONE * 0.92
	add_child(phone)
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
		_items.append(
			ShelfItem.new(
				PHONE_SEEN, 0.11, phone, _say.bind("BENCH_STORE"), _view.store_wanted.emit
			)
		)


func refresh() -> void:
	_tin.visible = _view.state.step == BenchState.Step.STARS


func _say(key: String) -> String:
	return tr(key)


func _empty() -> void:
	_view.state.clear_half()
	Audio.play_sfx(&"stars_back", 0.05)
