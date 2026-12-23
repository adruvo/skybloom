extends Node
## Plays sounds through pooled players on the SFX and UI buses and one music player.
## Buttons get hover and click sounds automatically. No game rules here.

const SFX_PLAYERS: int = 8
const UI_PLAYERS: int = 4
const MUSIC_FADE_SECONDS: float = 1.6
## The sound thread lets go of a stopped stream at its next mix. A few of them pass in this time.
const LAST_MIX_MSEC: int = 60
## Variants star_lay_0 to _4 are five steps of a scale: a stroke of the hand walks up them.
const LAY_STEPS: int = 5
const SILENT_DB: float = -60.0
const LAYERS_GO_SECONDS: float = 0.5
const FOLDER: String = "res://assets/audio/%s.ogg"

var _streams: Dictionary[StringName, AudioStream] = {}
var _sfx_players: Array[AudioStreamPlayer] = []
var _ui_players: Array[AudioStreamPlayer] = []
var _next_sfx: int = 0
var _next_ui: int = 0
var _music: AudioStreamPlayer
## Plays the close of a show, so that the layers can fade under it.
var _close: AudioStreamPlayer
var _ambience: AudioStreamPlayer
var _loops: AudioStreamPlayer
var _music_name: StringName = &""
var _fade: Tween
var _ui_quiet_until_msec: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ensure_bus(&"Music")
	_ensure_bus(&"SFX")
	_ensure_bus(&"UI")
	for index: int in SFX_PLAYERS:
		_sfx_players.append(_make_player(&"SFX"))
	for index: int in UI_PLAYERS:
		_ui_players.append(_make_player(&"UI"))
	_music = _make_player(&"Music")
	_close = _make_player(&"Music")
	_close.process_mode = Node.PROCESS_MODE_PAUSABLE
	_ambience = _make_player(&"SFX")
	_loops = _make_player(&"SFX")
	get_tree().node_added.connect(_on_node_added)


## The game ends: whatever still plays belongs to the sound thread, which has to give it back
## before the engine counts what was left behind.
func _exit_tree() -> void:
	stop_everything()
	OS.delay_msec(LAST_MIX_MSEC)


## When the engine writes a film it mixes only when a frame is drawn. Films stop here and draw a
## few.
func stop_everything() -> void:
	for player: AudioStreamPlayer in (
		_sfx_players + _ui_players + [_music, _close, _ambience, _loops]
	):
		player.stop()


## The sound with this name, loaded once. Null when there is no such file.
func stream(sound: StringName) -> AudioStream:
	if not _streams.has(sound):
		var file: String = FOLDER % sound
		_streams[sound] = load(file) if ResourceLoader.exists(file) else null
	return _streams[sound]


func has_sound(sound: StringName) -> bool:
	return stream(sound) != null


func play_sfx(sound: StringName, pitch_variation: float = 0.0) -> void:
	_next_sfx = _play(_sfx_players, _next_sfx, sound, pitch_variation)


## A star was laid, the nth of this stroke.
func play_lay(number: int) -> void:
	var way: int = number % (LAY_STEPS * 2 - 2)
	play_sfx(&"star_lay_%d" % (way if way < LAY_STEPS else LAY_STEPS * 2 - 2 - way), 0.02)


func play_ui(sound: StringName) -> void:
	if Time.get_ticks_msec() < _ui_quiet_until_msec:
		return
	_next_ui = _play(_ui_players, _next_ui, sound, 0.0)


## Silences UI sounds briefly, used when a screen moves focus by itself.
func quiet_ui(seconds: float = 0.15) -> void:
	_ui_quiet_until_msec = Time.get_ticks_msec() + int(seconds * 1000.0)


## Fades to another piece. The same piece keeps playing.
func play_music(piece: StringName) -> void:
	if piece == _music_name and _music.playing:
		return
	_music_name = piece
	if _fade != null:
		_fade.kill()
	_fade = create_tween()
	if _music.playing:
		_fade.tween_property(_music, "volume_db", -40.0, MUSIC_FADE_SECONDS * 0.5)
	if _close.playing:
		_fade.parallel().tween_property(_close, "volume_db", -40.0, MUSIC_FADE_SECONDS)
	_fade.tween_callback(_start_music)
	_fade.tween_property(_music, "volume_db", 0.0, MUSIC_FADE_SECONDS)


