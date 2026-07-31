@tool
extends McpTestSuite

## Testes do Truco Gaudério (regras puras).


func suite_name() -> String:
	return "gauderio"


func _card(suit: String, rank: String) -> CardData:
	var c := CardData.new()
	c.setup(suit, rank)
	c.special_type = CardSpecial.NONE
	return c


func test_deck_has_40_unique() -> void:
	var deck := GauderioDeck.build()
	assert_eq(deck.size(), 40)
	var ids: Dictionary = {}
	for c in deck:
		assert_false(ids.has(c.id))
		ids[c.id] = true


func test_deck_no_eight_or_nine() -> void:
	assert_false(GauderioDeck.has_eights_or_nines(GauderioDeck.build()))
	for c in GauderioDeck.build():
		assert_true(c.rank != "8" and c.rank != "9")


func test_sota_is_10() -> void:
	assert_eq(GauderioLabels.face_number(CardRank.SOTA), "10")


func test_cavalo_is_11() -> void:
	assert_eq(GauderioLabels.face_number(CardRank.CAVALO), "11")


func test_rei_is_12() -> void:
	assert_eq(GauderioLabels.face_number(CardRank.REI), "12")


func test_deal_three_cards_each() -> void:
	var m := GauderioMatch.new()
	m.start_match(GauderioSeats.FORMAT_1V1, 12, 42)
	assert_eq(m.get_hand(GauderioSeats.SEAT_SOUTH).size(), 3)
	assert_eq(m.get_hand(GauderioSeats.SEAT_NORTH).size(), 3)


func test_no_draw_pile_during_hand() -> void:
	var m := GauderioMatch.new()
	m.start_match(GauderioSeats.FORMAT_1V1, 12, 7)
	var before := m.deck.size()
	## Jogar cartas não altera compra durante a mão (só resta no deck o restante do baralho)
	var south := m.get_hand(GauderioSeats.SEAT_SOUTH)[0]
	m.play_card(GauderioSeats.SEAT_SOUTH, south)
	assert_eq(m.deck.size(), before)
	assert_true(m.get_hand(GauderioSeats.SEAT_SOUTH).size() == 2)


func test_normal_order() -> void:
	var order: Array[String] = [
		CardRank.V4, CardRank.V5, CardRank.V6, CardRank.V7,
		CardRank.SOTA, CardRank.CAVALO, CardRank.REI,
		CardRank.V1, CardRank.V2, CardRank.V3,
	]
	for i in range(order.size() - 1):
		var a := _card(CardSuit.COPAS, order[i])
		var b := _card(CardSuit.COPAS, order[i + 1])
		assert_true(GauderioStrength.strength(b) > GauderioStrength.strength(a))


func test_7_ouros_beats_normal() -> void:
	var manilha := _card(CardSuit.OUROS, CardRank.V7)
	var three := _card(CardSuit.COPAS, CardRank.V3)
	assert_true(GauderioStrength.beats(manilha, three))


func test_7_espadas_beats_7_ouros() -> void:
	var a := _card(CardSuit.ESPADAS, CardRank.V7)
	var b := _card(CardSuit.OUROS, CardRank.V7)
	assert_true(GauderioStrength.beats(a, b))


func test_1_paus_beats_7_espadas() -> void:
	var a := _card(CardSuit.PAUS, CardRank.V1)
	var b := _card(CardSuit.ESPADAS, CardRank.V7)
	assert_true(GauderioStrength.beats(a, b))


func test_1_espadas_is_strongest() -> void:
	var top := _card(CardSuit.ESPADAS, CardRank.V1)
	var second := _card(CardSuit.PAUS, CardRank.V1)
	assert_true(GauderioStrength.beats(top, second))
	for suit in CardSuit.ALL:
		for rank in CardRank.ALL:
			var c := _card(suit, rank)
			if c.id == top.id:
				continue
			assert_true(GauderioStrength.beats(top, c))


func test_trick_winner() -> void:
	var plays := [
		{"seat": 0, "card": _card(CardSuit.COPAS, CardRank.V4)},
		{"seat": 2, "card": _card(CardSuit.PAUS, CardRank.V3)},
	]
	assert_eq(GauderioHandResolver.trick_winner(plays), 2)


func test_two_tricks_win_hand() -> void:
	var winners: Array = [0, 0]
	assert_true(GauderioHandResolver.hand_finished(winners, GauderioSeats.FORMAT_1V1, 0))
	assert_eq(
		GauderioHandResolver.resolve_hand_winner_team(winners, GauderioSeats.FORMAT_1V1, 0),
		GauderioSeats.TEAM_A
	)


func test_tie_rules() -> void:
	var fmt := GauderioSeats.FORMAT_1V1
	## Empate 1ª → 2ª decide
	assert_eq(
		GauderioHandResolver.resolve_hand_winner_team([-1, 2], fmt, 0),
		GauderioSeats.TEAM_B
	)
	## Empate 2ª → 1ª decide
	assert_eq(
		GauderioHandResolver.resolve_hand_winner_team([0, -1], fmt, 0),
		GauderioSeats.TEAM_A
	)
	## Empate 1ª e 2ª → 3ª
	assert_eq(
		GauderioHandResolver.resolve_hand_winner_team([-1, -1, 2], fmt, 0),
		GauderioSeats.TEAM_B
	)
	## Empate 3ª → 1ª
	assert_eq(
		GauderioHandResolver.resolve_hand_winner_team([0, 2, -1], fmt, 0),
		GauderioSeats.TEAM_A
	)
	## Todas empatadas → iniciador
	assert_eq(
		GauderioHandResolver.resolve_hand_winner_team([-1, -1, -1], fmt, 2),
		GauderioSeats.TEAM_B
	)


