class_name CardData
extends Resource

## Dados reutilizáveis de uma carta do CardHub.

@export var id: String = ""
@export var suit: String = "ouros"
@export var rank: String = "1"
@export var display_name: String = ""
@export var special_type: String = "none"


func setup(p_suit: String, p_rank: String) -> void:
	suit = p_suit
	rank = p_rank
	id = "%s_%s" % [p_suit, p_rank]
	special_type = CardSpecial.from_rank(p_rank)
	display_name = "%s de %s" % [CardRank.display_name(p_rank), CardSuit.display_name(p_suit)]


func is_special() -> bool:
	return special_type != CardSpecial.NONE


func is_wild() -> bool:
	return CardSpecial.is_wild(special_type)
