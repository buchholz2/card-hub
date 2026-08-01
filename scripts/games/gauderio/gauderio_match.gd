class_name GauderioMatch
extends RefCounted

## Controlador puro da partida Truco Gaudério (1v1 completo; 2v2 estrutural).

signal state_changed(state: GauderioState.Value)
signal hand_dealt()
signal card_played(seat: int, card: CardData)
signal trick_resolved(winner_seat: int, trick_index: int)
signal hand_finished(winning_team: int, points: int)
signal match_finished(winning_team: int)
signal truco_prompt(from_seat: int, to_stake: int, response_label: String)
signal score_changed()

var format: String = GauderioSeats.FORMAT_1V1
var target_points: int = 12
var state: GauderioState.Value = GauderioState.Value.MATCH_SETUP
var rng: RandomNumberGenerator = RandomNumberGenerator.new()

var score_a: int = 0
var score_b: int = 0
var hands: Dictionary = {} ## seat -> Array[CardData]
var deck: Array[CardData] = []
var current_trick: Array = [] ## {seat, card}
var trick_winners: Array[int] = []
var trick_index: int = 0
var turn_seat: int = GauderioSeats.SEAT_SOUTH
var hand_starter: int = GauderioSeats.SEAT_SOUTH
var hand_number: int = 0
var truco: GauderioTruco = GauderioTruco.new()
var last_hand_winner_team: int = -1
var hidden_cards: Dictionary = {} ## seat -> bool (esconder carta — preparado)


func _init() -> void:
	rng.randomize()
	truco.truco_requested.connect(_on_truco_requested)


func start_match(p_format: String = GauderioSeats.FORMAT_1V1, p_target: int = 12, seed: int = -1) -> void:
	format = p_format
	truco.format = format
	target_points = p_target if p_target in [12, 24] else 12
	if seed >= 0:
		rng.seed = seed
	else:
		rng.randomize()
	score_a = 0
	score_b = 0
	hand_number = 0
	hand_starter = GauderioSeats.SEAT_SOUTH
	last_hand_winner_team = -1
	_set_state(GauderioState.Value.MATCH_SETUP)
	start_new_hand()


func start_new_hand() -> void:
	if score_a >= target_points or score_b >= target_points:
		_set_state(GauderioState.Value.MATCH_RESULT)
		match_finished.emit(GauderioSeats.TEAM_A if score_a >= target_points else GauderioSeats.TEAM_B)
		return
	hand_number += 1
	_set_state(GauderioState.Value.DEALING)
	truco.reset_hand()
	current_trick.clear()
	trick_winners.clear()
	trick_index = 0
	hands.clear()
	hidden_cards.clear()
	deck = GauderioDeck.shuffled(rng)
	for seat in GauderioSeats.active_seats(format):
		var h: Array[CardData] = []
		for _i in 3:
			h.append(deck.pop_back())
		hands[seat] = h
		hidden_cards[seat] = false
	turn_seat = hand_starter
	hand_dealt.emit()
	_set_state(GauderioState.Value.WAITING_FOR_PLAY)
	score_changed.emit()


func get_hand(seat: int) -> Array[CardData]:
	var h: Array[CardData] = []
	if hands.has(seat):
		for c in hands[seat]:
			h.append(c as CardData)
	return h


func is_human_turn() -> bool:
	return state == GauderioState.Value.WAITING_FOR_PLAY and turn_seat == GauderioSeats.SEAT_SOUTH


func is_bot_turn() -> bool:
	return state == GauderioState.Value.WAITING_FOR_PLAY and turn_seat != GauderioSeats.SEAT_SOUTH


func plays_blocked() -> bool:
	return truco.has_pending() or state == GauderioState.Value.WAITING_TRUCO_RESPONSE


func can_play_card(seat: int, card: CardData) -> bool:
	if plays_blocked():
		return false
	if state != GauderioState.Value.WAITING_FOR_PLAY:
		return false
	if seat != turn_seat:
		return false
	return get_hand(seat).has(card)


func play_card(seat: int, card: CardData) -> bool:
	if not can_play_card(seat, card):
		return false
	var h: Array = hands[seat]
	var idx := h.find(card)
	if idx < 0:
		return false
	h.remove_at(idx)
	hands[seat] = h
	current_trick.append({"seat": seat, "card": card})
	card_played.emit(seat, card)
	var needed := GauderioSeats.active_seats(format).size()
	if current_trick.size() >= needed:
		_resolve_trick()
	else:
		turn_seat = GauderioSeats.next_seat(seat, format)
		_set_state(GauderioState.Value.WAITING_FOR_PLAY)
	return true


