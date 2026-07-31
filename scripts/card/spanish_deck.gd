class_name SpanishDeck
extends RefCounted

## Fábrica do baralho espanhol de 40 cartas.


static func build() -> Array[CardData]:
	var cards: Array[CardData] = []
	for suit in CardSuit.ALL:
		for rank in CardRank.ALL:
			var card: CardData = CardData.new()
			card.setup(suit, rank)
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
