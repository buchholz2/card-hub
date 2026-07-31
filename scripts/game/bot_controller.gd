class_name BotController
extends RefCounted

## Bot local do Modo Clássico — usa só a própria mão, o topo e (Hard) a contagem pública do humano.

signal decision_requested(hand: Array, top: CardData, active_suit: String)

var display_name: String = "Bot"
var difficulty: String = BotDifficulty.NORMAL
## Contagem pública de cartas do humano (Hard). Nunca recebe valores da mão humana.
var human_card_count: int = 7

## Ordem determinística de naipe em empate: ouros > copas > espadas > paus
const SUIT_TIEBREAK: Array[String] = [
	CardSuit.OUROS,
	CardSuit.COPAS,
	CardSuit.ESPADAS,
	CardSuit.PAUS,
]


func notify_match_started() -> void:
	pass


func notify_turn_started() -> void:
	pass


## Escolhe uma carta da mão do bot. Nunca recebe a mão humana.
func choose_play(hand: Array[CardData], top: CardData, active_suit: String) -> CardData:
	decision_requested.emit(hand, top, active_suit)
	var valid: Array[CardData] = GameRules.valid_plays(hand, top, active_suit)
	if valid.is_empty():
		return null
	match difficulty:
		BotDifficulty.EASY:
			return _choose_easy(hand, valid)
		BotDifficulty.HARD:
			return _choose_hard(hand, valid)
		_:
			return _choose_normal(hand, valid)


func choose_suit(hand: Array[CardData]) -> String:
	return _best_suit_in_hand(hand)


func _choose_easy(hand: Array[CardData], valid: Array[CardData]) -> CardData:
	## Vitória imediata sempre
	if hand.size() == 1:
		return valid[0]
	## ~30% chance de gastar curinga mesmo com comum disponível (variado mas testável via seed externo)
	var commons: Array[CardData] = []
	var wilds: Array[CardData] = []
	var others: Array[CardData] = []
	for card in valid:
		if card.is_wild():
			wilds.append(card)
		elif card.special_type == CardSpecial.NONE:
			commons.append(card)
		else:
			others.append(card)
	var prefer_wild := (hand.size() + valid.size()) % 10 < 3
	if prefer_wild and not wilds.is_empty() and not commons.is_empty():
		return wilds[0]
	if not commons.is_empty():
		return commons[0]
	if not others.is_empty():
		return others[0]
	return valid[0]


func _choose_normal(hand: Array[CardData], valid: Array[CardData]) -> CardData:
	## 1) Vitória imediata
	for card in valid:
		if hand.size() == 1:
			return card

	var commons: Array[CardData] = []
	var pressure: Array[CardData] = []
	var wilds: Array[CardData] = []
	_split_candidates(valid, commons, pressure, wilds)

	## 2) Pressão quando mão curta
	if not pressure.is_empty() and hand.size() <= 4:
		return _pick_preserving_suit(pressure, hand)

	## 3) Comum preservando naipe
	if not commons.is_empty():
		return _pick_preserving_suit(commons, hand)

	## 2b) Pressão restante
	if not pressure.is_empty():
		return _pick_preserving_suit(pressure, hand)

	## 4) Curingas por último — Cavalo antes de Rei
	if not wilds.is_empty():
		for card in wilds:
			if card.special_type == CardSpecial.WILD_SUIT:
				return card
		return wilds[0]

	return valid[0]


func _choose_hard(hand: Array[CardData], valid: Array[CardData]) -> CardData:
	## Vitória imediata — nunca desperdiçar Rei se uma comum/pressure já vence
	if hand.size() == 1:
		return valid[0]

	var commons: Array[CardData] = []
	var pressure: Array[CardData] = []
	var wilds: Array[CardData] = []
	_split_candidates(valid, commons, pressure, wilds)

	## Se comum ou pressão vence na próxima (mão==2 e jogada deixa 1), preferir não-wild
	## Prioridade: vitória imediata já coberta.

	## Pressão quando humano está baixo de cartas
	if human_card_count <= 3 and not pressure.is_empty():
		return _pick_preserving_suit(pressure, hand)

	## Se humano tem poucas cartas e só wilds/pressure, preferir pressão antes de Rei
	if human_card_count <= 2:
		if not pressure.is_empty():
			return _pick_preserving_suit(pressure, hand)
		## Cavalo preferível a Rei para não "gastar" draw four se comum não existe
		if not wilds.is_empty():
			for card in wilds:
				if card.special_type == CardSpecial.WILD_SUIT:
					return card

	## Comum preservando melhor composição
	if not commons.is_empty():
		return _pick_preserving_suit(commons, hand)

	if not pressure.is_empty():
		return _pick_preserving_suit(pressure, hand)

	## Preservar curingas: Cavalo antes de Rei; Rei só se necessário
	if not wilds.is_empty():
		for card in wilds:
			if card.special_type == CardSpecial.WILD_SUIT:
				return card
		return wilds[0]

	return valid[0]


func _split_candidates(
	valid: Array[CardData],
	commons: Array[CardData],
	pressure: Array[CardData],
	wilds: Array[CardData]
) -> void:
	for card in valid:
		if card.is_wild():
			wilds.append(card)
		elif card.special_type in [
			CardSpecial.DRAW_TWO,
			CardSpecial.SKIP,
			CardSpecial.REVERSE_OR_SKIP,
		]:
			pressure.append(card)
		else:
			commons.append(card)


func _best_suit_in_hand(hand: Array[CardData]) -> String:
	var counts: Dictionary = {}
	for s in CardSuit.ALL:
		counts[s] = 0
	for card in hand:
		if card.is_wild():
			continue
		counts[card.suit] = int(counts[card.suit]) + 1
	var best_suit: String = SUIT_TIEBREAK[0]
	var best_count := -1
	for s in SUIT_TIEBREAK:
		var c: int = int(counts[s])
		if c > best_count:
			best_count = c
			best_suit = s
	return best_suit


func _pick_preserving_suit(candidates: Array[CardData], hand: Array[CardData]) -> CardData:
	var suit_counts: Dictionary = {}
	for s in CardSuit.ALL:
		suit_counts[s] = 0
	for card in hand:
		if card.is_wild():
			continue
		suit_counts[card.suit] = int(suit_counts[card.suit]) + 1
	var best: CardData = candidates[0]
	var best_score := -999
	for card in candidates:
		var score := _remaining_majority_after(hand, card, suit_counts)
		## Tie-break determinístico: ordem SUIT_TIEBREAK + id
		if score > best_score:
			best_score = score
			best = card
		elif score == best_score:
			best = _tiebreak_card(best, card)
	return best


func _tiebreak_card(a: CardData, b: CardData) -> CardData:
	var ia := SUIT_TIEBREAK.find(a.suit)
	var ib := SUIT_TIEBREAK.find(b.suit)
	if ia < 0:
		ia = 99
	if ib < 0:
		ib = 99
	if ib < ia:
		return b
	if ib > ia:
		return a
	if b.id < a.id:
		return b
	return a


func _remaining_majority_after(_hand: Array[CardData], play: CardData, base_counts: Dictionary) -> int:
	var local: Dictionary = base_counts.duplicate()
	if not play.is_wild():
		local[play.suit] = int(local[play.suit]) - 1
	var mx := 0
	for s in CardSuit.ALL:
		mx = maxi(mx, int(local[s]))
	return mx
