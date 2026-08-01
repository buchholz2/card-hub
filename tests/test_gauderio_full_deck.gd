@tool
extends McpTestSuite

## Baralho final completo — 40 cartas (4×10), sem 8/9.


func suite_name() -> String:
	return "gauderio_full_deck"


func setup() -> void:
	var store := CardHubSettingsStore.new()
	SettingsFacade.set_test_override(store)
	store.path_override = "user://cardhub_settings_test_full_deck.cfg"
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


func test_exactly_forty_final_images() -> void:
	var report := GauderioCardTextures.validate_final_full_deck()
	assert_true(report["ok"], "missing=%s unexpected=%s per=%s" % [str(report["missing"]), str(report["unexpected_89"]), str(report["per_suit"])])
	assert_eq(report["total"], 40)
	for suit in CardSuit.ALL:
		assert_eq(int(report["per_suit"][suit]), 10)


func test_ten_per_suit_no_eight_nine() -> void:
	for suit in [CardSuit.OUROS, CardSuit.COPAS, CardSuit.ESPADAS, CardSuit.PAUS]:
		var token := GauderioCardTextures.final_suit_token(suit)
		for r in ["1", "2", "3", "4", "5", "6", "7", "10", "11", "12"]:
			assert_true(FileAccess.file_exists("res://assets/cards/gauderio/final/%s/%s_%s.png" % [token, token, r]))
		assert_false(FileAccess.file_exists("res://assets/cards/gauderio/final/%s/%s_8.png" % [token, token]))
		assert_false(FileAccess.file_exists("res://assets/cards/gauderio/final/%s/%s_9.png" % [token, token]))


func test_manilhas_unchanged() -> void:
	## Força relativa clássica Gaudério: 1♠ > 1♣ > 7♠ > 7♦ …
	var esp1 := _card(CardSuit.ESPADAS, CardRank.V1)
	var paus1 := _card(CardSuit.PAUS, CardRank.V1)
	var esp7 := _card(CardSuit.ESPADAS, CardRank.V7)
	var our7 := _card(CardSuit.OUROS, CardRank.V7)
	assert_true(GauderioStrength.beats(esp1, paus1))
	assert_true(GauderioStrength.beats(paus1, esp7))
	assert_true(GauderioStrength.beats(esp7, our7))


func test_all_suits_have_textures_offline() -> void:
	GauderioCardTextures.clear_cache()
	GauderioCardTextures.apply_match_redraw_preview()
	for suit in CardSuit.ALL:
		for rank in ["1", "7", "10", "12"]:
			var tex := GauderioCardTextures.get_face(suit, rank)
			assert_true(tex != null, "%s %s missing texture" % [suit, rank])


func test_deal_still_three_cards() -> void:
	var m := GauderioMatch.new()
	m.start_match(GauderioSeats.FORMAT_1V1, 12, 42)
	assert_eq(m.get_hand(GauderioSeats.SEAT_SOUTH).size(), 3)
	assert_eq(m.get_hand(GauderioSeats.SEAT_NORTH).size(), 3)


func test_restart_preserves_valid_deck_files() -> void:
	var before := GauderioCardTextures.validate_final_full_deck()
	assert_true(before["ok"])
	var m := GauderioMatch.new()
	m.start_match(GauderioSeats.FORMAT_1V1, 12, 1)
	m.start_match(GauderioSeats.FORMAT_1V1, 12, 2)
	var after := GauderioCardTextures.validate_final_full_deck()
	assert_true(after["ok"])
	assert_eq(after["total"], 40)
