class_name SettingsFacade
extends RefCounted

## Acesso tipado ao autoload SettingsManager (evita Identifier not found em class_name).

static var _test_override: CardHubSettingsStore = null

const ANIMATION_SPEEDS: Array[String] = ["slow", "normal", "fast"]
const BOT_DIFFICULTIES: Array[String] = ["easy", "normal", "hard"]
const BOT_SPEEDS: Array[String] = ["fast", "normal", "slow"]
const HAND_SORTS: Array[String] = ["suit", "rank", "fixed"]
const INTERFACE_SCALES: Array[String] = ["small", "normal", "large"]


static func mgr() -> CardHubSettingsStore:
	if _test_override != null and is_instance_valid(_test_override):
		return _test_override
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return null
	return tree.root.get_node_or_null("/root/SettingsManager") as CardHubSettingsStore


static func S() -> CardHubSettingsStore:
	var m := mgr()
	if m == null:
		## Fallback para testes / reload — cria store isolado em memória
		_test_override = CardHubSettingsStore.new()
		_test_override.load_settings()
		return _test_override
	return m


static func set_test_override(node: CardHubSettingsStore) -> void:
	_test_override = node


static func clear_test_override() -> void:
	_test_override = null


static func get_tween_duration(base_seconds: float) -> float:
	return float(S().get_tween_duration(base_seconds))


static func get_bot_think_range() -> Vector2:
	return S().get_bot_think_range()


static func get_interface_scale_factor() -> float:
	return S().get_interface_scale_factor()


static func try_vibrate(duration_ms: int = 30) -> void:
	S().try_vibrate(duration_ms)
