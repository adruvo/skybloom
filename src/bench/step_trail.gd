class_name StepTrail
extends PanelContainer
## The way of a shell from the casing to the finished ball. The names are the way back: every
## step this shell has been through opens again with one press.

const DOT: float = 5.0
const GAP: float = 24.0
## Room that the names need at least on the screen; below it only dots are shown.
const FROM_WIDTH: float = 1500.0

var _bench: BenchState
var _names: HBoxContainer = Ui.row(2)
var _short: VBoxContainer = Ui.column(4)
var _name: Label = Ui.label("", &"AccentLabel")
var _dots: Control = Control.new()


func _init(bench: BenchState) -> void:
	_bench = bench
	theme_type_variation = &"HudPanel"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for child: Control in [_names, _short]:
		child.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(child)
	for step: int in BenchState.STEP_KEYS.size():
		var button: Button = Ui.button(BenchState.STEP_KEYS[step], _open.bind(step), &"TrailButton")
		button.focus_mode = Control.FOCUS_NONE
		_names.add_child(button)
	_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_short.add_child(_name)
	_dots.custom_minimum_size = Vector2(GAP * float(BenchState.STEP_KEYS.size()), DOT * 3.0)
	_dots.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_dots.gui_input.connect(_on_dots)
	_dots.draw.connect(_draw_dots)
	_short.add_child(_dots)


func _ready() -> void:
	get_viewport().size_changed.connect(_fit)
	_fit()


func refresh() -> void:
	for step: int in _names.get_child_count():
		var button: Button = _names.get_child(step)
		button.disabled = step != _bench.step and not _bench.can_go_to(step as BenchState.Step)
		button.visible = step >= _bench.first_step()
		button.theme_type_variation = (&"TrailNowButton" if step == _bench.step else &"TrailButton")
	_name.text = BenchState.STEP_KEYS[_bench.step]
	_dots.queue_redraw()


func _fit() -> void:
	var is_wide: bool = get_viewport_rect().size.x >= FROM_WIDTH
	_names.visible = is_wide
	_short.visible = not is_wide


func _open(step: int) -> void:
	if _bench.go_to(step as BenchState.Step):
		Audio.play_sfx(&"wood_tap", 0.05)


func _on_dots(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.is_pressed():
		var click: InputEventMouseButton = event
		_open(clampi(int(click.position.x / GAP), 0, BenchState.STEP_KEYS.size() - 1))
		accept_event()


func _draw_dots() -> void:
	for index: int in BenchState.STEP_KEYS.size():
		var at: Vector2 = Vector2((float(index) + 0.5) * GAP, _dots.size.y * 0.5)
		_dots.draw_circle(at, DOT + 2.0, Color(Palette.NIGHT_DEEP, 0.7))
		if index == _bench.step:
			_dots.draw_circle(at, DOT, Palette.ACCENT)
		elif index <= _bench.reached:
			_dots.draw_circle(at, DOT * 0.8, Palette.TEXT_DIM)
		else:
			_dots.draw_arc(at, DOT * 0.8, 0.0, TAU, 16, Palette.TEXT_DIM, 1.5, true)