func test_hand_starts_at_1() -> void:
	var t := GauderioTruco.new()
	t.reset_hand()
	assert_eq(t.stake, 1)


func test_truco_to_2() -> void:
	var t := GauderioTruco.new()
	t.reset_hand()
	assert_true(t.request(0))
	assert_eq(t.pending_stake, 2)
	assert_true(t.accept())
	assert_eq(t.stake, 2)


func test_flee_awards_previous() -> void:
	var t := GauderioTruco.new()
	t.format = GauderioSeats.FORMAT_1V1
	t.reset_hand()
	assert_true(t.request(0))
	assert_true(t.accept())
	assert_eq(t.stake, 2)
	assert_true(t.request(2))
	var res: Dictionary = t.flee(GauderioSeats.FORMAT_1V1)
	assert_true(bool(res.get("ok", false)))
	assert_eq(int(res["points"]), 2)
	assert_eq(int(res["awarded_team"]), GauderioSeats.TEAM_B)


func test_retruco_to_3() -> void:
	var t := GauderioTruco.new()
	t.format = GauderioSeats.FORMAT_1V1
	t.reset_hand()
	assert_true(t.request(0))
	assert_true(t.accept())
	assert_true(t.request(2))
	assert_eq(t.pending_stake, 3)
	assert_true(t.accept())
	assert_eq(t.stake, 3)


func test_vale4_to_4() -> void:
	var t := GauderioTruco.new()
	t.format = GauderioSeats.FORMAT_1V1
	t.reset_hand()
	assert_true(t.request(0))
	assert_true(t.accept())
	assert_true(t.request(2))
	assert_true(t.accept())
	assert_true(t.request(0))
	assert_eq(t.pending_stake, 4)
	assert_true(t.accept())
	assert_eq(t.stake, 4)


func test_actions_blocked_during_truco() -> void:
	var m := GauderioMatch.new()
	m.start_match(GauderioSeats.FORMAT_1V1, 12, 3)
	assert_true(m.request_truco(m.turn_seat))
	assert_true(m.plays_blocked())
	var card := m.get_hand(m.turn_seat)[0]
	assert_false(m.can_play_card(m.turn_seat, card))


func test_bot_never_reads_human_hand() -> void:
	var src := FileAccess.get_file_as_string("res://scripts/games/gauderio/gauderio_bot.gd")
	assert_true(src.find("get_hand(seat)") >= 0)
	assert_true(src.find("get_hand(GauderioSeats.SEAT_SOUTH)") < 0)
	assert_true(src.find("human_hand") < 0)


func test_new_hand_redeals_three() -> void:
	var m := GauderioMatch.new()
	m.start_match(GauderioSeats.FORMAT_1V1, 12, 99)
	## Força fim de mão via placar artificial
	m.score_a = 0
	m.continue_after_hand()
	## Se ainda em HAND_RESULT sem finish, chamar start
	if m.state != GauderioState.Value.WAITING_FOR_PLAY:
		m.start_new_hand()
	assert_eq(m.get_hand(GauderioSeats.SEAT_SOUTH).size(), 3)
	assert_eq(m.get_hand(GauderioSeats.SEAT_NORTH).size(), 3)


func test_match_ends_at_12() -> void:
	var m := GauderioMatch.new()
	m.start_match(GauderioSeats.FORMAT_1V1, 12, 1)
	m.score_a = 11
	m.truco.stake = 1
	## Simula vitória de mão
	m.trick_winners = [0, 0]
	m._finish_hand()
	assert_eq(m.score_a, 12)
	assert_eq(m.state, GauderioState.Value.MATCH_RESULT)


func test_four_seats_two_teams() -> void:
	var seats := GauderioSeats.active_seats(GauderioSeats.FORMAT_2V2)
	assert_eq(seats.size(), 4)
	assert_eq(GauderioSeats.team_of(GauderioSeats.SEAT_SOUTH, GauderioSeats.FORMAT_2V2), GauderioSeats.TEAM_A)
	assert_eq(GauderioSeats.team_of(GauderioSeats.SEAT_NORTH, GauderioSeats.FORMAT_2V2), GauderioSeats.TEAM_A)
	assert_eq(GauderioSeats.team_of(GauderioSeats.SEAT_WEST, GauderioSeats.FORMAT_2V2), GauderioSeats.TEAM_B)
	assert_eq(GauderioSeats.team_of(GauderioSeats.SEAT_EAST, GauderioSeats.FORMAT_2V2), GauderioSeats.TEAM_B)
	assert_eq(GauderioSeats.partner_of(GauderioSeats.SEAT_SOUTH), GauderioSeats.SEAT_NORTH)
	assert_eq(GauderioSeats.team_of(GauderioSeats.SEAT_NORTH, GauderioSeats.FORMAT_1V1), GauderioSeats.TEAM_B)
