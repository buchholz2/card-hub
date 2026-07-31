class_name HandSorter
extends RefCounted

## Ordenação da mão do jogador conforme configurações.


static func sort_hand(cards: Array[CardData], mode: String) -> Array[CardData]:
	if mode == "fixed" or cards.is_empty():
		return cards.duplicate()
	var out: Array[CardData] = cards.duplicate()
	out.sort_custom(func(a: CardData, b: CardData) -> bool:
		if mode == "rank":
			var ra := _rank_index(a.rank)
			var rb := _rank_index(b.rank)
			if ra != rb:
				return ra < rb
			return _suit_index(a.suit) < _suit_index(b.suit)
		## suit (padrão)
		var sa := _suit_index(a.suit)
		var sb := _suit_index(b.suit)
		if sa != sb:
			return sa < sb
		return _rank_index(a.rank) < _rank_index(b.rank)
	)
	return out


static func _suit_index(suit: String) -> int:
	var i := CardSuit.ALL.find(suit)
	return i if i >= 0 else 99


static func _rank_index(rank: String) -> int:
	var i := CardRank.ALL.find(rank)
	return i if i >= 0 else 99
