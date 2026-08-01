@tool
extends McpTestSuite

## Naipe final de Ouros (10 cartas) + preservação do 7 aprovado.


func suite_name() -> String:
	return "gauderio_ouros"


func setup() -> void:
	var store := CardHubSettingsStore.new()
	SettingsFacade.set_test_override(store)
	store.path_override = "user://cardhub_settings_test_ouros.cfg"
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


func test_exactly_ten_final_ouros_images() -> void:
	var report := GauderioCardTextures.validate_final_ouros()
	assert_true(report["ok"], "missing=%s unexpected=%s" % [str(report["missing"]), str(report["unexpected_89"])])
	assert_eq(report["count"], 10)
	assert_eq(GauderioCardTextures.final_ouros_filenames().size(), 10)


func test_ouros_ranks_correct_no_eight_nine() -> void:
	var names := GauderioCardTextures.final_ouros_filenames()
	for r in ["1", "2", "3", "4", "5", "6", "7", "10", "11", "12"]:
		assert_true(names.has("ouros_%s.png" % r))
	assert_false(names.has("ouros_8.png"))
	assert_false(names.has("ouros_9.png"))
	assert_false(FileAccess.file_exists("res://assets/cards/gauderio/final/ouros/ouros_8.png"))
	assert_false(FileAccess.file_exists("res://assets/cards/gauderio/final/ouros/ouros_9.png"))


func test_approved_ouros_7_not_altered() -> void:
	var a := FileAccess.get_md5("res://assets/cards/gauderio/final/ouros/ouros_7.png")
	var b := FileAccess.get_md5("res://assets/cards/gauderio/redraw_ai/ouros_7.png")
	assert_true(a != "")
	assert_eq(a, b)


func test_ten_is_sota_eleven_cavalo_twelve_rei() -> void:
	assert_eq(GauderioCardTextures.rank_file_token(CardRank.SOTA), "10")
	assert_eq(GauderioCardTextures.rank_file_token(CardRank.CAVALO), "11")
	assert_eq(GauderioCardTextures.rank_file_token(CardRank.REI), "12")
	assert_eq(GauderioLabels.full_name(CardRank.SOTA), "Sota")
	assert_eq(GauderioLabels.full_name(CardRank.CAVALO), "Cavalo")
	assert_eq(GauderioLabels.full_name(CardRank.REI), "Rei")
	assert_true(FileAccess.file_exists("res://assets/cards/gauderio/final/ouros/ouros_10.png"))
	assert_true(FileAccess.file_exists("res://assets/cards/gauderio/final/ouros/ouros_11.png"))
	assert_true(FileAccess.file_exists("res://assets/cards/gauderio/final/ouros/ouros_12.png"))


func test_textures_do_not_change_strength() -> void:
	var a := _card(CardSuit.OUROS, CardRank.V7)
	var b := _card(CardSuit.COPAS, CardRank.V3)
	var s := GauderioStrength.strength(a)
	GauderioCardTextures.apply_match_redraw_preview()
	assert_eq(GauderioStrength.strength(a), s)
	assert_true(GauderioStrength.beats(a, b))
	GauderioCardTextures.apply_match_neutral()
	assert_eq(GauderioStrength.strength(a), s)


func test_ouros_7_is_still_manilha() -> void:
	var c := _card(CardSuit.OUROS, CardRank.V7)
	assert_true(GauderioStrength.is_manilha(c))
	assert_eq(GauderioStrength.manilha_tier(c), 1)
	assert_eq(GauderioStrength.strength(c), 101)


func test_fallback_for_other_suits() -> void:
	GauderioCardTextures.apply_match_redraw_preview()
	GauderioCardTextures.clear_cache()
	## Ouros final existe
	assert_true(GauderioCardTextures.get_face(CardSuit.OUROS, CardRank.V1) != null)
	## Paus 2 sem arte final/piloto → null (fallback procedural)
	assert_true(GauderioCardTextures.get_face(CardSuit.PAUS, CardRank.V2) == null)
	assert_true(GauderioCardTextures.prefers_neutral_procedural())


func test_cache_deduplicates_ouros() -> void:
	GauderioCardTextures.clear_cache()
	var t1 := GauderioCardTextures.get_face(CardSuit.OUROS, CardRank.V7)
	var t2 := GauderioCardTextures.get_face(CardSuit.OUROS, CardRank.V7)
	assert_true(t1 != null)
	assert_true(t1 == t2)
	var before := GauderioCardTextures.cache_size()
	GauderioCardTextures.get_face(CardSuit.OUROS, CardRank.V7)
	assert_eq(GauderioCardTextures.cache_size(), before)


func test_match_still_deals_three() -> void:
	var m := GauderioMatch.new()
	m.start_match(GauderioSeats.FORMAT_1V1, 12, 21)
	assert_eq(m.get_hand(GauderioSeats.SEAT_SOUTH).size(), 3)
	assert_eq(m.get_hand(GauderioSeats.SEAT_NORTH).size(), 3)
