@tool
extends McpTestSuite

## Correção pontual de layout: Copas 6, Copas 7, Ouros 3.
## Contagens validadas em layout_fix_validation.json; 27 demais cartas por SHA-256.


func suite_name() -> String:
	return "gauderio_layout_fix"


func setup() -> void:
	var store := CardHubSettingsStore.new()
	SettingsFacade.set_test_override(store)
	store.path_override = "user://cardhub_settings_test_layout_fix.cfg"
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


func _load_validation() -> Dictionary:
	var path := "res://assets/cards/gauderio/layout_fix_validation.json"
	assert_true(FileAccess.file_exists(path), "missing layout_fix_validation.json")
	var f := FileAccess.open(path, FileAccess.READ)
	var data: Variant = JSON.parse_string(f.get_as_text())
	assert_true(data is Dictionary)
	return data


func _sha256(path: String) -> String:
	return FileAccess.get_sha256(path).to_upper()


func test_copas_6_has_exactly_six_chalices() -> void:
	var data := _load_validation()
	var fixed: Dictionary = data["fixed"]
	assert_eq(int(fixed["copas_6"]["count"]), 6)
	var path := "res://assets/cards/gauderio/final/copas/copas_6.png"
	assert_true(FileAccess.file_exists(path))
	assert_eq(_sha256(path), str(fixed["copas_6"]["sha256"]))


func test_copas_7_has_exactly_seven_chalices() -> void:
	var data := _load_validation()
	var fixed: Dictionary = data["fixed"]
	assert_eq(int(fixed["copas_7"]["count"]), 7)
	var path := "res://assets/cards/gauderio/final/copas/copas_7.png"
	assert_true(FileAccess.file_exists(path))
	assert_eq(_sha256(path), str(fixed["copas_7"]["sha256"]))


func test_ouros_3_has_exactly_three_coins() -> void:
	var data := _load_validation()
	var fixed: Dictionary = data["fixed"]
	assert_eq(int(fixed["ouros_3"]["count"]), 3)
	var path := "res://assets/cards/gauderio/final/ouros/ouros_3.png"
	assert_true(FileAccess.file_exists(path))
	assert_eq(_sha256(path), str(fixed["ouros_3"]["sha256"]))


func test_layout_fix_does_not_change_strength_or_data() -> void:
	var o3 := _card(CardSuit.OUROS, CardRank.V3)
	var c6 := _card(CardSuit.COPAS, CardRank.V6)
	var c7 := _card(CardSuit.COPAS, CardRank.V7)
	var s_o3 := GauderioStrength.strength(o3)
	var s_c6 := GauderioStrength.strength(c6)
	var s_c7 := GauderioStrength.strength(c7)
	GauderioCardTextures.apply_match_redraw_preview()
	GauderioCardTextures.clear_cache()
	assert_eq(GauderioStrength.strength(o3), s_o3)
	assert_eq(GauderioStrength.strength(c6), s_c6)
	assert_eq(GauderioStrength.strength(c7), s_c7)
	assert_eq(o3.suit, CardSuit.OUROS)
	assert_eq(o3.rank, CardRank.V3)
	assert_eq(c6.suit, CardSuit.COPAS)
	assert_eq(c6.rank, CardRank.V6)
	assert_eq(c7.rank, CardRank.V7)


func test_other_cards_keep_same_hash() -> void:
	var data := _load_validation()
	var preserve: Array = data["preserve"]
	## Todas exceto Copas 6 e Copas 7 (Ouros 3 aprovado incluso)
	assert_eq(preserve.size(), 28)
	for item in preserve:
		var file: String = item["file"]
		var expect: String = item["sha256"]
		var suit := file.split("_")[0]
		var path := "res://assets/cards/gauderio/final/%s/%s.png" % [suit, file]
		assert_true(FileAccess.file_exists(path), path)
		assert_eq(_sha256(path), expect, "hash drift on %s" % file)
		assert_false(file == "copas_6")
		assert_false(file == "copas_7")


func test_match_still_deals_three_cards() -> void:
	var m := GauderioMatch.new()
	m.start_match(GauderioSeats.FORMAT_1V1, 12, 21)
	assert_eq(m.get_hand(GauderioSeats.SEAT_SOUTH).size(), 3)
	assert_eq(m.get_hand(GauderioSeats.SEAT_NORTH).size(), 3)
