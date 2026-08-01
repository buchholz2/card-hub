extends Node

## AudioManager central — buses Master/Music/SFX/UI/Ambience.
## Funciona sem arquivos (no-op seguro). Volumes via SettingsManager.

const BUS_MASTER := "Master"
const BUS_MUSIC := "Music"
const BUS_SFX := "SFX"
const BUS_UI := "UI"
const BUS_AMBIENCE := "Ambience"

const DIR_SFX := "res://assets/audio/sfx/"
const DIR_MUSIC := "res://assets/audio/music/"
const DIR_AMBIENCE := "res://assets/audio/ambience/"

enum Sfx {
	UI_HOVER,
	UI_CLICK,
	UI_BACK,
	UI_TOGGLE,
	UI_SLIDER,
	UI_ERROR,
	CARD_DEAL,
	CARD_SELECT,
	CARD_PLAY,
	CARD_TABLE_HIT,
	CARD_FLIP,
	CARD_COLLECT,
	CARD_SHUFFLE,
	TRUCO_CALL,
	RETRUCO_CALL,
	VALE4_CALL,
	TRUCO_ACCEPT,
	TRUCO_FLEE,
	ROUND_WIN,
	ROUND_DRAW,
	ROUND_LOSE,
	POINT_GAIN,
	MATCH_WIN,
	MATCH_LOSE,
	## Legado
	PLAY_CARD,
	DRAW_CARD,
	INVALID,
	SPECIAL,
	WIN,
	LOSE,
	BUTTON,
}

var _players: Dictionary = {} ## Sfx -> AudioStreamPlayer
var _stream_cache: Dictionary = {} ## path -> AudioStream
var _buses_ready: bool = false
var _last_played: Dictionary = {} ## debounce
var _music_player: AudioStreamPlayer
var _ambience_player: AudioStreamPlayer


func _ready() -> void:
	_ensure_buses()
	_music_player = AudioStreamPlayer.new()
	_music_player.bus = BUS_MUSIC
	add_child(_music_player)
	_ambience_player = AudioStreamPlayer.new()
	_ambience_player.bus = BUS_AMBIENCE
	add_child(_ambience_player)
	_connect_settings()
	apply_volumes_from_settings()


func _ensure_buses() -> void:
	if _buses_ready:
		return
	_add_bus_if_missing(BUS_MUSIC)
	_add_bus_if_missing(BUS_SFX)
	_add_bus_if_missing(BUS_UI)
	_add_bus_if_missing(BUS_AMBIENCE)
	_buses_ready = true


func _add_bus_if_missing(name: String) -> void:
	if AudioServer.get_bus_index(name) >= 0:
		return
	var idx := AudioServer.bus_count
	AudioServer.add_bus(idx)
	AudioServer.set_bus_name(idx, name)
	AudioServer.set_bus_send(idx, BUS_MASTER)


func _connect_settings() -> void:
	var m := SettingsFacade.mgr()
	if m == null:
		return
	if not m.setting_changed.is_connected(_on_setting_changed):
		m.setting_changed.connect(_on_setting_changed)
	if not m.settings_reloaded.is_connected(apply_volumes_from_settings):
		m.settings_reloaded.connect(apply_volumes_from_settings)


func _on_setting_changed(key: String, _value: Variant) -> void:
	if key in ["master_volume", "music_volume", "effects_volume", "muted"]:
		apply_volumes_from_settings()


func apply_volumes_from_settings() -> void:
	_ensure_buses()
	var m := SettingsFacade.S()
	var muted := bool(m.muted)
	AudioServer.set_bus_mute(AudioServer.get_bus_index(BUS_MASTER), muted)
	_set_bus_linear(BUS_MASTER, float(m.master_volume))
	_set_bus_linear(BUS_MUSIC, float(m.music_volume))
	var fx := float(m.effects_volume)
	_set_bus_linear(BUS_SFX, fx)
	_set_bus_linear(BUS_UI, fx)
	_set_bus_linear(BUS_AMBIENCE, fx * 0.5)


