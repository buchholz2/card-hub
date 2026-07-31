@tool
extends McpTestSuite

## Classic mode rules tests via GameManager/GameRules.

var _gm: GameManager


func suite_name() -> String:
	return "classic_mode"


func setup() -> void:
	_gm = GameManager.new()


func teardown() -> void:
	_gm = null


func _card(suit: String, rank: String) -> CardData:
	var c: CardData = CardData.new()
	c.setup(suit, rank)
	return c


func _hand(cards: Array) -> Array[CardData]:
	var out: Array[CardData] = []
	for c in cards:
		out.append(c as CardData)
	return out


func test_deck_has_40_unique_cards() -> void:
	var deck: Array[CardData] = SpanishDeck.build()
	assert_eq(deck.size(), 40, "deck size")
	var ids: Dictionary = {}
	for c in deck:
		assert_false(ids.has(c.id), "dup id %s" % c.id)
		ids[c.id] = true
	assert_eq(ids.size(), 40)


func test_initial_deal_7_7_1_25() -> void:
	_gm.start_new_match(42)
	assert_eq(_gm.player_hand.size(), 7)
	assert_eq(_gm.bot_hand.size(), 7)
	assert_eq(_gm.discard_pile.size(), 1)
	assert_eq(_gm.draw_pile.size(), 25)
	assert_eq(_gm.total_card_count(), 40)


func test_same_suit_is_valid() -> void:
	var top := _card(CardSuit.OUROS, CardRank.V1)
	var play := _card(CardSuit.OUROS, CardRank.V5)
	assert_true(GameRules.can_play(play, top, CardSuit.OUROS))


func test_same_rank_is_valid() -> void:
	var top := _card(CardSuit.COPAS, CardRank.V3)
	var play := _card(CardSuit.PAUS, CardRank.V3)
	assert_true(GameRules.can_play(play, top, CardSuit.COPAS))


func test_incompatible_is_invalid() -> void:
	var top := _card(CardSuit.COPAS, CardRank.V3)
	var play := _card(CardSuit.PAUS, CardRank.V5)
	assert_false(GameRules.can_play(play, top, CardSuit.COPAS))


func test_cavalo_playable_anywhere() -> void:
	var top := _card(CardSuit.ESPADAS, CardRank.V1)
	var play := _card(CardSuit.OUROS, CardRank.CAVALO)
	assert_true(GameRules.can_play(play, top, CardSuit.ESPADAS))


func test_rei_playable_anywhere() -> void:
	var top := _card(CardSuit.ESPADAS, CardRank.V1)
	var play := _card(CardSuit.COPAS, CardRank.REI)
	assert_true(GameRules.can_play(play, top, CardSuit.ESPADAS))


func test_two_makes_opponent_draw_two() -> void:
	_gm.start_new_match(7)
	var two := _card(_gm.get_top().suit, CardRank.V2)
	_gm.player_hand = _hand([two, _card(CardSuit.PAUS, CardRank.V1)])
	var bot_before := _gm.bot_hand.size()
	assert_true(_gm.try_human_play(two))
	assert_eq(_gm.bot_hand.size(), bot_before + 2)
	assert_eq(_gm.state, MatchState.Value.HUMAN_TURN)


func test_seven_skips_opponent() -> void:
	_gm.start_new_match(8)
	var seven := _card(_gm.get_top().suit, CardRank.V7)
	_gm.player_hand = _hand([seven, _card(CardSuit.PAUS, CardRank.V1)])
	assert_true(_gm.try_human_play(seven))
	assert_eq(_gm.state, MatchState.Value.HUMAN_TURN)


func test_sota_skips_in_1v1() -> void:
	_gm.start_new_match(9)
	var sota := _card(_gm.get_top().suit, CardRank.SOTA)
	_gm.player_hand = _hand([sota, _card(CardSuit.PAUS, CardRank.V1)])
	assert_true(_gm.try_human_play(sota))
	assert_eq(_gm.state, MatchState.Value.HUMAN_TURN)
	assert_true(GameRules.skips_opponent(CardSpecial.REVERSE_OR_SKIP))


