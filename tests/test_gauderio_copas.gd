@tool
extends McpTestSuite

## Naipe final de Copas (10 cartas) — mesmo padrao visual de Ouros.


func suite_name() -> String:
	return "gauderio_copas"


func setup() -> void:
	var store := CardHubSettingsStore.new()
	SettingsFacade.set_test_override(store)
	store.path_override = "user://cardhub_settings_test_copas.cfg"
	if FileAccess.file_exists(store.get_settings_path()):
		DirAccess.remove_absolute(store.get_settings_path())
	store.reset_to_defaults()
	GauderioCardTextures.apply_match_redraw_preview()


func teardown() -> void:
	var store := SettingsFacade.mgr()
	if store != null and FileAccess.file_exists(store.get_settings_path()):
		DirAccess.remove_absolute(store.get_settings_path())
	SettingsFacade.clear_test_override()
	GauderioCardTextures.apply_match_neutral()


func _card(suit: String, rank: String) -> CardData:
	var c := CardData.new()
	c.setup(suit, rank)
	c.special_type = CardSpecial.NONE
	return c


func test_exactly_ten_final_copas_images() -> void:
	var report := GauderioCardTextures.validate_final_copas()
	assert_true(report["ok"], "missing=%s unexpected=%s" % [str(report["missing"]), str(report["unexpected_89"])])
	assert_eq(report["count"], 10)
	assert_eq(GauderioCardTextures.final_copas_filenames().size(), 10)


func test_copas_ranks_correct_no_eight_nine() -> void:
	var names := GauderioCardTextures.final_copas_filenames()
	for r in ["1", "2", "3", "4", "5", "6", "7", "10", "11", "12"]:
		assert_true(names.has("copas_%s.png" % r))
	assert_false(names.has("copas_8.png"))
	assert_false(names.has("copas_9.png"))
	assert_false(FileAccess.file_exists("res://assets/cards/gauderio/final/copas/copas_8.png"))
	assert_false(FileAccess.file_exists("res://assets/cards/gauderio/final/copas/copas_9.png"))


func test_ten_is_sota_eleven_cavalo_twelve_rei() -> void:
	assert_eq(GauderioCardTextures.rank_file_token(CardRank.SOTA), "10")
	assert_eq(GauderioCardTextures.rank_file_token(CardRank.CAVALO), "11")
	assert_eq(GauderioCardTextures.rank_file_token(CardRank.REI), "12")
	assert_eq(GauderioLabels.full_name(CardRank.SOTA), "Sota")
	assert_eq(GauderioLabels.full_name(CardRank.CAVALO), "Cavalo")
	assert_eq(GauderioLabels.full_name(CardRank.REI), "Rei")
	assert_true(FileAccess.file_exists("res://assets/cards/gauderio/final/copas/copas_10.png"))
	assert_true(FileAccess.file_exists("res://assets/cards/gauderio/final/copas/copas_11.png"))
	assert_true(FileAccess.file_exists("res://assets/cards/gauderio/final/copas/copas_12.png"))


func test_textures_do_not_change_strength() -> void:
	var a := _card(CardSuit.OUROS, CardRank.V7)
	var b := _card(CardSuit.COPAS, CardRank.V3)
	var s := GauderioStrength.strength(a)
	GauderioCardTextures.apply_match_redraw_preview()
	assert_eq(GauderioStrength.strength(a), s)
	assert_true(GauderioStrength.beats(a, b))
	GauderioCardTextures.apply_match_neutral()
	assert_eq(GauderioStrength.strength(a), s)


func test_fallback_for_other_suits() -> void:
	GauderioCardTextures.apply_match_redraw_preview()
	GauderioCardTextures.clear_cache()
	## Copas final existe
	assert_true(GauderioCardTextures.get_face(CardSuit.COPAS, CardRank.V1) != null)
	assert_true(GauderioCardTextures.get_face(CardSuit.COPAS, CardRank.V7) != null)
	assert_true(GauderioCardTextures.get_face(CardSuit.COPAS, CardRank.SOTA) != null)
	## Espadas/Paus sem arte final completa -> null (fallback procedural)
	assert_true(GauderioCardTextures.get_face(CardSuit.PAUS, CardRank.V2) == null)
	assert_true(GauderioCardTextures.get_face(CardSuit.PAUS, CardRank.V3) == null)
	assert_true(GauderioCardTextures.prefers_neutral_procedural())


func test_cache_deduplicates_copas() -> void:
	GauderioCardTextures.clear_cache()
	var t1 := GauderioCardTextures.get_face(CardSuit.COPAS, CardRank.V1)
	var t2 := GauderioCardTextures.get_face(CardSuit.COPAS, CardRank.V1)
	assert_true(t1 != null)
	assert_true(t1 == t2)
	var before := GauderioCardTextures.cache_size()
	GauderioCardTextures.get_face(CardSuit.COPAS, CardRank.V1)
	assert_eq(GauderioCardTextures.cache_size(), before)


func test_ouros_untouched_while_copas_exists() -> void:
	var a := FileAccess.get_md5("res://assets/cards/gauderio/final/ouros/ouros_7.png")
	var b := FileAccess.get_md5("res://assets/cards/gauderio/redraw_ai/ouros_7.png")
	assert_true(a != "")
	assert_eq(a, b)
	assert_true(FileAccess.file_exists("res://assets/cards/gauderio/final/ouros/ouros_1.png"))


func test_match_still_deals_three() -> void:
	var m := GauderioMatch.new()
	m.start_match(GauderioSeats.FORMAT_1V1, 12, 21)
	assert_eq(m.get_hand(GauderioSeats.SEAT_SOUTH).size(), 3)
	assert_eq(m.get_hand(GauderioSeats.SEAT_NORTH).size(), 3)
