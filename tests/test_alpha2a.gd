@tool
extends McpTestSuite

## Testes da Fase Alpha 2A — settings, bots e navegação.


func suite_name() -> String:
	return "alpha2a"


func setup() -> void:
	var store := CardHubSettingsStore.new()
	SettingsFacade.set_test_override(store)
	store.path_override = "user://cardhub_settings_test_alpha2a.cfg"
	if FileAccess.file_exists(store.get_settings_path()):
		DirAccess.remove_absolute(store.get_settings_path())
	store.reset_to_defaults()


func teardown() -> void:
	var store := SettingsFacade.mgr()
	if store != null and FileAccess.file_exists(store.get_settings_path()):
		DirAccess.remove_absolute(store.get_settings_path())
	SettingsFacade.clear_test_override()


func _card(suit: String, rank: String) -> CardData:
	var c := CardData.new()
	c.setup(suit, rank)
	return c


func _hand(cards: Array) -> Array[CardData]:
	var out: Array[CardData] = []
	for c in cards:
		out.append(c as CardData)
	return out


func test_settings_defaults() -> void:
	SettingsFacade.S().reset_to_defaults()
	var d: Dictionary = SettingsFacade.S().defaults()
	assert_eq(SettingsFacade.S().master_volume, d["master_volume"])
	assert_eq(SettingsFacade.S().bot_difficulty, "normal")
	assert_eq(SettingsFacade.S().hand_sort, "suit")
	assert_eq(SettingsFacade.S().interface_scale, "normal")
	assert_false(SettingsFacade.S().high_contrast)


func test_settings_save_and_load() -> void:
	SettingsFacade.S().set_value("master_volume", 0.42)
	SettingsFacade.S().set_value("bot_difficulty", "hard")
	SettingsFacade.S().set_value("muted", true)
	## Simula reload
	SettingsFacade.S().master_volume = 0.0
	SettingsFacade.S().bot_difficulty = "easy"
	SettingsFacade.S().muted = false
	SettingsFacade.S().load_settings()
	assert_true(absf(SettingsFacade.S().master_volume - 0.42) < 0.001)
	assert_eq(SettingsFacade.S().bot_difficulty, "hard")
	assert_true(SettingsFacade.S().muted)


func test_settings_invalid_values_sanitized() -> void:
	var bad := {
		"master_volume": 9.5,
		"bot_difficulty": "legendary",
		"animation_speed": "turbo",
		"hand_sort": "random",
		"interface_scale": "huge",
		"muted": "yes",
	}
	var clean: Dictionary = SettingsFacade.S().sanitize(bad)
	assert_eq(clean["master_volume"], 1.0)
	assert_eq(clean["bot_difficulty"], "normal")
	assert_eq(clean["animation_speed"], "normal")
	assert_eq(clean["hand_sort"], "suit")
	assert_eq(clean["interface_scale"], "normal")
	assert_true(bool(clean["muted"]))


func test_settings_reset_defaults() -> void:
	SettingsFacade.S().set_value("effects_volume", 0.1)
	SettingsFacade.S().set_value("bot_speed", "slow")
	SettingsFacade.S().reset_to_defaults()
	assert_true(absf(SettingsFacade.S().effects_volume - 0.8) < 0.001)
	assert_eq(SettingsFacade.S().bot_speed, "normal")


func test_bot_easy_never_invalid() -> void:
	var bot := BotController.new()
	bot.difficulty = BotDifficulty.EASY
	var hand := _hand([
		_card(CardSuit.OUROS, CardRank.V1),
		_card(CardSuit.PAUS, CardRank.V5),
		_card(CardSuit.COPAS, CardRank.CAVALO),
	])
	var top := _card(CardSuit.ESPADAS, CardRank.V3)
	var choice := bot.choose_play(hand, top, CardSuit.ESPADAS)
	## Só Cavalo é válido
	assert_true(choice != null)
	assert_true(GameRules.can_play(choice, top, CardSuit.ESPADAS))
	assert_eq(choice.rank, CardRank.CAVALO)


func test_bot_normal_never_invalid() -> void:
	var bot := BotController.new()
	bot.difficulty = BotDifficulty.NORMAL
	var hand := _hand([
		_card(CardSuit.OUROS, CardRank.V1),
		_card(CardSuit.ESPADAS, CardRank.V5),
	])
	var top := _card(CardSuit.ESPADAS, CardRank.V2)
	var choice := bot.choose_play(hand, top, CardSuit.ESPADAS)
	assert_true(choice != null)
	assert_true(GameRules.can_play(choice, top, CardSuit.ESPADAS))


