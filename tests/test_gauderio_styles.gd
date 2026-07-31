@tool
extends McpTestSuite

## Estilos visuais piloto + Como Jogar Gaudério.


func suite_name() -> String:
	return "gauderio_styles"


func setup() -> void:
	var store := CardHubSettingsStore.new()
	SettingsFacade.set_test_override(store)
	store.path_override = "user://cardhub_settings_test_styles.cfg"
	if FileAccess.file_exists(store.get_settings_path()):
		DirAccess.remove_absolute(store.get_settings_path())
	store.reset_to_defaults()


func teardown() -> void:
	var store := SettingsFacade.mgr()
	if store != null and FileAccess.file_exists(store.get_settings_path()):
		DirAccess.remove_absolute(store.get_settings_path())
	SettingsFacade.clear_test_override()
	GauderioArtConfig.set_dev_style(GauderioArtStyle.Id.GAUDERIO)


func _card(suit: String, rank: String) -> CardData:
	var c := CardData.new()
	c.setup(suit, rank)
	c.special_type = CardSpecial.NONE
	return c


func test_styles_do_not_change_card_data() -> void:
	var c := _card(CardSuit.ESPADAS, CardRank.SOTA)
	var id := c.id
	var suit := c.suit
	var rank := c.rank
	for style in [0, 1, 2]:
		var paper := GauderioCardArt.face_paper(style)
		assert_true(paper.a > 0.0)
		assert_eq(c.id, id)
		assert_eq(c.suit, suit)
		assert_eq(c.rank, rank)


func test_face_numbers_stable() -> void:
	assert_eq(GauderioLabels.face_number(CardRank.SOTA), "10")
	assert_eq(GauderioLabels.face_number(CardRank.CAVALO), "11")
	assert_eq(GauderioLabels.face_number(CardRank.REI), "12")


func test_style_swap_keeps_strength() -> void:
	var a := _card(CardSuit.ESPADAS, CardRank.V1)
	var b := _card(CardSuit.OUROS, CardRank.V7)
	var s := GauderioStrength.strength(a)
	GauderioArtConfig.set_dev_style(GauderioArtStyle.Id.TRADITIONAL)
	assert_eq(GauderioStrength.strength(a), s)
	GauderioArtConfig.set_dev_style(GauderioArtStyle.Id.MODERN)
	assert_true(GauderioStrength.beats(a, b))
	GauderioArtConfig.set_dev_style(GauderioArtStyle.Id.GAUDERIO)


func test_high_contrast_inks_all_styles() -> void:
	SettingsFacade.S().set_value("high_contrast", true)
	for style in [0, 1, 2]:
		var ink := GauderioCardArt.ink_for(CardSuit.ESPADAS, style)
		assert_true(ink.get_luminance() < 0.2)
		var paper := GauderioCardArt.face_paper(style)
		assert_true(paper.get_luminance() > 0.9)
	SettingsFacade.S().set_value("high_contrast", false)


func test_small_card_shows_number_and_suit() -> void:
	var c := _card(CardSuit.COPAS, CardRank.CAVALO)
	assert_eq(GauderioLabels.face_number(c.rank), "11")
	assert_eq(c.suit, CardSuit.COPAS)
	assert_true(CardArt.is_face_rank(c.rank))


func test_manilha_visual_only() -> void:
	var m := _card(CardSuit.OUROS, CardRank.V7)
	var normal := _card(CardSuit.COPAS, CardRank.V7)
	assert_true(GauderioStrength.is_manilha(m))
	assert_false(GauderioStrength.is_manilha(normal))
	assert_true(GauderioStrength.beats(m, normal))


func test_how_to_play_scene_exists() -> void:
	assert_true(ResourceLoader.exists(SceneNav.HOW_TO_PLAY))
	var ps: PackedScene = load(SceneNav.HOW_TO_PLAY)
	assert_true(ps != null)
	var node := ps.instantiate()
	assert_true(node != null)
	node.free()


func test_how_to_play_script_is_gauderio() -> void:
	var src := FileAccess.get_file_as_string("res://scripts/ui/how_to_play.gd")
	assert_true(src.find("Truco Gaudério") >= 0)
	assert_true(src.find("Manilhas") >= 0)
	assert_true(src.find("12 pontos") >= 0)
	assert_true(src.find("pilha de compra") < 0)
	assert_true(src.find("mesmo naipe ou do mesmo valor") < 0)
	assert_true(src.find("adversário compra 2") < 0)
	assert_true(src.find("adversário compra 4") < 0)
