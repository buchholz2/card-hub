@tool
extends McpTestSuite

## Texturas Tatú/CardHub + fallback procedural.


func suite_name() -> String:
	return "gauderio_assets"


func setup() -> void:
	var store := CardHubSettingsStore.new()
	SettingsFacade.set_test_override(store)
	store.path_override = "user://cardhub_settings_test_assets.cfg"
	if FileAccess.file_exists(store.get_settings_path()):
		DirAccess.remove_absolute(store.get_settings_path())
	store.reset_to_defaults()
	GauderioCardTextures.use_sprites = true
	GauderioCardTextures.art_pack = "tatu"
	GauderioCardTextures.clear_cache()


func teardown() -> void:
	var store := SettingsFacade.mgr()
	if store != null and FileAccess.file_exists(store.get_settings_path()):
		DirAccess.remove_absolute(store.get_settings_path())
	SettingsFacade.clear_test_override()
	GauderioCardTextures.use_sprites = true
	GauderioCardTextures.art_pack = "pilot_v2"
	GauderioCardTextures.set_pilot_style("b")
	GauderioCardTextures.clear_cache()


func _card(suit: String, rank: String) -> CardData:
	var c := CardData.new()
	c.setup(suit, rank)
	c.special_type = CardSpecial.NONE
	return c


func test_forty_adapted_images_exist() -> void:
	var names := GauderioCardTextures.all_expected_filenames()
	assert_eq(names.size(), 40)
	var seen: Dictionary = {}
	for n in names:
		assert_false(seen.has(n))
		seen[n] = true
		var path := GauderioCardTextures.DIR_CARDHUB + n
		assert_true(FileAccess.file_exists(path), path)


func test_no_missing_or_duplicate_mapping() -> void:
	var report := GauderioCardTextures.validate_deck_files(true)
	assert_true(report["ok"])
	assert_false(report["duplicates"])
	assert_eq((report["missing"] as PackedStringArray).size(), 0)


func test_face_numbers_and_names() -> void:
	assert_eq(GauderioCardTextures.rank_file_token(CardRank.SOTA), "10")
	assert_eq(GauderioCardTextures.rank_file_token(CardRank.CAVALO), "11")
	assert_eq(GauderioCardTextures.rank_file_token(CardRank.REI), "12")
	assert_eq(GauderioLabels.face_number(CardRank.SOTA), "10")
	assert_eq(GauderioLabels.face_number(CardRank.CAVALO), "11")
	assert_eq(GauderioLabels.face_number(CardRank.REI), "12")


func test_texture_does_not_change_strength() -> void:
	var a := _card(CardSuit.ESPADAS, CardRank.V1)
	var b := _card(CardSuit.OUROS, CardRank.V7)
	var s := GauderioStrength.strength(a)
	GauderioCardTextures.use_sprites = true
	assert_eq(GauderioStrength.strength(a), s)
	assert_true(GauderioStrength.beats(a, b))
	GauderioCardTextures.use_sprites = false
	assert_eq(GauderioStrength.strength(a), s)


func test_procedural_fallback_flag() -> void:
	GauderioCardTextures.use_sprites = false
	assert_true(GauderioCardTextures.get_face(CardSuit.COPAS, CardRank.SOTA) == null)
	GauderioCardTextures.use_sprites = true


func test_cache_deduplicates() -> void:
	GauderioCardTextures.clear_cache()
	var t1 := GauderioCardTextures.get_face(CardSuit.ESPADAS, CardRank.V1, true)
	var t2 := GauderioCardTextures.get_face(CardSuit.ESPADAS, CardRank.V1, true)
	## Pode ser null se ainda não importado no editor; cache size ainda deve crescer só 1x quando load ok
	if t1 != null:
		assert_true(t1 == t2)
		assert_eq(GauderioCardTextures.cache_size(), 1)
	var before := GauderioCardTextures.cache_size()
	GauderioCardTextures.get_face(CardSuit.ESPADAS, CardRank.V1, true)
	assert_eq(GauderioCardTextures.cache_size(), before)


func test_high_contrast_setting_still_works() -> void:
	SettingsFacade.S().set_value("high_contrast", true)
	assert_true(CardHubTheme.is_high_contrast())
	SettingsFacade.S().set_value("high_contrast", false)
	assert_false(CardHubTheme.is_high_contrast())


func test_backs_exist_and_symmetric_files() -> void:
	assert_true(FileAccess.file_exists("res://assets/cards/gauderio/backs/back_a.png"))
	assert_true(FileAccess.file_exists("res://assets/cards/gauderio/backs/back_b.png"))
	assert_true(FileAccess.file_exists("res://assets/cards/gauderio/cardhub/back_a.png"))


func test_license_and_source_docs() -> void:
	assert_true(FileAccess.file_exists("res://assets/cards/sources/tatu_cc0/LICENSE.txt"))
	assert_true(FileAccess.file_exists("res://assets/cards/sources/tatu_cc0/SOURCE.md"))
	assert_true(FileAccess.file_exists("res://docs/CARD_ASSET_RESEARCH.md"))
	var lic := FileAccess.get_file_as_string("res://assets/cards/sources/tatu_cc0/LICENSE.txt")
	assert_true(lic.find("CC0") >= 0)
	var research := FileAccess.get_file_as_string("res://docs/CARD_ASSET_RESEARCH.md")
	assert_true(research.find("Cartas Tatú") >= 0)
	assert_true(research.find("CC0") >= 0)


func test_offline_source_present() -> void:
	## Jogo não precisa de rede: folha e recortes locais
	assert_true(FileAccess.file_exists("res://assets/cards/sources/tatu_cc0/Cartas_Tatu.png"))
	assert_true(FileAccess.file_exists("res://assets/cards/gauderio/tatu_opt/espadas_1.png"))
	assert_true(FileAccess.file_exists("res://assets/cards/gauderio/cardhub/espadas_1.png"))
