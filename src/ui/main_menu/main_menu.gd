extends Control
## Main menu over the living bay: continue, new story, settings, quit. Works with keyboard,
## gamepad and mouse.

## The bay as this menu shows it, without a firework: it stands there until the real one does.
const STILL: Texture2D = preload("res://assets/menu/menu_still.jpg")
## The word as it is drawn for the store, see store/logotype.py.
const WORD: Texture2D = preload("res://assets/menu/word.png")
const REVEAL_SECONDS: float = 0.5
const SETTINGS_SCENE: PackedScene = preload("res://src/ui/settings/settings_screen.tscn")

const BIG_WORD: float = 214.0
const SMALL_WORD: float = 150.0
## Lower screens, or larger letters, leave no room for the big title and the key hints.
const ROOM_FOR_ALL: float = 960.0

var _sky: MenuSky = MenuSky.new()

@onready var _content: MarginContainer = %Content
@onready var _title: TextureRect = %Title
@onready var _continue: Button = %Continue
@onready var _new: Button = %New
@onready var _bay: Button = %Bay
@onready var _settings: Button = %Settings
@onready var _quit: Button = %Quit
@onready var _demo_badge: PanelContainer = %DemoBadge
@onready var _version: Label = %Version
@onready var _hints: HintBar = %Hints


func _ready() -> void:
	get_viewport().size_changed.connect(_fit)
	_title.texture = WORD
	_fit()
	_add_shade()
	_add_still()
	add_child(_sky)
	_continue.visible = has_story() and not has_ended()
	_bay.visible = has_bay()
	_bay.pressed.connect(_on_bay)
	_continue.pressed.connect(_on_continue)
	_new.pressed.connect(_on_new)
	_settings.pressed.connect(_on_settings)
	_quit.pressed.connect(_on_quit)
	_demo_badge.visible = Platform.entitlements.is_demo()
	_version.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_version.text = "v%s" % str(ProjectSettings.get_setting("application/config/version", ""))
	_hints.set_hints([&"ui_accept", &"ui_cancel"], ["HINT_SELECT", "HINT_QUIT"])
	var first: Button = _bay if _bay.visible else _new
	UiOverlay.focus(_continue if _continue.visible else first)
	Juice.slide_in(_content, Vector2(-60.0, 0.0), 0.4)
	Audio.play_music(&"music_menu")
	Audio.play_ambience(&"bay")
	if Settings.data.light_notice_seen:
		_sky.begin()
	else:
		_ask_about_light()


## Nothing flashes before the player has said how much light is fine.
func _ask_about_light() -> void:
	var dialog: ConfirmDialog = ConfirmDialog.create(
		"LIGHT_TITLE", "LIGHT_TEXT", "LIGHT_SOFTER", "LIGHT_NORMAL", true
	)
	UiOverlay.open(_content, dialog, self)
	dialog.finished.connect(_on_light_answer)


func _on_light_answer(softer: bool) -> void:
	Settings.answer_light_notice(softer)
	_sky.begin()


func _fit() -> void:
	var is_low: bool = get_viewport_rect().size.y < ROOM_FOR_ALL
	_hints.visible = not is_low
	var high: float = SMALL_WORD if is_low else BIG_WORD
	_title.custom_minimum_size = Vector2(high * WORD.get_width() / WORD.get_height(), high)


## The still picture goes as soon as the bay behind it can be seen.
func _add_still() -> void:
	var still: TextureRect = TextureRect.new()
	still.texture = STILL
	still.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	still.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	still.mouse_filter = Control.MOUSE_FILTER_IGNORE
	still.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(still)
	move_child(still, 0)
	await _sky.opened
	var reveal: Tween = create_tween()
	reveal.tween_property(still, "modulate:a", 0.0, REVEAL_SECONDS)
	reveal.tween_callback(still.queue_free)


## Darkens the side the words stand on.
func _add_shade() -> void:
	var fade: Gradient = Gradient.new()
	fade.colors = [Color(Palette.NIGHT_DEEP, 0.88), Color(Palette.NIGHT_DEEP, 0.0)]
	var picture: GradientTexture2D = GradientTexture2D.new()
	picture.gradient = fade
	var shade: TextureRect = TextureRect.new()
	shade.texture = picture
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.anchor_right = 0.55
	add_child(shade)
	move_child(shade, 0)


static func has_story() -> bool:
	return not Fields.table(Save.data, "story").is_empty()


## The last page has been read. The story has nothing left to go on with.
static func has_ended() -> bool:
	return Fields.whole(Fields.table(Save.data, "story"), "phase") == Campaign.Phase.CREDITS


static func has_bay() -> bool:
	var kept: Dictionary = Fields.table(Save.data, "bay")
	return has_ended() or OpenBay.is_open(kept, Platform.entitlements.is_demo())


func _unhandled_input(event: InputEvent) -> void:
	if _is_blocked():
		return
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		_on_quit()


func _is_blocked() -> bool:
	return _content.focus_behavior_recursive == Control.FOCUS_BEHAVIOR_DISABLED


func _on_continue() -> void:
	Audio.play_ui(&"ui_confirm")
	SceneRouter.go_to_game()


func _on_new() -> void:
	if not has_story() or has_ended():
		_start_new(true)
		return
	_ask("MENU_NEW_TITLE", "MENU_NEW_TEXT", "MENU_NEW_CONFIRM", _start_new)


func _start_new(confirmed: bool) -> void:
	if confirmed:
		_open_bay_for_good()
		Save.data["story"] = {}
		_on_continue()


func _on_bay() -> void:
	_open_bay_for_good()
	Audio.play_ui(&"ui_confirm")
	SceneRouter.go_to_bay()


## A story from before the bay existed opens it here, and one from before shows were kept brings the
## one that it still has. After that a new story takes nothing away.
func _open_bay_for_good() -> void:
	var before: Dictionary = Fields.table(Save.data, "bay")
	var is_new: bool = not OpenBay.is_open(before, Platform.entitlements.is_demo())
	if has_ended() and (is_new or OpenBay.lacks_shows(before)):
		var story: Campaign = Campaign.from_dict(Fields.table(Save.data, "story"))
		Save.data["bay"] = OpenBay.opened_by(story, before)


func _on_settings() -> void:
	var screen: Control = SETTINGS_SCENE.instantiate()
	UiOverlay.open(_content, screen, self)


func _on_quit() -> void:
	_ask("QUIT_TITLE", "QUIT_TEXT", "QUIT_CONFIRM", _on_quit_answer)


func _on_quit_answer(confirmed: bool) -> void:
	if confirmed:
		SceneRouter.quit_game()


func _ask(title: String, text: String, confirm: String, answer: Callable) -> void:
	var dialog: ConfirmDialog = ConfirmDialog.create(title, text, confirm)
	UiOverlay.open(_content, dialog, self)
	dialog.finished.connect(answer)
