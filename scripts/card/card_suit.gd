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
	return CardHubTheme.suit_color(suit)
