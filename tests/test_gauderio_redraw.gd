@tool
extends McpTestSuite

## Recortes de referência + piloto redraw_ai (IA de imagem).


func suite_name() -> String:
	return "gauderio_redraw"


func setup() -> void:
	var store := CardHubSettingsStore.new()
	SettingsFacade.set_test_override(store)
	store.path_override = "user://cardhub_settings_test_redraw.cfg"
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


func test_forty_reference_crops_exist() -> void:
	var report := GauderioCardTextures.validate_reference_crops()
	assert_true(report["ok"], "missing: %s" % str(report["missing"]))
	assert_eq(report["count"], 40)
	assert_eq(GauderioCardTextures.reference_crop_filenames().size(), 40)


func test_six_redraw_ai_pilots_exist() -> void:
	var report := GauderioCardTextures.validate_redraw_pilots()
	assert_true(report["ok"], "missing: %s" % str(report["missing"]))
	assert_eq(GauderioCardTextures.art_pack, "final_mixed")
	GauderioCardTextures.clear_cache()
	assert_true(GauderioCardTextures.get_face(CardSuit.ESPADAS, CardRank.V1) != null)
	assert_true(GauderioCardTextures.get_face(CardSuit.OUROS, CardRank.V7) != null)
	assert_true(GauderioCardTextures.get_face(CardSuit.COPAS, CardRank.V1) != null)
	assert_true(GauderioCardTextures.get_face(CardSuit.COPAS, CardRank.SOTA) != null)
	assert_true(GauderioCardTextures.get_face(CardSuit.ESPADAS, CardRank.CAVALO) != null)
	assert_true(GauderioCardTextures.get_face(CardSuit.PAUS, CardRank.REI) != null)
	assert_true(GauderioCardTextures.get_back() != null)


func test_fallback_still_works_for_non_pilot() -> void:
	GauderioCardTextures.clear_cache()
	## Paus 2 agora tem arte final; fallback procedural permanece disponível via prefers_neutral
	assert_true(GauderioCardTextures.get_face(CardSuit.PAUS, CardRank.V2) != null)
	assert_true(GauderioCardTextures.prefers_neutral_procedural())


func test_art_swap_does_not_change_data_or_strength() -> void:
	var a := _card(CardSuit.ESPADAS, CardRank.V1)
	var b := _card(CardSuit.OUROS, CardRank.V7)
	var id := a.id
	var s := GauderioStrength.strength(a)
	GauderioCardTextures.apply_match_redraw_preview()
	assert_eq(a.id, id)
	assert_eq(GauderioStrength.strength(a), s)
	assert_true(GauderioStrength.beats(a, b))
	GauderioCardTextures.apply_match_neutral()
	assert_eq(a.id, id)
	assert_eq(GauderioStrength.strength(a), s)
	assert_true(GauderioStrength.beats(a, b))
	GauderioCardTextures.apply_match_redraw_preview()


func test_mixed_pilot_and_fallback_loads() -> void:
	## Pacote final_mixed: os quatro naipes finais carregam; fallback procedural permanece disponível.
	GauderioCardTextures.apply_match_redraw_preview()
	GauderioCardTextures.clear_cache()
	var pilot := GauderioCardTextures.get_face(CardSuit.ESPADAS, CardRank.V1)
	var paus := GauderioCardTextures.get_face(CardSuit.PAUS, CardRank.V4)
	assert_true(pilot != null)
	assert_true(paus != null)
	assert_true(GauderioCardTextures.prefers_neutral_procedural())
	## Match ainda distribui 3 cartas com arte completa
	var m := GauderioMatch.new()
	m.start_match(GauderioSeats.FORMAT_1V1, 12, 17)
	assert_eq(m.get_hand(GauderioSeats.SEAT_SOUTH).size(), 3)
	assert_eq(m.get_hand(GauderioSeats.SEAT_NORTH).size(), 3)