func _set_bus_linear(bus_name: String, linear: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx < 0:
		return
	var v := clampf(linear, 0.0, 1.0)
	## Evita -inf em 0
	var db := -80.0 if v <= 0.0001 else linear_to_db(v)
	AudioServer.set_bus_volume_db(idx, db)


func is_muted() -> bool:
	return bool(SettingsFacade.S().muted)


func play_sfx(kind: Sfx) -> void:
	if is_muted():
		return
	var path := _path_for(kind)
	if path.is_empty():
		return
	var now_ms := Time.get_ticks_msec()
	if _last_played.has(kind) and now_ms - int(_last_played[kind]) < 30:
		return
	_last_played[kind] = now_ms
	var stream := _load_stream(path)
	if stream == null:
		return
	var player := _player_for(kind, _bus_for(kind))
	player.stream = stream
	player.play()


func play_ui(kind: Sfx = Sfx.UI_CLICK) -> void:
	play_sfx(kind)


func play_button() -> void:
	play_sfx(Sfx.UI_CLICK)


func play_card() -> void:
	play_sfx(Sfx.CARD_PLAY)


func play_draw() -> void:
	play_sfx(Sfx.CARD_DEAL)


func play_invalid() -> void:
	play_sfx(Sfx.UI_ERROR)


func play_special() -> void:
	play_sfx(Sfx.TRUCO_CALL)


func play_win() -> void:
	play_sfx(Sfx.MATCH_WIN)


func play_lose() -> void:
	play_sfx(Sfx.MATCH_LOSE)


func play_truco_level(stake: int) -> void:
	match stake:
		4:
			play_sfx(Sfx.VALE4_CALL)
		3:
			play_sfx(Sfx.RETRUCO_CALL)
		_:
			play_sfx(Sfx.TRUCO_CALL)


func play_truco_accept() -> void:
	play_sfx(Sfx.TRUCO_ACCEPT)


func play_truco_flee() -> void:
	play_sfx(Sfx.TRUCO_FLEE)


func play_point() -> void:
	play_sfx(Sfx.POINT_GAIN)


func play_table_hit() -> void:
	play_sfx(Sfx.CARD_TABLE_HIT)


func play_select() -> void:
	play_sfx(Sfx.CARD_SELECT)


func stop_all_sfx() -> void:
	for k in _players.keys():
		var p: AudioStreamPlayer = _players[k]
		if p.playing:
			p.stop()


func has_optional_stream(path: String) -> bool:
	return ResourceLoader.exists(path) or FileAccess.file_exists(path)


func _player_for(kind: Sfx, bus: String) -> AudioStreamPlayer:
	if _players.has(kind):
		return _players[kind]
	var p := AudioStreamPlayer.new()
	p.bus = bus
	add_child(p)
	_players[kind] = p
	return p


func _load_stream(path: String) -> AudioStream:
	if _stream_cache.has(path):
		return _stream_cache[path]
	if not has_optional_stream(path):
		return null
	var stream: AudioStream = load(path) as AudioStream
	if stream != null:
		_stream_cache[path] = stream
	return stream


func _bus_for(kind: Sfx) -> String:
	match kind:
		Sfx.UI_HOVER, Sfx.UI_CLICK, Sfx.UI_BACK, Sfx.UI_TOGGLE, Sfx.UI_SLIDER, Sfx.UI_ERROR, Sfx.BUTTON:
			return BUS_UI
		_:
			return BUS_SFX


func _path_for(kind: Sfx) -> String:
	match kind:
		Sfx.UI_HOVER:
			return DIR_SFX + "ui_hover.wav"
		Sfx.UI_CLICK, Sfx.BUTTON:
			return DIR_SFX + "ui_click.wav"
		Sfx.UI_BACK:
			return DIR_SFX + "ui_back.wav"
		Sfx.UI_TOGGLE:
			return DIR_SFX + "ui_toggle.wav"
		Sfx.UI_SLIDER:
			return DIR_SFX + "ui_slider.wav"
		Sfx.UI_ERROR, Sfx.INVALID:
			return DIR_SFX + "ui_error.wav"
		Sfx.CARD_DEAL, Sfx.DRAW_CARD:
			return DIR_SFX + "card_deal.wav"
		Sfx.CARD_SELECT:
			return DIR_SFX + "card_select.wav"
		Sfx.CARD_PLAY, Sfx.PLAY_CARD:
			return DIR_SFX + "card_play.wav"
		Sfx.CARD_TABLE_HIT:
			return DIR_SFX + "card_table_hit.wav"
		Sfx.CARD_FLIP:
			return DIR_SFX + "card_flip.wav"
		Sfx.CARD_COLLECT:
			return DIR_SFX + "card_collect.wav"
		Sfx.CARD_SHUFFLE:
			return DIR_SFX + "card_shuffle.wav"
		Sfx.TRUCO_CALL, Sfx.SPECIAL:
			return DIR_SFX + "truco_call.wav"
		Sfx.RETRUCO_CALL:
			return DIR_SFX + "retruco_call.wav"
		Sfx.VALE4_CALL:
			return DIR_SFX + "vale4_call.wav"
		Sfx.TRUCO_ACCEPT:
			return DIR_SFX + "truco_accept.wav"
		Sfx.TRUCO_FLEE:
			return DIR_SFX + "truco_flee.wav"
		Sfx.ROUND_WIN:
			return DIR_SFX + "round_win.wav"
		Sfx.ROUND_DRAW:
			return DIR_SFX + "round_draw.wav"
		Sfx.ROUND_LOSE:
			return DIR_SFX + "round_lose.wav"
		Sfx.POINT_GAIN:
			return DIR_SFX + "point_gain.wav"
		Sfx.MATCH_WIN, Sfx.WIN:
			return DIR_SFX + "match_win.wav"
		Sfx.MATCH_LOSE, Sfx.LOSE:
			return DIR_SFX + "match_lose.wav"
		_:
			return ""