func music_name() -> StringName:
	return _music_name


## Several layers of one piece at the same time, all silent but the first.
func play_layers(layers: Array[StringName], from: float) -> void:
	_music_name = layers[0]
	if _fade != null:
		_fade.kill()
	var piece: AudioStreamSynchronized = AudioStreamSynchronized.new()
	piece.stream_count = layers.size()
	for index: int in layers.size():
		piece.set_sync_stream(index, _looping(layers[index]))
		piece.set_sync_stream_volume(index, 0.0 if index == 0 else SILENT_DB)
	_music.stream = piece
	# It belongs to what is in the sky: when that stops, it stops too.
	_music.process_mode = Node.PROCESS_MODE_PAUSABLE
	_music.volume_db = SILENT_DB
	_music.play(from)
	_fade = create_tween()
	_fade.tween_property(_music, "volume_db", 0.0, MUSIC_FADE_SECONDS)


## Loudness of one layer, 0 to 1.
func set_layer(layer: int, loudness: float) -> void:
	var piece: AudioStreamSynchronized = _music.stream as AudioStreamSynchronized
	if piece != null and layer < piece.stream_count:
		piece.set_sync_stream_volume(layer, maxf(linear_to_db(loudness), SILENT_DB))


## The close of a piece in layers: they fade under it, it plays once.
func close_layers(close: StringName) -> void:
	_music_name = close
	if _fade != null:
		_fade.kill()
	_close.stream = stream(close)
	_close.volume_db = 0.0
	_close.play()
	_fade = create_tween()
	_fade.tween_property(_music, "volume_db", SILENT_DB, LAYERS_GO_SECONDS)
	_fade.tween_callback(_music.stop)


## The sound of the place, under everything else.
func play_ambience(sound: StringName) -> void:
	if not _ambience.playing:
		_ambience.stream = _looping(sound)
		_ambience.play()


## A sound that lasts as long as the hand works.
func start_loop(sound: StringName) -> void:
	_loops.stream = _looping(sound)
	_loops.play()


func stop_loop(sound: StringName) -> void:
	if _loops.stream == stream(sound):
		_loops.stop()


func _start_music() -> void:
	_music.process_mode = Node.PROCESS_MODE_INHERIT
	_music.stream = _looping(_music_name)
	_music.volume_db = -40.0
	_music.play()


func _looping(sound: StringName) -> AudioStream:
	var result: AudioStream = stream(sound)
	if result is AudioStreamOggVorbis:
		var ogg: AudioStreamOggVorbis = result
		ogg.loop = true
	return result


func _play(
	players: Array[AudioStreamPlayer], next: int, sound: StringName, pitch_variation: float
) -> int:
	if not has_sound(sound):
		push_warning("Unknown sound: %s" % sound)
		return next
	var player: AudioStreamPlayer = players[next]
	player.stream = stream(sound)
	player.pitch_scale = 1.0 + randf_range(-pitch_variation, pitch_variation)
	player.play()
	return (next + 1) % players.size()


func _make_player(bus: StringName) -> AudioStreamPlayer:
	var player: AudioStreamPlayer = AudioStreamPlayer.new()
	player.bus = bus
	add_child(player)
	return player


func _ensure_bus(bus: StringName) -> void:
	if AudioServer.get_bus_index(bus) >= 0:
		return
	AudioServer.add_bus()
	var index: int = AudioServer.bus_count - 1
	AudioServer.set_bus_name(index, bus)
	AudioServer.set_bus_send(index, &"Master")


func _on_node_added(node: Node) -> void:
	if node is BaseButton:
		var button: BaseButton = node
		button.focus_entered.connect(play_ui.bind(&"ui_hover"))
		button.mouse_entered.connect(play_ui.bind(&"ui_hover"))
		button.pressed.connect(play_ui.bind(&"ui_click"))
