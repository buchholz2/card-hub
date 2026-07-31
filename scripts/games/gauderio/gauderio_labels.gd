class_name GauderioLabels
extends RefCounted

## Exibição numérica do baralho Gaudério (10/11/12 nas figuras).


static func face_number(rank: String) -> String:
	match rank:
		CardRank.SOTA:
			return "10"
		CardRank.CAVALO:
			return "11"
		CardRank.REI:
			return "12"
		_:
			return rank


static func full_name(rank: String) -> String:
	match rank:
		CardRank.SOTA:
			return "Sota"
		CardRank.CAVALO:
			return "Cavalo"
		CardRank.REI:
			return "Rei"
		_:
			return rank


static func card_title(card: CardData) -> String:
	if card == null:
		return ""
	var num := face_number(card.rank)
	var name := full_name(card.rank)
	if CardArt.is_face_rank(card.rank):
		return "%s (%s) de %s" % [num, name, CardSuit.display_name(card.suit)]
	return "%s de %s" % [num, CardSuit.display_name(card.suit)]