func test_cavalo_changes_active_suit() -> void:
	_gm.start_new_match(10)
	var cavalo := _card(CardSuit.OUROS, CardRank.CAVALO)
	_gm.player_hand = _hand([cavalo, _card(CardSuit.PAUS, CardRank.V1)])
	assert_true(_gm.try_human_play(cavalo))
	assert_eq(_gm.state, MatchState.Value.HUMAN_CHOOSING_SUIT)
	assert_true(_gm.choose_suit(CardSuit.ESPADAS))
	assert_eq(_gm.active_suit, CardSuit.ESPADAS)
	assert_eq(_gm.state, MatchState.Value.BOT_TURN)


func test_rei_draws_four_and_changes_suit() -> void:
	_gm.start_new_match(11)
	var rei := _card(CardSuit.COPAS, CardRank.REI)
	_gm.player_hand = _hand([rei, _card(CardSuit.PAUS, CardRank.V1)])
	var bot_before := _gm.bot_hand.size()
	assert_true(_gm.try_human_play(rei))
	assert_eq(_gm.state, MatchState.Value.HUMAN_CHOOSING_SUIT)
	assert_true(_gm.choose_suit(CardSuit.PAUS))
	assert_eq(_gm.active_suit, CardSuit.PAUS)
	assert_eq(_gm.bot_hand.size(), bot_before + 4)
	assert_eq(_gm.state, MatchState.Value.HUMAN_TURN)


func test_effects_are_not_stackable_api() -> void:
	assert_eq(GameRules.opponent_draw_amount(CardSpecial.DRAW_TWO), 2)
	assert_eq(GameRules.opponent_draw_amount(CardSpecial.DRAW_FOUR_WILD), 4)
	assert_false(GameRules.same_player_continues(CardSpecial.NONE))


func test_cannot_draw_with_valid_play() -> void:
	_gm.start_new_match(12)
	var playable := _card(_gm.get_top().suit, CardRank.V4)
	_gm.player_hand = _hand([playable])
	assert_false(_gm.can_human_draw())
	assert_false(_gm.try_human_draw())


func test_drawn_valid_card_can_be_played() -> void:
	_gm.start_new_match(13)
	var top: CardData = _gm.get_top()
	var bad := _card(CardSuit.PAUS, CardRank.V1)
	if GameRules.can_play(bad, top, _gm.active_suit):
		bad = _card(CardSuit.ESPADAS, CardRank.V6)
	_gm.player_hand = _hand([bad])
	var good := _card(top.suit, CardRank.V4)
	_gm.draw_pile.append(good)
	if GameRules.has_valid_play(_gm.player_hand, top, _gm.active_suit):
		skip("hand unexpectedly has valid play")
		return
	assert_true(_gm.try_human_draw())
	assert_eq(_gm.state, MatchState.Value.HUMAN_DRAW_RESULT)
	assert_true(_gm.try_human_play(good))


func test_drawn_invalid_card_ends_turn() -> void:
	_gm.start_new_match(14)
	var top: CardData = _gm.get_top()
	var bad := _card(CardSuit.PAUS, CardRank.V1)
	if GameRules.can_play(bad, top, _gm.active_suit):
		bad = _card(CardSuit.OUROS, CardRank.V6)
	_gm.player_hand = _hand([bad])
	if GameRules.has_valid_play(_gm.player_hand, top, _gm.active_suit):
		skip("could not build invalid-only hand")
		return
	var worse := _card(CardSuit.ESPADAS, CardRank.V5)
	if GameRules.can_play(worse, top, _gm.active_suit):
		worse = _card(CardSuit.COPAS, CardRank.V6)
	if GameRules.can_play(worse, top, _gm.active_suit):
		skip("could not build invalid draw card")
		return
	_gm.draw_pile.append(worse)
	assert_true(_gm.try_human_draw())
	assert_eq(_gm.state, MatchState.Value.BOT_TURN)


