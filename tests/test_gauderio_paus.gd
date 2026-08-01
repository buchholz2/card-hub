@tool
extends McpTestSuite

## Naipe final de Paus (10 cartas) — crops bastos_* + pasta final/paus.


func suite_name() -> String:
	return "gauderio_paus"


func setup() -> void:
	var store := CardHubSettingsStore.new()
	SettingsFacade.set_test_override(store)
	store.path_override = "user://cardhub_settings_test_paus.cfg"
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


func test_exactly_ten_final_paus_images() -> void:
	var report := GauderioCardTextures.validate_final_paus()
	assert_true(report["ok"], "missing=%s unexpected=%s" % [str(report["missing"]), str(report["unexpected_89"])])
	assert_eq(report["count"], 10)
	assert_eq(GauderioCardTextures.final_paus_filenames().size(), 10)


func test_paus_ranks_correct_no_eight_nine() -> void:
	var names := GauderioCardTextures.final_paus_filenames()
	for r in ["1", "2", "3", "4", "5", "6", "7", "10", "11", "12"]:
		assert_true(names.has("paus_%s.png" % r))
	assert_false(names.has("paus_8.png"))
	assert_false(names.has("paus_9.png"))
	assert_false(FileAccess.file_exists("res://assets/cards/gauderio/final/paus/paus_8.png"))
	assert_false(FileAccess.file_exists("res://assets/cards/gauderio/final/paus/paus_9.png"))


func test_ten_is_sota_eleven_cavalo_twelve_rei() -> void:
	assert_eq(GauderioCardTextures.rank_file_token(CardRank.SOTA), "10")
	assert_eq(GauderioCardTextures.rank_file_token(CardRank.CAVALO), "11")
	assert_eq(GauderioCardTextures.rank_file_token(CardRank.REI), "12")
	assert_true(FileAccess.file_exists("res://assets/cards/gauderio/final/paus/paus_10.png"))
	assert_true(FileAccess.file_exists("res://assets/cards/gauderio/final/paus/paus_11.png"))
	assert_true(FileAccess.file_exists("res://assets/cards/gauderio/final/paus/paus_12.png"))


func test_textures_do_not_change_strength() -> void:
	var a := _card(CardSuit.PAUS, CardRank.V1)
	var b := _card(CardSuit.COPAS, CardRank.V3)
	var s := GauderioStrength.strength(a)
	GauderioCardTextures.apply_match_redraw_preview()
	assert_eq(GauderioStrength.strength(a), s)
	assert_true(GauderioStrength.beats(a, b))
	GauderioCardTextures.apply_match_neutral()
	assert_eq(GauderioStrength.strength(a), s)


func test_numeric_composition_follows_reference_crops() -> void:
	var report := GauderioCardTextures.validate_paus_layouts_vs_crops()
	assert_true(
		report["ok"],
		"final=%s crops=%s counts=%s manifest=%s"
		% [str(report["missing_final"]), str(report["missing_crops"]), str(report["bad_counts"]), str(report["manifest_ok"])]
	)


func test_final_path_uses_paus_not_bastos() -> void:
	var p := GauderioCardTextures.final_face_path(CardSuit.PAUS, CardRank.V7)
	assert_true(p.contains("/paus/paus_7.png"), p)
	assert_false(p.contains("/bastos/"))


func test_cache_no_duplicates_on_repeat_load() -> void:
	GauderioCardTextures.clear_cache()
	GauderioCardTextures.apply_match_redraw_preview()
	var t1 := GauderioCardTextures.get_face(CardSuit.PAUS, CardRank.V1)
	var t2 := GauderioCardTextures.get_face(CardSuit.PAUS, CardRank.V1)
	assert_true(t1 != null)
	assert_eq(t1, t2)
	var before := GauderioCardTextures.cache_size()
	GauderioCardTextures.get_face(CardSuit.PAUS, CardRank.V1)
	assert_eq(GauderioCardTextures.cache_size(), before)


func test_paus_one_is_manilha() -> void:
	var c := _card(CardSuit.PAUS, CardRank.V1)
	assert_true(GauderioStrength.is_manilha(c))
	assert_eq(GauderioStrength.manilha_tier(c), 3)
