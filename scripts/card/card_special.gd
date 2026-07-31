class_name CardSpecial
extends RefCounted

## Tipos especiais do Modo Descarte (legado Alpha).

const NONE := "none"
const DRAW_TWO := "draw_two"
const SKIP := "skip"
const REVERSE_OR_SKIP := "reverse_or_skip"
const WILD_SUIT := "wild_suit"
const DRAW_FOUR_WILD := "draw_four_wild"


static func from_rank(rank: String) -> String:
	match rank:
		CardRank.V2:
			return DRAW_TWO
		CardRank.V7:
			return SKIP
		CardRank.SOTA:
			return REVERSE_OR_SKIP
		CardRank.CAVALO:
			return WILD_SUIT
		CardRank.REI:
			return DRAW_FOUR_WILD
		_:
			return NONE


static func is_wild(special: String) -> bool:
	return special == WILD_SUIT or special == DRAW_FOUR_WILD