func test_bot_never_plays_incompatible() -> void:
	var bot := BotController.new()
	var top := _card(CardSuit.OUROS, CardRank.V1)
	var hand := _hand([_card(CardSuit.PAUS, CardRank.V5), _card(CardSuit.COPAS, CardRank.V6)])
	var choice: CardData = bot.choose_play(hand, top, CardSuit.OUROS)
	assert_true(choice == null or GameRules.can_play(choice, top, CardSuit.OUROS))


func test_bot_does_not_need_human_hand() -> void:
	var bot := BotController.new()
	var hand := _hand([_card(CardSuit.OUROS, CardRank.V2)])
	var top := _card(CardSuit.OUROS, CardRank.V1)
	var choice: CardData = bot.choose_play(hand, top, CardSuit.OUROS)
	assert_eq(choice, hand[0])


func test_empty_draw_recycles_discard() -> void:
	_gm.start_new_match(15)
	_gm.draw_pile.clear()
	var top: CardData = _gm.get_top()
	_gm.discard_pile = _hand([
		_card(CardSuit.OUROS, CardRank.V1),
		_card(CardSuit.COPAS, CardRank.V2),
		_card(CardSuit.ESPADAS, CardRank.V3),
		top,
	])
	var moved := GameRules.recycle_discard_into_draw(_gm.draw_pile, _gm.discard_pile, _gm.rng)
	assert_eq(moved, 3)
	assert_eq(_gm.discard_pile.size(), 1)
	assert_eq(_gm.draw_pile.size(), 3)
	assert_eq(_gm.get_top(), top)


func test_total_always_40_after_plays() -> void:
	_gm.start_new_match(16)
	assert_eq(_gm.total_card_count(), 40)
	var playable: CardData = _gm.player_hand[0]
	if playable.is_wild():
		playable = _gm.player_hand[1]
	var top: CardData = _gm.get_top()
	top.suit = playable.suit
	top.rank = CardRank.V1 if playable.rank != CardRank.V1 else CardRank.V3
	top.setup(top.suit, top.rank)
	_gm.active_suit = playable.suit
	assert_true(_gm.try_human_play(playable))
	assert_eq(_gm.total_card_count(), 40)


func test_last_card_ends_match() -> void:
	_gm.start_new_match(17)
	var last := _card(_gm.get_top().suit, CardRank.V4)
	_gm.player_hand = _hand([last])
	assert_true(_gm.try_human_play(last))
	assert_eq(_gm.state, MatchState.Value.GAME_OVER)
	assert_true(_gm.human_won)


func test_no_actions_after_game_over() -> void:
	_gm.start_new_match(18)
	var last := _card(_gm.get_top().suit, CardRank.V4)
	_gm.player_hand = _hand([last])
	_gm.try_human_play(last)
	assert_eq(_gm.state, MatchState.Value.GAME_OVER)
	assert_false(_gm.try_human_draw())
	var other := _card(CardSuit.PAUS, CardRank.V1)
	_gm.player_hand = _hand([other])
	assert_false(_gm.try_human_play(other))


func test_restart_creates_clean_match() -> void:
	_gm.start_new_match(19)
	var last := _card(_gm.get_top().suit, CardRank.V4)
	_gm.player_hand = _hand([last])
	_gm.try_human_play(last)
	_gm.start_new_match(20)
	assert_eq(_gm.state, MatchState.Value.HUMAN_TURN)
	assert_eq(_gm.player_hand.size(), 7)
	assert_eq(_gm.bot_hand.size(), 7)
	assert_eq(_gm.total_card_count(), 40)
	assert_false(_gm.human_won)


func test_menu_scene_exists() -> void:
	assert_true(ResourceLoader.exists("res://scenes/Main.tscn"))


func test_suit_choice_blocks_other_actions() -> void:
	_gm.start_new_match(21)
	var cavalo := _card(CardSuit.OUROS, CardRank.CAVALO)
	var other := _card(CardSuit.PAUS, CardRank.V1)
	_gm.player_hand = _hand([cavalo, other])
	assert_true(_gm.try_human_play(cavalo))
	assert_eq(_gm.state, MatchState.Value.HUMAN_CHOOSING_SUIT)
	assert_false(_gm.try_human_draw())
	assert_false(_gm.try_human_play(other))
	assert_false(_gm.can_human_draw())
