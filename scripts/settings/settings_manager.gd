class_name CardHubSettingsStore
extends Node

## Persistência e API central de configurações do CardHub.
## Autoload node name: SettingsManager — não depende de UI.

signal setting_changed(key: String, value: Variant)
signal settings_reloaded()
signal settings_reset()

const SETTINGS_PATH := "user://cardhub_settings.cfg"
const SECTION := "cardhub"

## Override só para testes (não altera path de produção).
var path_override: String = ""

# --- Áudio ---
var master_volume: float = 0.8
var music_volume: float = 0.5
var effects_volume: float = 0.8
var muted: bool = false

# --- Visual ---
var animations_enabled: bool = true
var reduced_motion: bool = false
var reduced_effects: bool = false
var vibration_enabled: bool = true
var animation_speed: String = "normal"

# --- Jogabilidade ---
var bot_difficulty: String = "normal"
var bot_speed: String = "normal"
var show_valid_cards: bool = true
var hand_sort: String = "suit"

# --- Acessibilidade ---
var interface_scale: String = "normal"
var high_contrast: bool = false
var show_suit_names: bool = false

const ANIMATION_SPEEDS: Array[String] = ["slow", "normal", "fast"]
const BOT_DIFFICULTIES: Array[String] = ["easy", "normal", "hard"]
const BOT_SPEEDS: Array[String] = ["fast", "normal", "slow"]
const HAND_SORTS: Array[String] = ["suit", "rank", "fixed"]
const INTERFACE_SCALES: Array[String] = ["small", "normal", "large"]


func _ready() -> void:
	load_settings()


func get_settings_path() -> String:
	if not path_override.is_empty():
		return path_override
	return SETTINGS_PATH


func defaults() -> Dictionary:
	return {
		"master_volume": 0.8,
		"music_volume": 0.5,
		"effects_volume": 0.8,
		"muted": false,
		"animations_enabled": true,
		"reduced_motion": false,
		"reduced_effects": false,
		"vibration_enabled": true,
		"animation_speed": "normal",
		"bot_difficulty": "normal",
		"bot_speed": "normal",
		"show_valid_cards": true,
		"hand_sort": "suit",
		"interface_scale": "normal",
		"high_contrast": false,
		"show_suit_names": false,
	}


func to_dict() -> Dictionary:
	return {
		"master_volume": master_volume,
		"music_volume": music_volume,
		"effects_volume": effects_volume,
		"muted": muted,
		"animations_enabled": animations_enabled,
		"reduced_motion": reduced_motion,
		"reduced_effects": reduced_effects,
		"vibration_enabled": vibration_enabled,
		"animation_speed": animation_speed,
		"bot_difficulty": bot_difficulty,
		"bot_speed": bot_speed,
		"show_valid_cards": show_valid_cards,
		"hand_sort": hand_sort,
		"interface_scale": interface_scale,
		"high_contrast": high_contrast,
		"show_suit_names": show_suit_names,
	}


func apply_dict(data: Dictionary, emit: bool = true) -> void:
	var sanitized := sanitize(data)
	for key in sanitized.keys():
		set(key, sanitized[key])
	if emit:
		settings_reloaded.emit()


func sanitize(data: Dictionary) -> Dictionary:
	var d := defaults()
	for key in d.keys():
		if data.has(key):
			d[key] = data[key]
	d["master_volume"] = clampf(float(d["master_volume"]), 0.0, 1.0)
	d["music_volume"] = clampf(float(d["music_volume"]), 0.0, 1.0)
	d["effects_volume"] = clampf(float(d["effects_volume"]), 0.0, 1.0)
	d["muted"] = _as_bool(d["muted"])
	d["animations_enabled"] = _as_bool(d["animations_enabled"])
	d["reduced_motion"] = _as_bool(d["reduced_motion"])
	d["reduced_effects"] = _as_bool(d["reduced_effects"])
	d["vibration_enabled"] = _as_bool(d["vibration_enabled"])
	d["show_valid_cards"] = _as_bool(d["show_valid_cards"])
	d["high_contrast"] = _as_bool(d["high_contrast"])
	d["show_suit_names"] = _as_bool(d["show_suit_names"])
	d["animation_speed"] = _one_of(str(d["animation_speed"]), ANIMATION_SPEEDS, "normal")
	d["bot_difficulty"] = _one_of(str(d["bot_difficulty"]), BOT_DIFFICULTIES, "normal")
	d["bot_speed"] = _one_of(str(d["bot_speed"]), BOT_SPEEDS, "normal")
	d["hand_sort"] = _one_of(str(d["hand_sort"]), HAND_SORTS, "suit")
	d["interface_scale"] = _one_of(str(d["interface_scale"]), INTERFACE_SCALES, "normal")
	return d


func load_settings() -> void:
	var path := get_settings_path()
	var cfg := ConfigFile.new()
	var err := cfg.load(path)
	if err != OK:
		apply_dict(defaults(), false)
		save_settings()
		settings_reloaded.emit()
		return
	var raw: Dictionary = {}
	for key in defaults().keys():
		if cfg.has_section_key(SECTION, key):
			raw[key] = cfg.get_value(SECTION, key)
	apply_dict(raw, false)
	## Regrava se algum valor inválido foi corrigido
	save_settings()
	settings_reloaded.emit()


func save_settings() -> void:
	var cfg := ConfigFile.new()
	var data := to_dict()
	for key in data.keys():
		cfg.set_value(SECTION, key, data[key])
	cfg.save(get_settings_path())


func reset_to_defaults() -> void:
	apply_dict(defaults(), false)
	save_settings()
	settings_reset.emit()
	settings_reloaded.emit()


func set_value(key: String, value: Variant) -> void:
	if not defaults().has(key):
		return
	var patch: Dictionary = to_dict()
	patch[key] = value
	var sanitized := sanitize(patch)
	var new_val: Variant = sanitized[key]
	if get(key) == new_val:
		return
	set(key, new_val)
	save_settings()
	setting_changed.emit(key, new_val)


func get_animation_duration_scale() -> float:
	if not animations_enabled:
		return 0.0
	if reduced_motion:
		return 0.15
	match animation_speed:
		"slow":
			return 1.6
		"fast":
			return 0.55
		_:
			return 1.0


func get_tween_duration(base_seconds: float) -> float:
	if not animations_enabled:
		return 0.0
	if reduced_motion:
		return minf(base_seconds * 0.15, 0.08)
	return maxf(0.0, base_seconds * get_animation_duration_scale())


func get_bot_think_range() -> Vector2:
	match bot_speed:
		"fast":
			return Vector2(0.25, 0.5)
		"slow":
			return Vector2(1.2, 2.0)
		_:
			return Vector2(0.6, 1.2)


func get_interface_scale_factor() -> float:
	match interface_scale:
		"small":
			return 0.88
		"large":
			return 1.22
		_:
			return 1.0


func try_vibrate(duration_ms: int = 30) -> void:
	if not vibration_enabled:
		return
	if OS.has_feature("mobile"):
		Input.vibrate_handheld(duration_ms)


func _one_of(value: String, allowed: Array[String], fallback: String) -> String:
	if allowed.has(value):
		return value
	return fallback


func _as_bool(value: Variant) -> bool:
	match typeof(value):
		TYPE_BOOL:
			return value
		TYPE_INT, TYPE_FLOAT:
			return float(value) != 0.0
		TYPE_STRING:
			var s := str(value).strip_edges().to_lower()
			return s in ["1", "true", "yes", "on"]
		_:
			return false
