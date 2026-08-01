@tool
extends McpTestSuite

## Arte piloto V2 (arquivo rejeitado) + padrão neutro da partida.


func suite_name() -> String:
	return "gauderio_art_v2"


func setup() -> void:
	var store := CardHubSettingsStore.new()
	SettingsFacade.set_test_override(store)
	store.path_override = "user://cardhub_settings_test_art_v2.cfg"
	if FileAccess.file_exists(store.get_settings_path()):
		DirAccess.remove_absolute(store.get_settings_path())
	store.reset_to_defaults()
	GauderioCardTextures.apply_match_neutral()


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


func test_pilot_packs_exist_abc() -> void:
	for st in ["a", "b", "c"]:
		var report := GauderioCardTextures.validate_pilot_pack(st)
		assert_true(report["ok"], "missing in %s: %s" % [st, str(report["missing"])])


func test_art_swap_keeps_data_and_strength() -> void:
	var a := _card(CardSuit.ESPADAS, CardRank.V1)
	var b := _card(CardSuit.OUROS, CardRank.V7)
	var id := a.id
	var s := GauderioStrength.strength(a)
	GauderioCardTextures.apply_gallery_pilot()
	for st in ["a", "b", "c"]:
		GauderioCardTextures.set_pilot_style(st)
		assert_eq(a.id, id)
		assert_eq(GauderioStrength.strength(a), s)
		assert_true(GauderioStrength.beats(a, b))
	GauderioCardTextures.apply_match_neutral()


func test_pilot_textures_load() -> void:
	GauderioCardTextures.apply_gallery_pilot()
	GauderioCardTextures.set_pilot_style("b")
	GauderioCardTextures.clear_cache()
	var tex := GauderioCardTextures.get_face(CardSuit.ESPADAS, CardRank.V1, true)
	assert_true(tex != null)
	var back := GauderioCardTextures.get_back()
	assert_true(back != null)
	var again := GauderioCardTextures.get_face(CardSuit.ESPADAS, CardRank.V1, true)
	assert_true(again == tex)
	assert_true(GauderioCardTextures.cache_size() >= 2)
	GauderioCardTextures.apply_match_neutral()


func test_missing_non_pilot_falls_back() -> void:
	GauderioCardTextures.apply_gallery_pilot()
	GauderioCardTextures.clear_cache()
	var tex := GauderioCardTextures.get_face(CardSuit.COPAS, CardRank.V2, true)
	assert_true(tex == null)
	GauderioCardTextures.apply_match_neutral()


func test_sprites_off_uses_procedural_path() -> void:
	GauderioCardTextures.use_sprites = false
	assert_true(GauderioCardTextures.get_face(CardSuit.ESPADAS, CardRank.V1) == null)
	assert_true(GauderioCardTextures.get_back() == null)
	assert_true(GauderioCardTextures.is_match_neutral())


func test_default_match_is_neutral_not_style_b() -> void:
	GauderioCardTextures.apply_match_neutral()
	assert_eq(GauderioCardTextures.art_pack, "none")
	assert_false(GauderioCardTextures.use_sprites)
	assert_true(GauderioCardTextures.is_match_neutral())
	assert_true(FileAccess.file_exists("res://docs/CARD_ART_DIRECTION.md"))
	assert_true(FileAccess.file_exists("res://scenes/games/gauderio/CardArtTemplate.tscn"))


func test_match_still_deals_three_cards() -> void:
	var m := GauderioMatch.new()
	m.start_match(GauderioSeats.FORMAT_1V1, 12, 99)
	assert_eq(m.get_hand(GauderioSeats.SEAT_SOUTH).size(), 3)
	assert_eq(m.get_hand(GauderioSeats.SEAT_NORTH).size(), 3)
