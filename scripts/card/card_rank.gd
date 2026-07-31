class_name CardRank
extends RefCounted

## Valores do baralho espanhol de 40 cartas.

const V1 := "1"
const V2 := "2"
const V3 := "3"
const V4 := "4"
const V5 := "5"
const V6 := "6"
const V7 := "7"
const SOTA := "sota"
const CAVALO := "cavalo"
const REI := "rei"

const ALL: Array[String] = [V1, V2, V3, V4, V5, V6, V7, SOTA, CAVALO, REI]


static func display_name(rank: String) -> String:
	match rank:
		SOTA:
			return "Sota"
		CAVALO:
			return "Cavalo"
		REI:
			return "Rei"
		_:
			return rank


static func short_label(rank: String) -> String:
	match rank:
		SOTA:
			return "S"
		CAVALO:
			return "C"
		REI:
			return "R"
		_:
			return rank
