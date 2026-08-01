@tool
extends McpTestSuite


func suite_name() -> String:
	return "polish"


func test_polish_docs_exist() -> void:
	assert_true(FileAccess.file_exists("res://docs/polish/DESIGN_TOKENS.md"))
	assert_true(FileAccess.file_exists("res://docs/polish/AUDIO_ASSETS.md"))


func test_input_actions() -> void:
	assert_true(InputMap.has_action("pause"))
	assert_true(InputMap.has_action("request_truco"))
	assert_true(InputMap.has_action("hide_card"))


func test_deck_count() -> void:
	var n := 0
	for suit in ["ouros", "copas", "espadas", "paus"]:
		for r in ["1", "2", "3", "4", "5", "6", "7", "10", "11", "12"]:
			assert_true(
				FileAccess.file_exists("res://assets/cards/gauderio/final/%s/%s_%s.png" % [suit, suit, r])
			)
			n += 1
	assert_eq(n, 40)


func test_button_variants() -> void:
	assert_true(CardHubTheme.button_variants().size() >= 5)


func test_card_hashes_match_baseline() -> void:
	var parsed: Variant = JSON.parse_string(
		FileAccess.get_file_as_string("res://docs/polish/baseline_card_hashes.json")
	)
	assert_true(typeof(parsed) == TYPE_DICTIONARY)
	var data: Dictionary = parsed
	var cards: Dictionary = data["cards"]
	assert_eq(cards.size(), 40)
	for rel in cards.keys():
		var full := "res://assets/cards/gauderio/final/%s" % str(rel)
		assert_true(FileAccess.file_exists(full), full)
		var ctx := HashingContext.new()
		ctx.start(HashingContext.HASH_SHA256)
		ctx.update(FileAccess.get_file_as_bytes(full))
		var h := ctx.finish().hex_encode().to_upper()
		assert_eq(h, str(cards[rel]).to_upper())


func test_match_three_cards() -> void:
	var m := GauderioMatch.new()
	m.start_match(GauderioSeats.FORMAT_1V1, 12, 7)
	assert_eq(m.get_hand(0).size(), 3)


func test_reduced_motion_and_vibration() -> void:
	var store := CardHubSettingsStore.new()
	SettingsFacade.set_test_override(store)
	store.reset_to_defaults()
	store.reduced_motion = true
	var short: float = SettingsFacade.get_tween_duration(1.0)
	assert_true(short <= 0.08)
	SettingsFacade.try_vibrate(5)
	SettingsFacade.clear_test_override()


func test_rotate_overlay_class_exists() -> void:
	var script: GDScript = load("res://scripts/ui/rotate_device_overlay.gd") as GDScript
	assert_true(script != null)
	var overlay: CanvasLayer = script.new() as CanvasLayer
	assert_true(overlay != null)
	overlay.free()