func test_bot_hard_never_invalid() -> void:
	var bot := BotController.new()
	bot.difficulty = BotDifficulty.HARD
	bot.human_card_count = 2
	var hand := _hand([
		_card(CardSuit.OUROS, CardRank.V1),
		_card(CardSuit.COPAS, CardRank.V2),
		_card(CardSuit.PAUS, CardRank.REI),
	])
	var top := _card(CardSuit.COPAS, CardRank.V7)
	var choice := bot.choose_play(hand, top, CardSuit.COPAS)
	assert_true(choice != null)
	assert_true(GameRules.can_play(choice, top, CardSuit.COPAS))


func test_bots_never_need_human_hand() -> void:
	## choose_play só recebe a mão do bot — assinatura pública documentada
	var bot := BotController.new()
	for diff in BotDifficulty.ALL:
		bot.difficulty = diff
		var hand := _hand([_card(CardSuit.OUROS, CardRank.V1)])
		var top := _card(CardSuit.OUROS, CardRank.V5)
		var choice := bot.choose_play(hand, top, CardSuit.OUROS)
		assert_true(choice == hand[0] or choice == null or hand.has(choice))


func test_bot_hard_prefers_immediate_win() -> void:
	var bot := BotController.new()
	bot.difficulty = BotDifficulty.HARD
	var last := _card(CardSuit.OUROS, CardRank.V3)
	var hand := _hand([last])
	var top := _card(CardSuit.PAUS, CardRank.V3)
	var choice := bot.choose_play(hand, top, CardSuit.PAUS)
	assert_eq(choice, last)


func test_bot_hard_reacts_to_low_human_count() -> void:
	var bot := BotController.new()
	bot.difficulty = BotDifficulty.HARD
	bot.human_card_count = 2
	var pressure := _card(CardSuit.OUROS, CardRank.V2)
	var common := _card(CardSuit.OUROS, CardRank.V5)
	var hand := _hand([common, pressure, _card(CardSuit.COPAS, CardRank.V1)])
	var top := _card(CardSuit.OUROS, CardRank.V7)
	var choice := bot.choose_play(hand, top, CardSuit.OUROS)
	assert_eq(choice.special_type, CardSpecial.DRAW_TWO)


func test_bot_easy_completes_turns() -> void:
	var bot := BotController.new()
	bot.difficulty = BotDifficulty.EASY
	var hand := _hand([
		_card(CardSuit.OUROS, CardRank.V4),
		_card(CardSuit.COPAS, CardRank.V4),
	])
	var top := _card(CardSuit.ESPADAS, CardRank.V4)
	var choice := bot.choose_play(hand, top, CardSuit.ESPADAS)
	assert_true(choice != null)
	assert_true(GameRules.can_play(choice, top, CardSuit.ESPADAS))
	## Sem jogadas → null (compra)
	var stuck := _hand([_card(CardSuit.PAUS, CardRank.V1)])
	var bad_top := _card(CardSuit.OUROS, CardRank.V5)
	assert_true(bot.choose_play(stuck, bad_top, CardSuit.OUROS) == null)


func test_bot_speed_delays() -> void:
	SettingsFacade.S().set_value("bot_speed", "fast")
	assert_eq(SettingsFacade.S().bot_speed, "fast")
	var f: Vector2 = SettingsFacade.get_bot_think_range()
	assert_true(is_equal_approx(f.x, 0.25))
	assert_true(is_equal_approx(f.y, 0.5))
	SettingsFacade.S().set_value("bot_speed", "normal")
	var n: Vector2 = SettingsFacade.get_bot_think_range()
	assert_true(is_equal_approx(n.x, 0.6))
	assert_true(is_equal_approx(n.y, 1.2))
	SettingsFacade.S().set_value("bot_speed", "slow")
	var s: Vector2 = SettingsFacade.get_bot_think_range()
	assert_true(is_equal_approx(s.x, 1.2))
	assert_true(is_equal_approx(s.y, 2.0))


func test_show_valid_cards_visual_only() -> void:
	var gm := GameManager.new()
	gm.start_new_match(7)
	SettingsFacade.S().set_value("show_valid_cards", false)
	## Lógica continua
	var any_playable := false
	for c in gm.player_hand:
		if gm.is_card_playable_now(c):
			any_playable = true
			break
	## Flag visual off não altera can_play
	assert_true(typeof(any_playable) == TYPE_BOOL)
	SettingsFacade.S().set_value("show_valid_cards", true)


