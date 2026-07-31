class_name GameManager
extends RefCounted

## Controlador central da partida (lógica pura + estados).
## A UI (GameBoard) observa sinais e chama métodos públicos.

signal state_changed(state: MatchState.Value)
signal status_message(text: String)
signal match_started()
signal ui_refresh_needed()
signal suit_choice_required(is_human: bool)
signal match_ended(human_won: bool, turns: int)
signal invalid_play_feedback(message: String)
signal card_played(card: CardData, by_human: bool)
signal card_drawn(card: CardData, by_human: bool)
signal effect_applied(message: String)

const HAND_SIZE := 7

var state: MatchState.Value = MatchState.Value.SETUP
var rng := RandomNumberGenerator.new()
var bot := BotController.new()

var draw_pile: Array[CardData] = []
var discard_pile: Array[CardData] = []
var player_hand: Array[CardData] = []
var bot_hand: Array[CardData] = []
var active_suit: String = ""
var turn_count: int = 0
var human_won: bool = false

## Carta comprada neste turno (HUMAN_DRAW_RESULT).
var pending_drawn_card: CardData = null
var human_already_drew: bool = false

## Carta aguardando escolha de naipe.
var pending_wild_card: CardData = null
var pending_wild_by_human: bool = true

var _effect_lock: bool = false


func start_new_match(match_seed: int = -1) -> void:
	if match_seed >= 0:
		rng.seed = match_seed
	else:
		rng.randomize()
	_sync_bot_from_settings()
	_reset_match_data()
	_set_state(MatchState.Value.SETUP)
	draw_pile = SpanishDeck.shuffled(rng)
	for i in HAND_SIZE:
		player_hand.append(draw_pile.pop_back())
		bot_hand.append(draw_pile.pop_back())
	var starter: CardData = draw_pile.pop_back()
	discard_pile.append(starter)
	active_suit = starter.suit
	## Carta inicial NÃO ativa efeito.
	turn_count = 1
	bot.notify_match_started()
	match_started.emit()
	ui_refresh_needed.emit()
	status_message.emit("Sua vez · Topo: %s · Naipe: %s" % [starter.display_name, CardSuit.display_name(active_suit)])
	_set_state(MatchState.Value.HUMAN_TURN)


func get_top() -> CardData:
	return GameRules.top_card(discard_pile)


func total_card_count() -> int:
	return GameRules.total_cards(player_hand, bot_hand, draw_pile, discard_pile)


func is_input_locked() -> bool:
	return state != MatchState.Value.HUMAN_TURN and state != MatchState.Value.HUMAN_DRAW_RESULT


func can_human_click_cards() -> bool:
	return state == MatchState.Value.HUMAN_TURN or state == MatchState.Value.HUMAN_DRAW_RESULT


func can_human_draw() -> bool:
	if state != MatchState.Value.HUMAN_TURN:
		return false
	if human_already_drew:
		return false
	return not GameRules.has_valid_play(player_hand, get_top(), active_suit)


func is_card_playable_now(card: CardData) -> bool:
	if state == MatchState.Value.GAME_OVER:
		return false
	if state == MatchState.Value.HUMAN_DRAW_RESULT:
		return card == pending_drawn_card and GameRules.can_play(card, get_top(), active_suit)
	if state == MatchState.Value.HUMAN_TURN:
		return GameRules.can_play(card, get_top(), active_suit)
	return false


## Tentativa humana de jogar. Retorna true se aceita.
func try_human_play(card: CardData) -> bool:
	if state == MatchState.Value.GAME_OVER:
		return false
	if state != MatchState.Value.HUMAN_TURN and state != MatchState.Value.HUMAN_DRAW_RESULT:
		return false
	if card == null or not player_hand.has(card):
		return false
	if state == MatchState.Value.HUMAN_DRAW_RESULT and card != pending_drawn_card:
		invalid_play_feedback.emit("Jogue a carta comprada ou passe o turno.")
		return false
	if not GameRules.can_play(card, get_top(), active_suit):
		invalid_play_feedback.emit("Jogada inválida")
		return false
	_play_card(card, true)
	return true