func _resolve_trick() -> void:
	_set_state(GauderioState.Value.RESOLVING_TRICK)
	var winner := GauderioHandResolver.trick_winner(current_trick)
	trick_winners.append(winner)
	trick_resolved.emit(winner, trick_index)
	trick_index += 1
	current_trick.clear()

	if GauderioHandResolver.hand_finished(trick_winners, format, hand_starter):
		_finish_hand()
		return

	## Próxima vaza: quem venceu inicia; empate → próximo do starter da vaza anterior
	if winner >= 0:
		turn_seat = winner
	else:
		turn_seat = GauderioSeats.next_seat(hand_starter if trick_index == 1 else turn_seat, format)
	_set_state(GauderioState.Value.WAITING_FOR_PLAY)


func _finish_hand() -> void:
	_set_state(GauderioState.Value.HAND_RESULT)
	var team := GauderioHandResolver.resolve_hand_winner_team(trick_winners, format, hand_starter)
	var pts := truco.stake
	if team == GauderioSeats.TEAM_A:
		score_a += pts
	elif team == GauderioSeats.TEAM_B:
		score_b += pts
	last_hand_winner_team = team
	hand_finished.emit(team, pts)
	score_changed.emit()
	## Próximo mão: iniciador rotaciona
	hand_starter = GauderioSeats.next_seat(hand_starter, format)
	if score_a >= target_points or score_b >= target_points:
		_set_state(GauderioState.Value.MATCH_RESULT)
		match_finished.emit(GauderioSeats.TEAM_A if score_a >= target_points else GauderioSeats.TEAM_B)
	else:
		## UI decide quando chamar start_new_hand; para testes chamamos imediatamente via flag
		pass


func continue_after_hand() -> void:
	if state == GauderioState.Value.MATCH_RESULT:
		return
	start_new_hand()


func request_truco(from_seat: int) -> bool:
	if state != GauderioState.Value.WAITING_FOR_PLAY and state != GauderioState.Value.BOT_THINKING:
		return false
	if from_seat != turn_seat:
		return false
	if not truco.request(from_seat):
		return false
	_set_state(GauderioState.Value.WAITING_TRUCO_RESPONSE)
	return true


func respond_accept() -> bool:
	if state != GauderioState.Value.WAITING_TRUCO_RESPONSE:
		return false
	if not truco.accept():
		return false
	_set_state(GauderioState.Value.WAITING_FOR_PLAY)
	return true


func respond_flee() -> bool:
	if state != GauderioState.Value.WAITING_TRUCO_RESPONSE:
		return false
	var res: Dictionary = truco.flee(format)
	if not bool(res.get("ok", false)):
		return false
	var team: int = int(res["awarded_team"])
	var pts: int = int(res["points"])
	if team == GauderioSeats.TEAM_A:
		score_a += pts
	else:
		score_b += pts
	last_hand_winner_team = team
	hand_finished.emit(team, pts)
	score_changed.emit()
	hand_starter = GauderioSeats.next_seat(hand_starter, format)
	if score_a >= target_points or score_b >= target_points:
		_set_state(GauderioState.Value.MATCH_RESULT)
		match_finished.emit(GauderioSeats.TEAM_A if score_a >= target_points else GauderioSeats.TEAM_B)
	else:
		_set_state(GauderioState.Value.HAND_RESULT)
	return true


func respond_raise(from_seat: int) -> bool:
	if state != GauderioState.Value.WAITING_TRUCO_RESPONSE:
		return false
	if not truco.raise_in_response(from_seat):
		return false
	## Continua em WAITING_TRUCO_RESPONSE para o outro lado
	_set_state(GauderioState.Value.WAITING_TRUCO_RESPONSE)
	return true


func set_bot_thinking(on: bool) -> void:
	if on:
		_set_state(GauderioState.Value.BOT_THINKING)
	elif state == GauderioState.Value.BOT_THINKING:
		_set_state(GauderioState.Value.WAITING_FOR_PLAY)


func is_bot_thinking() -> bool:
	return state == GauderioState.Value.BOT_THINKING


func _on_truco_requested(from_seat: int, to_stake: int) -> void:
	truco_prompt.emit(from_seat, to_stake, truco.raise_label(to_stake))


func _set_state(s: GauderioState.Value) -> void:
	state = s
	state_changed.emit(s)


func team_score(team: int) -> int:
	return score_a if team == GauderioSeats.TEAM_A else score_b