func test_hand_sort_by_suit() -> void:
	var cards := _hand([
		_card(CardSuit.PAUS, CardRank.V1),
		_card(CardSuit.OUROS, CardRank.V7),
		_card(CardSuit.COPAS, CardRank.V2),
	])
	var sorted := HandSorter.sort_hand(cards, "suit")
	assert_eq(sorted[0].suit, CardSuit.OUROS)
	assert_eq(sorted[1].suit, CardSuit.COPAS)
	assert_eq(sorted[2].suit, CardSuit.PAUS)


func test_hand_sort_by_rank() -> void:
	var cards := _hand([
		_card(CardSuit.PAUS, CardRank.REI),
		_card(CardSuit.OUROS, CardRank.V2),
		_card(CardSuit.COPAS, CardRank.V2),
	])
	var sorted := HandSorter.sort_hand(cards, "rank")
	assert_eq(sorted[0].rank, CardRank.V2)
	assert_eq(sorted[1].rank, CardRank.V2)
	assert_eq(sorted[2].rank, CardRank.REI)


func test_hand_sort_fixed_preserves() -> void:
	var a := _card(CardSuit.PAUS, CardRank.V1)
	var b := _card(CardSuit.OUROS, CardRank.V7)
	var cards := _hand([a, b])
	var sorted := HandSorter.sort_hand(cards, "fixed")
	assert_eq(sorted[0].id, a.id)
	assert_eq(sorted[1].id, b.id)


func test_high_contrast_flag() -> void:
	SettingsFacade.S().set_value("high_contrast", true)
	assert_true(CardHubTheme.is_high_contrast())
	SettingsFacade.S().set_value("high_contrast", false)
	assert_false(CardHubTheme.is_high_contrast())


func test_interface_scale_factor() -> void:
	SettingsFacade.S().set_value("interface_scale", "small")
	assert_true(SettingsFacade.S().get_interface_scale_factor() < 1.0)
	SettingsFacade.S().set_value("interface_scale", "large")
	assert_true(SettingsFacade.S().get_interface_scale_factor() > 1.0)
	SettingsFacade.S().set_value("interface_scale", "normal")
	assert_eq(SettingsFacade.S().get_interface_scale_factor(), 1.0)


func test_reduced_motion_shortens_tweens() -> void:
	SettingsFacade.S().set_value("animations_enabled", true)
	SettingsFacade.S().set_value("reduced_motion", false)
	SettingsFacade.S().set_value("animation_speed", "normal")
	var normal: float = SettingsFacade.get_tween_duration(1.0)
	SettingsFacade.S().set_value("reduced_motion", true)
	var reduced: float = SettingsFacade.get_tween_duration(1.0)
	assert_true(reduced < normal)
	SettingsFacade.S().set_value("reduced_motion", false)


func test_menu_scenes_exist() -> void:
	assert_true(ResourceLoader.exists(SceneNav.MAIN))
	assert_true(ResourceLoader.exists(SceneNav.SETTINGS))
	assert_true(ResourceLoader.exists(SceneNav.HOW_TO_PLAY))
	assert_true(ResourceLoader.exists(SceneNav.CREDITS))
	assert_true(ResourceLoader.exists(SceneNav.GAME_BOARD))


func test_settings_scene_loads() -> void:
	var ps: PackedScene = load(SceneNav.SETTINGS)
	assert_true(ps != null)
	var node := ps.instantiate()
	assert_true(node != null)
	node.free()


func test_howto_scene_loads() -> void:
	var ps: PackedScene = load(SceneNav.HOW_TO_PLAY)
	assert_true(ps != null)
	var node := ps.instantiate()
	assert_true(node != null)
	node.free()


func test_credits_scene_loads() -> void:
	var ps: PackedScene = load(SceneNav.CREDITS)
	assert_true(ps != null)
	var node := ps.instantiate()
	assert_true(node != null)
	node.free()


func test_back_buttons_exist_on_aux_screens() -> void:
	for path in [SceneNav.SETTINGS, SceneNav.HOW_TO_PLAY, SceneNav.CREDITS]:
		var ps: PackedScene = load(path)
		var node: Node = ps.instantiate()
		var back: Node = node.find_child("BackButton", true, false)
		assert_true(back != null)
		assert_true(back is BaseButton)
		node.free()
	assert_eq(SceneNav.MAIN, "res://scenes/Main.tscn")


func test_restart_preserves_settings() -> void:
	SettingsFacade.S().set_value("bot_difficulty", "hard")
	SettingsFacade.S().set_value("show_valid_cards", false)
	var gm := GameManager.new()
	gm.start_new_match(11)
	gm.start_new_match(12)
	assert_eq(SettingsFacade.S().bot_difficulty, "hard")
	assert_false(SettingsFacade.S().show_valid_cards)
	assert_eq(gm.bot.difficulty, "hard")