func try_human_pass_after_draw() -> bool:
	if state != MatchState.Value.HUMAN_DRAW_RESULT:
		return false
	pending_drawn_card = null
	_begin_bot_turn()
	return true


func try_human_draw() -> bool:
	if state == MatchState.Value.GAME_OVER:
		return false
	if state != MatchState.Value.HUMAN_TURN:
		return false
	if human_already_drew:
		invalid_play_feedback.emit("Você já comprou neste turno.")
		return false
	if GameRules.has_valid_play(player_hand, get_top(), active_suit):
		invalid_play_feedback.emit("Você ainda tem jogadas válidas.")
		return false
	var taken := GameRules.draw_cards(player_hand, draw_pile, discard_pile, 1, rng)
	if taken.is_empty():
		status_message.emit("Não há cartas para comprar.")
		_begin_bot_turn()
		return true
	human_already_drew = true
	pending_drawn_card = taken[0]
	card_drawn.emit(pending_drawn_card, true)
	ui_refresh_needed.emit()
	if GameRules.can_play(pending_drawn_card, get_top(), active_suit):
		_set_state(MatchState.Value.HUMAN_DRAW_RESULT)
		status_message.emit("Carta comprada jogável — toque nela ou passe.")
	else:
		status_message.emit("Você comprou %s — sem jogada. Turno do oponente." % pending_drawn_card.display_name)
		pending_drawn_card = null
		_begin_bot_turn()
	return true


func choose_suit(suit: String) -> bool:
	if state != MatchState.Value.HUMAN_CHOOSING_SUIT and state != MatchState.Value.BOT_CHOOSING_SUIT:
		return false
	if not CardSuit.ALL.has(suit):
		return false
	var by_human := state == MatchState.Value.HUMAN_CHOOSING_SUIT
	active_suit = suit
	status_message.emit("Naipe ativo: %s" % CardSuit.display_name(suit))
	var special := pending_wild_card.special_type if pending_wild_card else CardSpecial.NONE
	pending_wild_card = null
	_finish_effect_after_suit(special, by_human)
	return true


## Chamado pelo GameBoard após delay do bot.
func execute_bot_turn() -> void:
	if state != MatchState.Value.BOT_TURN:
		return
	_sync_bot_from_settings()
	bot.notify_turn_started()
	var top := get_top()
	var choice: CardData = bot.choose_play(bot_hand, top, active_suit)
	if choice != null and bot_hand.has(choice) and GameRules.can_play(choice, top, active_suit):
		status_message.emit("Oponente jogou %s" % choice.display_name)
		_play_card(choice, false)
		return
	## Compra
	status_message.emit("Oponente comprou uma carta")
	var taken := GameRules.draw_cards(bot_hand, draw_pile, discard_pile, 1, rng)
	ui_refresh_needed.emit()
	if taken.is_empty():
		_begin_human_turn()
		return
	card_drawn.emit(taken[0], false)
	if GameRules.can_play(taken[0], get_top(), active_suit):
		status_message.emit("Oponente jogou a carta comprada: %s" % taken[0].display_name)
		_play_card(taken[0], false)
	else:
		status_message.emit("Oponente não pôde jogar após comprar.")
		_begin_human_turn()


func bot_auto_choose_suit() -> void:
	if state != MatchState.Value.BOT_CHOOSING_SUIT:
		return
	_sync_bot_from_settings()
	var suit: String = bot.choose_suit(bot_hand)
	choose_suit(suit)


func _sync_bot_from_settings() -> void:
	var m := SettingsFacade.mgr()
	if m != null:
		bot.difficulty = str(m.bot_difficulty)
	bot.human_card_count = player_hand.size()

