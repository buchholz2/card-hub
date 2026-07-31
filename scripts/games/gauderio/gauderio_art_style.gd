class_name GauderioArtStyle
extends RefCounted

## Estilos piloto do Truco Gaudério (não são as 40 artes finais).

enum Id {
	TRADITIONAL = 0, ## A — Espanhol Tradicional
	GAUDERIO = 1, ## B — Gaudério Premium
	MODERN = 2, ## C — Ilustrado Moderno
}

const NAMES: Array[String] = [
	"Estilo A — Espanhol Tradicional",
	"Estilo B — Gaudério Premium",
	"Estilo C — Ilustrado Moderno",
]


static func display_name(style: int) -> String:
	if style >= 0 and style < NAMES.size():
		return NAMES[style]
	return "Estilo"
