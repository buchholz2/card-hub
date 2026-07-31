class_name BotController
extends RefCounted

## Bot local do Modo Clássico — usa só a própria mão e o topo público.

signal decision_requested(hand: Array, top: CardData, active_suit: String)

var display_name: String = "Bot"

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

	## 1) Vitória imediata
	for card in valid:
		if hand.size() == 1:
			return card

	## Separar curingas e especiais de pressão
	var commons: Array[CardData] = []
	var pressure: Array[CardData] = []
	var wilds: Array[CardData] = []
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

	## 2) Pressão se oponente provavelmente tem muitas? Heurística: se mão bot <= 3, pressionar
	if not pressure.is_empty() and hand.size() <= 4:
		return _pick_preserving_suit(pressure, hand)

	## 3) Comum preservando naipe mais numeroso
	if not commons.is_empty():
		return _pick_preserving_suit(commons, hand)

	## 2b) Pressão restante
	if not pressure.is_empty():
		return _pick_preserving_suit(pressure, hand)

	## 4) Curingas por último — preferir Cavalo antes de Rei
	if not wilds.is_empty():
		for card in wilds:
			if card.special_type == CardSpecial.WILD_SUIT:
				return card
		return wilds[0]

	return valid[0]


func choose_suit(hand: Array[CardData]) -> String:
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
	## Joga a carta cujo naipe, após remoção, deixa o maior naipe remanescente
	var best: CardData = candidates[0]
	var best_score := -999
	for card in candidates:
		var score := _remaining_majority_after(hand, card, suit_counts)
		if score > best_score:
			best_score = score
			best = card
	return best


func _remaining_majority_after(_hand: Array[CardData], play: CardData, base_counts: Dictionary) -> int:
	var local: Dictionary = base_counts.duplicate()
	if not play.is_wild():
		local[play.suit] = int(local[play.suit]) - 1
	var mx := 0
	for s in CardSuit.ALL:
		mx = maxi(mx, int(local[s]))
	return mx