func _play_card(card: CardData, by_human: bool) -> void:
	if _effect_lock:
		return
	_effect_lock = true
	_set_state(MatchState.Value.RESOLVING_EFFECT)
	var hand: Array[CardData] = player_hand if by_human else bot_hand
	hand.erase(card)
	discard_pile.append(card)
	if not card.is_wild():
		active_suit = card.suit
	pending_drawn_card = null
	card_played.emit(card, by_human)
	ui_refresh_needed.emit()

	## Vitória imediata — sem resolver efeitos.
	if hand.is_empty():
		_effect_lock = false
		_end_match(by_human)
		return

	var special := card.special_type
	if GameRules.needs_suit_choice(special):
		pending_wild_card = card
		pending_wild_by_human = by_human
		_effect_lock = false
		if by_human:
			_set_state(MatchState.Value.HUMAN_CHOOSING_SUIT)
			suit_choice_required.emit(true)
			status_message.emit("Escolha o próximo naipe")
		else:
			_set_state(MatchState.Value.BOT_CHOOSING_SUIT)
			suit_choice_required.emit(false)
		return

	_apply_non_wild_effects(special, by_human)
	_effect_lock = false
	_advance_after_play(special, by_human)


func _finish_effect_after_suit(special: String, by_human: bool) -> void:
	_effect_lock = true
	_set_state(MatchState.Value.RESOLVING_EFFECT)
	## Rei: compra 4 + skip; Cavalo: só naipe.
	if special == CardSpecial.DRAW_FOUR_WILD:
		var opp := bot_hand if by_human else player_hand
		var taken := GameRules.draw_cards(opp, draw_pile, discard_pile, 4, rng)
		var msg := "Você deve comprar 4 cartas" if not by_human else "Oponente compra 4 cartas"
		if taken.size() < 4:
			msg += " (apenas %d disponíveis)" % taken.size()
		effect_applied.emit(msg)
		status_message.emit(msg)
	ui_refresh_needed.emit()
	_effect_lock = false
	_advance_after_play(special, by_human)


func _apply_non_wild_effects(special: String, by_human: bool) -> void:
	var amount := GameRules.opponent_draw_amount(special)
	if amount > 0:
		var opp := bot_hand if by_human else player_hand
		var taken := GameRules.draw_cards(opp, draw_pile, discard_pile, amount, rng)
		var msg := ""
		if by_human:
			msg = "Oponente compra %d carta(s)" % taken.size()
		else:
			msg = "Você deve comprar %d carta(s)" % taken.size()
		effect_applied.emit(msg)
		status_message.emit(msg)
		ui_refresh_needed.emit()
	elif GameRules.skips_opponent(special):
		var msg := "Oponente perde o turno" if by_human else "Você perde o turno"
		effect_applied.emit(msg)
		status_message.emit(msg)


func _advance_after_play(special: String, by_human: bool) -> void:
	if GameRules.same_player_continues(special):
		if by_human:
			_begin_human_turn()
		else:
			_begin_bot_turn()
	else:
		if by_human:
			_begin_bot_turn()
		else:
			_begin_human_turn()


func _begin_human_turn() -> void:
	if state == MatchState.Value.GAME_OVER:
		return
	turn_count += 1
	human_already_drew = false
	pending_drawn_card = null
	_set_state(MatchState.Value.HUMAN_TURN)
	var top := get_top()
	status_message.emit(
		"Sua vez · Topo: %s · Naipe: %s · Compra: %d"
		% [top.display_name if top else "?", CardSuit.display_name(active_suit), draw_pile.size()]
	)
	ui_refresh_needed.emit()


func _begin_bot_turn() -> void:
	if state == MatchState.Value.GAME_OVER:
		return
	turn_count += 1
	human_already_drew = false
	pending_drawn_card = null
	_set_state(MatchState.Value.BOT_TURN)
	status_message.emit("Oponente está pensando...")
	ui_refresh_needed.emit()


func _end_match(human_is_winner: bool) -> void:
	human_won = human_is_winner
	_set_state(MatchState.Value.GAME_OVER)
	var msg := "Você venceu!" if human_is_winner else "Oponente venceu"
	status_message.emit(msg)
	match_ended.emit(human_is_winner, turn_count)
	ui_refresh_needed.emit()


func _set_state(next: MatchState.Value) -> void:
	if state == next:
		return
	state = next
	state_changed.emit(state)


func _reset_match_data() -> void:
	draw_pile.clear()
	discard_pile.clear()
	player_hand.clear()
	bot_hand.clear()
	active_suit = ""
	turn_count = 0
	human_won = false
	pending_drawn_card = null
	human_already_drew = false
	pending_wild_card = null
	_effect_lock = false
