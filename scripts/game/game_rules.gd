class_name GameRules
extends RefCounted

## Regras puras do Modo Clássico (testáveis sem UI).


static func can_play(card: CardData, top: CardData, active_suit: String) -> bool:
	if card == null or top == null:
		return false
	if card.is_wild():
		return true
	var suit := active_suit if not active_suit.is_empty() else top.suit
	if card.suit == suit:
		return true
	if card.rank == top.rank:
		return true
	return false


static func has_valid_play(hand: Array[CardData], top: CardData, active_suit: String) -> bool:
	for card in hand:
		if can_play(card, top, active_suit):
			return true
	return false


static func valid_plays(hand: Array[CardData], top: CardData, active_suit: String) -> Array[CardData]:
	var out: Array[CardData] = []
	for card in hand:
		if can_play(card, top, active_suit):
			out.append(card)
	return out


static func top_card(discard: Array[CardData]) -> CardData:
	if discard.is_empty():
		return null
	return discard.back()


static func total_cards(
	player: Array[CardData],
	bot: Array[CardData],
	draw: Array[CardData],
	discard: Array[CardData]
) -> int:
	return player.size() + bot.size() + draw.size() + discard.size()


## Recicla o descarte (exceto o topo) para a pilha de compra.
## Retorna quantas cartas foram recicladas.
static func recycle_discard_into_draw(
	draw: Array[CardData],
	discard: Array[CardData],
	rng: RandomNumberGenerator
) -> int:
	if discard.size() <= 1:
		return 0
	var top: CardData = discard.pop_back()
	var moved := discard.size()
	while not discard.is_empty():
		draw.append(discard.pop_back())
	discard.append(top)
	_shuffle_inplace(draw, rng)
	return moved


static func ensure_draw_available(
	draw: Array[CardData],
	discard: Array[CardData],
	rng: RandomNumberGenerator
) -> void:
	if draw.is_empty():
		recycle_discard_into_draw(draw, discard, rng)


## Compra até `amount` cartas para `hand`, recicl entrando se preciso.
## Retorna as cartas efetivamente compradas (pode ser < amount).
static func draw_cards(
	hand: Array[CardData],
	draw: Array[CardData],
	discard: Array[CardData],
	amount: int,
	rng: RandomNumberGenerator
) -> Array[CardData]:
	var taken: Array[CardData] = []
	for i in amount:
		ensure_draw_available(draw, discard, rng)
		if draw.is_empty():
			break
		var c: CardData = draw.pop_back()
		hand.append(c)
		taken.append(c)
	return taken


## Quem joga de novo após o efeito?
## true = mesmo jogador continua; false = passa a vez.
## Cavalo: passa depois da escolha de naipe.
## 2/7/Sota/Rei: continuam (após naipe no Rei).
## Normal: passa.
static func same_player_continues(special: String) -> bool:
	match special:
		CardSpecial.DRAW_TWO, CardSpecial.SKIP, CardSpecial.REVERSE_OR_SKIP, CardSpecial.DRAW_FOUR_WILD:
			return true
		CardSpecial.WILD_SUIT:
			return false
		_:
			return false


static func needs_suit_choice(special: String) -> bool:
	return special == CardSpecial.WILD_SUIT or special == CardSpecial.DRAW_FOUR_WILD


static func opponent_draw_amount(special: String) -> int:
	match special:
		CardSpecial.DRAW_TWO:
			return 2
		CardSpecial.DRAW_FOUR_WILD:
			return 4
		_:
			return 0


static func skips_opponent(special: String) -> bool:
	match special:
		CardSpecial.DRAW_TWO, CardSpecial.SKIP, CardSpecial.REVERSE_OR_SKIP, CardSpecial.DRAW_FOUR_WILD:
			return true
		_:
			return false


static func _shuffle_inplace(cards: Array[CardData], rng: RandomNumberGenerator) -> void:
	if rng == null:
		cards.shuffle()
		return
	for i in range(cards.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp: CardData = cards[i]
		cards[i] = cards[j]
		cards[j] = tmp
