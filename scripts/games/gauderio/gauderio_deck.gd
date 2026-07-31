class_name GauderioDeck
extends RefCounted

## Baralho espanhol de 40 cartas para Truco Gaudério (sem efeitos do Modo Descarte).


static func build() -> Array[CardData]:
	var cards: Array[CardData] = []
	for suit in CardSuit.ALL:
		for rank in CardRank.ALL:
			var card := CardData.new()
			card.setup(suit, rank)
			card.special_type = CardSpecial.NONE
			cards.append(card)
	return cards


static func shuffled(rng: RandomNumberGenerator = null) -> Array[CardData]:
	var cards: Array[CardData] = build()
	if rng == null:
		cards.shuffle()
	else:
		for i in range(cards.size() - 1, 0, -1):
			var j := rng.randi_range(0, i)
			var tmp: CardData = cards[i]
			cards[i] = cards[j]
			cards[j] = tmp
	return cards


static func has_eights_or_nines(cards: Array[CardData]) -> bool:
	for c in cards:
		if c.rank == "8" or c.rank == "9":
			return true
	return false
