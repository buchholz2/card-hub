class_name GauderioArtConfig
extends RefCounted

## Configuração de desenvolvimento para estilos de carta.
## Não aparece no menu do jogador; só galeria / override local.

## Estilo usado na partida até aprovação visual (não definitivo).
static var match_style: int = GauderioArtStyle.Id.GAUDERIO

## Override temporário da galeria (-1 = usar match_style).
static var gallery_override: int = -1


static func resolve(card_override: int = -1) -> int:
	if card_override >= 0:
		return card_override
	if gallery_override >= 0:
		return gallery_override
	return match_style


static func set_dev_style(style: int) -> void:
	## Alternância temporária de desenvolvimento (não grava em user://).
	match_style = clampi(style, 0, 2)
	gallery_override = -1


static func cycle_dev_style() -> int:
	match_style = (match_style + 1) % 3
	gallery_override = -1
	return match_style
