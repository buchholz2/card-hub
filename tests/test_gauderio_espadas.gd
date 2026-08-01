@tool
extends McpTestSuite

## Naipe final de Espadas (10 cartas) — layout das reference_crops.


func suite_name() -> String:
	return "gauderio_espadas"


func setup() -> void:
	var store := CardHubSettingsStore.new()
	SettingsFacade.set_test_override(store)
	store.path_override = "user://cardhub_settings_test_espadas.cfg"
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


func test_exactly_ten_final_espadas_images() -> void:
	var report := GauderioCardTextures.validate_final_espadas()
	assert_true(report["ok"], "missing=%s unexpected=%s" % [str(report["missing"]), str(report["unexpected_89"])])
	assert_eq(report["count"], 10)
	assert_eq(GauderioCardTextures.final_espadas_filenames().size(), 10)


func test_espadas_ranks_correct_no_eight_nine() -> void:
	var names := GauderioCardTextures.final_espadas_filenames()
	for r in ["1", "2", "3", "4", "5", "6", "7", "10", "11", "12"]:
		assert_true(names.has("espadas_%s.png" % r))
	assert_false(names.has("espadas_8.png"))
	assert_false(names.has("espadas_9.png"))
	assert_false(FileAccess.file_exists("res://assets/cards/gauderio/final/espadas/espadas_8.png"))
	assert_false(FileAccess.file_exists("res://assets/cards/gauderio/final/espadas/espadas_9.png"))


func test_ten_is_sota_eleven_cavalo_twelve_rei() -> void:
	assert_eq(GauderioCardTextures.rank_file_token(CardRank.SOTA), "10")
	assert_eq(GauderioCardTextures.rank_file_token(CardRank.CAVALO), "11")
	assert_eq(GauderioCardTextures.rank_file_token(CardRank.REI), "12")
	assert_eq(GauderioLabels.full_name(CardRank.SOTA), "Sota")
	assert_eq(GauderioLabels.full_name(CardRank.CAVALO), "Cavalo")
	assert_eq(GauderioLabels.full_name(CardRank.REI), "Rei")
	assert_true(FileAccess.file_exists("res://assets/cards/gauderio/final/espadas/espadas_10.png"))
	assert_true(FileAccess.file_exists("res://assets/cards/gauderio/final/espadas/espadas_11.png"))
	assert_true(FileAccess.file_exists("res://assets/cards/gauderio/final/espadas/espadas_12.png"))


func test_textures_do_not_change_strength() -> void:
	var a := _card(CardSuit.ESPADAS, CardRank.V1)
	var b := _card(CardSuit.COPAS, CardRank.V3)
	var s := GauderioStrength.strength(a)
	GauderioCardTextures.apply_match_redraw_preview()
	assert_eq(GauderioStrength.strength(a), s)
	assert_true(GauderioStrength.beats(a, b))
	GauderioCardTextures.apply_match_neutral()
	assert_eq(GauderioStrength.strength(a), s)


func test_numeric_composition_follows_reference_crops() -> void:
	var report := GauderioCardTextures.validate_espadas_layouts_vs_crops()
	assert_true(
		report["ok"],
		"final=%s crops=%s counts=%s manifest=%s"
		% [str(report["missing_final"]), str(report["missing_crops"]), str(report["bad_counts"]), str(report["manifest_ok"])]
	)
	## Orientacoes-chave do manifesto (3 e 7 nao sao genericos)
	var f := FileAccess.open("res://assets/cards/gauderio/final/espadas/source/layout_manifest.json", FileAccess.READ)
	var data: Dictionary = JSON.parse_string(f.get_as_text())
	f.close()
	var o3: Array = data["orientations"]["3"]
	var o7: Array = data["orientations"]["7"]
	assert_eq(str(o3[0]), "up")
	assert_eq(str(o3[1]), "down")
	assert_eq(str(o3[2]), "up")
	assert_eq(str(o7[3]), "left")


func test_fallback_for_other_suits() -> void:
	GauderioCardTextures.apply_match_redraw_preview()
	GauderioCardTextures.clear_cache()
	assert_true(GauderioCardTextures.get_face(CardSuit.ESPADAS, CardRank.V1) != null)
	assert_true(GauderioCardTextures.get_face(CardSuit.ESPADAS, CardRank.V7) != null)
	assert_true(GauderioCardTextures.get_face(CardSuit.ESPADAS, CardRank.SOTA) != null)
	## Paus ainda sem naipe final completo -> fallback procedural
	assert_true(GauderioCardTextures.get_face(CardSuit.PAUS, CardRank.V2) == null)
	assert_true(GauderioCardTextures.get_face(CardSuit.PAUS, CardRank.V3) == null)
	assert_true(GauderioCardTextures.prefers_neutral_procedural())


func test_ouros_and_copas_untouched() -> void:
	var a := FileAccess.get_md5("res://assets/cards/gauderio/final/ouros/ouros_7.png")
	var b := FileAccess.get_md5("res://assets/cards/gauderio/redraw_ai/ouros_7.png")
	assert_true(a != "")
	assert_eq(a, b)
	assert_true(FileAccess.file_exists("res://assets/cards/gauderio/final/copas/copas_3.png"))
	assert_true(FileAccess.file_exists("res://assets/cards/gauderio/final/copas/copas_7.png"))


func test_match_still_deals_three() -> void:
	var m := GauderioMatch.new()
	m.start_match(GauderioSeats.FORMAT_1V1, 12, 21)
	assert_eq(m.get_hand(GauderioSeats.SEAT_SOUTH).size(), 3)
	assert_eq(m.get_hand(GauderioSeats.SEAT_NORTH).size(), 3)
