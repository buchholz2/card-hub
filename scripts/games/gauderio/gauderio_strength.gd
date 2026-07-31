class_name GauderioStrength
extends RefCounted

## Força central das cartas do Truco Gaudério.
## Ordem normal (menor→maior): 4,5,6,7,10,11,12,1,2,3
## Manilhas (menor→maior): 7 Ouros, 7 Espadas, 1 Paus, 1 Espadas


static func manilha_tier(card: CardData) -> int:
	## 0 = não manilha; 1..4 = manilha (maior = mais forte)
	if card == null:
		return 0
	if card.rank == CardRank.V7 and card.suit == CardSuit.OUROS:
		return 1
	if card.rank == CardRank.V7 and card.suit == CardSuit.ESPADAS:
		return 2
	if card.rank == CardRank.V1 and card.suit == CardSuit.PAUS:
		return 3
	if card.rank == CardRank.V1 and card.suit == CardSuit.ESPADAS:
		return 4
	return 0


static func is_manilha(card: CardData) -> bool:
	return manilha_tier(card) > 0


static func normal_tier(rank: String) -> int:
	## 1..10; maior = mais forte entre não-manilhas
	match rank:
		CardRank.V4:
			return 1
		CardRank.V5:
			return 2
		CardRank.V6:
			return 3
		CardRank.V7:
			return 4
		CardRank.SOTA:
			return 5
		CardRank.CAVALO:
			return 6
		CardRank.REI:
			return 7
		CardRank.V1:
			return 8
		CardRank.V2:
			return 9
		CardRank.V3:
			return 10
		_:
			return 0


static func strength(card: CardData) -> int:
	if card == null:
		return -1
	var m := manilha_tier(card)
	if m > 0:
		return 100 + m
	return normal_tier(card.rank)


## Retorna >0 se a > b, <0 se a < b, 0 se empatam.
static func compare(a: CardData, b: CardData) -> int:
	return strength(a) - strength(b)


static func beats(a: CardData, b: CardData) -> bool:
	return compare(a, b) > 0
