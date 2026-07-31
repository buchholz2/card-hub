class_name CardSuit
extends RefCounted

## Naipes do baralho espanhol (CardHub).

const OUROS := "ouros"
const COPAS := "copas"
const ESPADAS := "espadas"
const PAUS := "paus"

const ALL: Array[String] = [OUROS, COPAS, ESPADAS, PAUS]


static func display_name(suit: String) -> String:
	match suit:
		OUROS:
			return "Ouros"
		COPAS:
			return "Copas"
		ESPADAS:
			return "Espadas"
		PAUS:
			return "Paus"
		_:
			return suit.capitalize()


static func color(suit: String) -> Color:
	match suit:
		OUROS:
			return Color("d4a017")
		COPAS:
			return Color("c0392b")
		ESPADAS:
			return Color("2c3e50")
		PAUS:
			return Color("1e8449")
		_:
			return Color.WHITE
